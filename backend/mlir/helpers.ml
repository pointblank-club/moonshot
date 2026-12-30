open Omlir
module OpBuilder = Builders.OpBuilder
module Llvm_ops = Dialects.Llvm_ops

let compare_values a b =
  Nativeint.compare
    (Bindings.Ir.mlir_value_ptr a.Value.raw)
    (Bindings.Ir.mlir_value_ptr b.Value.raw)

module Value_map = Map.Make (struct
  type t = Value.t

  let compare = compare_values
end)

let llvm_ptr_type ctx = Type.parse ctx "!llvm.ptr"

(* Values that may point into the OCaml heap live in address space 1: this is
   how RewriteStatepointsForGC tells GC pointers apart, so that they get
   spilled, recorded in the frametable and reloaded around every safepoint. *)
let llvm_value_type ctx = Type.parse ctx "!llvm.ptr<1>"

let is_immediate_type ctx ty =
  Type.equal ty (Ocaml_ops.int_type ctx)
  || Type.equal ty (Ocaml_ops.bool_type ctx)
  || Type.equal ty (Ocaml_ops.unit_type ctx)

let convert_type ctx ty =
  if
    is_immediate_type ctx ty
    || Type.equal ty (Type.i64 ctx)
    || Type.equal ty (Ocaml_ops.int64_u_type ctx)
  then Type.i64 ctx
  else if Type.equal ty (Type.f64 ctx)
  then ty
  else llvm_value_type ctx

(* MLIR's calling-convention enum cannot name the fork's OCaml conventions (cc
   128 for OCaml functions, cc 129 for [caml_c_call]). [cc_10] and [cc_11] stand
   in for them and are remapped right after translation to LLVM IR. *)
let ocaml_cconv = "#llvm.cconv<cc_10>"

let c_call_cconv = "#llvm.cconv<cc_11>"

let gc_strategy = "statepoint-example"

let domain_field_offset field = Domainstate.idx_of_field field * 8

type frame =
  { ds_slot : Value.t;
    young_slot : Value.t
  }

type state =
  { module_name : string;
    mod_block : Operation.Block.t;
    extern_targets : (string, string) Hashtbl.t;
    extern_types : (string, Type.t) Hashtbl.t;
    functions : (string, Type.t) Hashtbl.t;
    static_closures : (string, unit) Hashtbl.t;
    mutable declared_externs : string list;
    mutable const_index : int;
    mutable frame : frame option;
    mutable try_index : int;
    mutable module_asm : (string * string list) list;
    mutable tail_calls : unit Value_map.t
  }

let create_state ~module_name ~mod_block =
  { module_name;
    mod_block;
    extern_targets = Hashtbl.create 16;
    extern_types = Hashtbl.create 16;
    functions = Hashtbl.create 16;
    static_closures = Hashtbl.create 16;
    declared_externs = [];
    const_index = 0;
    frame = None;
    try_index = 0;
    module_asm = [];
    tail_calls = Value_map.empty
  }

let int_attr op name =
  Option.get (Operation.get_attr op name)
  |> Attribute.get_int64_value |> Int64.to_int

let string_attr op name =
  Option.get (Operation.get_attr op name) |> Attribute.get_string_value

let collect_module_metadata state ocaml_mod =
  let region = Operation.get_first_region ocaml_mod in
  let block = Operation.Region.get_first_block region in
  Operation.Block.iter_ops
    (fun op ->
      match Operation.get_name op with
      | "ocaml.function" ->
        Hashtbl.replace state.functions
          (string_attr op "mangled_name")
          (Option.get (Operation.get_attr op "function_type")
          |> Attribute.get_type_value)
      | "ocaml.static_closure" ->
        Hashtbl.replace state.static_closures (string_attr op "symbol") ()
      | "ocaml.extern" -> (
        match
          Operation.get_attr op "sym_name", Operation.get_attr op "target"
        with
        | Some sym_attr, Some target_attr -> (
          let sym = Attribute.get_string_value sym_attr in
          let target = Attribute.get_string_value target_attr in
          Hashtbl.replace state.extern_targets sym target;
          match Operation.get_attr op "function_type" with
          | Some ft_attr when Attribute.is_type ft_attr ->
            Hashtbl.replace state.extern_types sym
              (Attribute.get_type_value ft_attr)
          | _ -> ())
        | _ -> ())
      | _ -> ())
    block

let encode_le64 buf v =
  for i = 0 to 7 do
    let byte =
      Int64.to_int (Int64.logand (Int64.shift_right_logical v (i * 8)) 0xffL)
    in
    Buffer.add_char buf (Char.chr byte)
  done

let create_boxed_header ~tag ~data_words =
  Int64.(logor (logor (shift_left (of_int data_words) 10) 0x300L) (of_int tag))

let llvm_i64_const builder loc v =
  let ctx = OpBuilder.get_context builder in
  Llvm_ops.Constant_op.create_value builder
    ~value:(OpBuilder.get_i64_integer_attr builder v)
    ~result_type:(Type.i64 ctx) loc

let llvm_i32_const builder loc v =
  let ctx = OpBuilder.get_context builder in
  Llvm_ops.Constant_op.create_value builder
    ~value:(Attribute.get_integer (Type.i32 ctx) v)
    ~result_type:(Type.i32 ctx) loc

let llvm_fastmath_none ctx = Attribute.parse ctx "#llvm.fastmath<none>"

let llvm_ordering_none builder = OpBuilder.get_i64_integer_attr builder 0L

let create_llvm_load builder loc ~addr ~result_type =
  Llvm_ops.Load_op.create_value builder
    ~ordering:(llvm_ordering_none builder)
    ~addr ~result_type loc

let create_llvm_store builder loc ~value ~addr =
  ignore
    (Llvm_ops.Store_op.create builder
       ~ordering:(llvm_ordering_none builder)
       ~value ~addr loc
      : Operation.t)

let llvm_gep_const builder loc ~elem_type ~base ~index =
  let ctx = OpBuilder.get_context builder in
  let raw_constant_indices =
    Attribute.parse ctx (Printf.sprintf "array<i32: %d>" index)
  in
  Llvm_ops.Gepop.create_value builder ~raw_constant_indices ~elem_type ~base
    ~dynamic_indices:[] ~result_type:(Value.get_type base) loc

let llvm_gep_dynamic builder loc ~elem_type ~base ~index =
  let ctx = OpBuilder.get_context builder in
  let raw_constant_indices = Attribute.parse ctx "array<i32: -2147483648>" in
  Llvm_ops.Gepop.create_value builder ~raw_constant_indices ~elem_type ~base
    ~dynamic_indices:[index] ~result_type:(Value.get_type base) loc

let int_to_value builder loc v =
  let ctx = OpBuilder.get_context builder in
  Llvm_ops.Int_to_ptr_op.create_value builder ~arg:v
    ~result_type:(llvm_value_type ctx) loc

let value_to_int builder loc v =
  let ctx = OpBuilder.get_context builder in
  Llvm_ops.Ptr_to_int_op.create_value builder ~arg:v ~result_type:(Type.i64 ctx)
    loc

let create_llvm_br builder loc ~dest ~operands =
  OpBuilder.create_op builder ~operands ~successors:[dest] "llvm.br" loc
  |> ignore

let create_llvm_cond_br builder loc ~cond ~true_dest ~true_operands ~false_dest
    ~false_operands =
  let ctx = OpBuilder.get_context builder in
  let segs =
    Attribute.parse ctx
      (Printf.sprintf "array<i32: 1, %d, %d>"
         (List.length true_operands)
         (List.length false_operands))
  in
  let attrs = [OpBuilder.get_named_attr builder "operandSegmentSizes" segs] in
  let operands = [cond] @ true_operands @ false_operands in
  OpBuilder.create_op builder ~attrs ~operands
    ~successors:[true_dest; false_dest] "llvm.cond_br" loc
  |> ignore

let create_llvm_call builder loc ?callee ?(cconv = "#llvm.cconv<ccc>")
    ?(tail_kind = "none") ~args ~result_type () =
  let ctx = OpBuilder.get_context builder in
  let tail_call_kind =
    Attribute.parse ctx (Printf.sprintf "#llvm.tailcallkind<%s>" tail_kind)
  in
  let op_bundle_sizes = Attribute.parse ctx "array<i32>" in
  let segs =
    Attribute.parse ctx (Printf.sprintf "array<i32: %d, 0>" (List.length args))
  in
  let attrs =
    List.filter_map Fun.id
      [ Option.map
          (fun c ->
            OpBuilder.get_named_attr builder "callee"
              (OpBuilder.get_flat_symbol_ref_attr builder c))
          callee;
        Some
          (OpBuilder.get_named_attr builder "fastmathFlags"
             (llvm_fastmath_none ctx));
        Some
          (OpBuilder.get_named_attr builder "CConv" (Attribute.parse ctx cconv));
        Some (OpBuilder.get_named_attr builder "TailCallKind" tail_call_kind);
        Some
          (OpBuilder.get_named_attr builder "op_bundle_sizes" op_bundle_sizes);
        Some (OpBuilder.get_named_attr builder "operandSegmentSizes" segs) ]
  in
  let op =
    OpBuilder.create_op builder ~attrs ~operands:args ~results:[result_type]
      "llvm.call" loc
  in
  Operation.get_result op 0

let rec llvm_type_to_string ctx ty =
  if Type.equal ty (Type.i64 ctx)
  then "i64"
  else if Type.equal ty (Type.i32 ctx)
  then "i32"
  else if Type.equal ty (Type.f64 ctx)
  then "f64"
  else if Type.equal ty (llvm_ptr_type ctx)
  then "!llvm.ptr"
  else if Type.equal ty (llvm_value_type ctx)
  then "!llvm.ptr<1>"
  else llvm_type_to_string ctx (convert_type ctx ty)

let llvm_struct_type ctx fields =
  Type.parse ctx
    (Printf.sprintf "!llvm.struct<(%s)>"
       (String.concat ", " (List.map (llvm_type_to_string ctx) fields)))

let llvm_func_type ctx ~inputs ~result =
  let args_str =
    String.concat ", " (List.map (llvm_type_to_string ctx) inputs)
  in
  let res_str = llvm_type_to_string ctx result in
  Type.parse ctx (Printf.sprintf "!llvm.func<%s (%s)>" res_str args_str)

(* OCaml-ABI functions thread the domain state and young pointer (r14, r15)
   through every call and return them before their results. *)
let ocaml_results_type ctx results =
  llvm_struct_type ctx (Type.i64 ctx :: Type.i64 ctx :: results)

let ocaml_func_type ctx ~inputs ~results =
  let i64 = Type.i64 ctx in
  Type.parse ctx
    (Printf.sprintf "!llvm.func<struct<(%s)> (%s)>"
       (String.concat ", "
          (List.map (llvm_type_to_string ctx) (i64 :: i64 :: results)))
       (String.concat ", "
          (List.map (llvm_type_to_string ctx) (i64 :: i64 :: inputs))))

let at_module_level state builder f =
  let saved_block = OpBuilder.get_insertion_block builder in
  OpBuilder.set_insertion_point_to_end builder state.mod_block;
  let res = f () in
  Option.iter (OpBuilder.set_insertion_point_to_end builder) saved_block;
  res

let create_llvm_func state builder loc ?(linkage = "external")
    ?(cconv = "#llvm.cconv<ccc>") ?(noinline = false) ~sym_name ~function_type
    ~body () =
  let ctx = OpBuilder.get_context builder in
  let is_definition =
    Operation.Region.fold_blocks (fun _ _ -> true) false body
  in
  let garbage_collector =
    if is_definition && cconv = ocaml_cconv then Some gc_strategy else None
  in
  (* Without implicit vector code, no vector of GC pointers can be live across a
     safepoint: the OCaml frametable describes single words only. *)
  let passthrough =
    match
      (if noinline then ["\"noinline\""] else [])
      @ if Option.is_some garbage_collector then ["\"noimplicitfloat\""] else []
    with
    | [] -> None
    | attrs -> Some (Attribute.parse ctx ("[" ^ String.concat ", " attrs ^ "]"))
  in
  (* Natively compiled OCaml code uses RBP as a scratch register, while the
     fork's OCaml calling convention treats it as callee-saved: no value may
     live in it across a call into native code, so it is never allocated. *)
  let frame_pointer =
    if is_definition
    then Some (Attribute.parse ctx "#llvm.framePointerKind<reserved>")
    else None
  in
  at_module_level state builder (fun () ->
      Llvm_ops.Llvmfunc_op.create builder ~sym_name ~function_type
        ~linkage:
          (Attribute.parse ctx (Printf.sprintf "#llvm.linkage<%s>" linkage))
        ~cconv:(Attribute.parse ctx cconv)
        ?garbage_collector ?passthrough ?frame_pointer
        ~visibility_:(Attribute.parse ctx "0 : i64")
        ~body loc)

let ensure_extern_func state builder loc ~sym_name ~function_type =
  if not (List.mem sym_name state.declared_externs)
  then (
    let body = Operation.Region.create () in
    ignore
      (create_llvm_func state builder loc ~sym_name ~function_type ~body ()
        : Operation.t);
    state.declared_externs <- sym_name :: state.declared_externs)

let ensure_extern_global state builder loc ~sym_name =
  if not (List.mem sym_name state.declared_externs)
  then (
    let ctx = OpBuilder.get_context builder in
    at_module_level state builder (fun () ->
        ignore
          (Llvm_ops.Global_op.create builder ~global_type:(Type.i64 ctx)
             ~sym_name
             ~linkage:(Attribute.parse ctx "#llvm.linkage<external>")
             ~addr_space:(Attribute.parse ctx "0 : i32")
             ~visibility_:(Attribute.parse ctx "0 : i64")
             ~initializer_:(Operation.Region.create ())
             loc
            : Operation.t));
    state.declared_externs <- sym_name :: state.declared_externs)

let function_address state builder loc sym_name =
  let ctx = OpBuilder.get_context builder in
  ensure_extern_func state builder loc ~sym_name
    ~function_type:(Type.parse ctx "!llvm.func<void ()>");
  Llvm_ops.Address_of_op.create_value builder ~global_name:sym_name
    ~result_type:(llvm_ptr_type ctx) loc

(* The address of a statically allocated OCaml value. Static data never moves,
   so the GC pointer is a constant and needs no relocation. *)
let static_value state builder loc sym_name =
  let ctx = OpBuilder.get_context builder in
  ensure_extern_global state builder loc ~sym_name;
  let addr =
    Llvm_ops.Address_of_op.create_value builder ~global_name:sym_name
      ~result_type:(llvm_ptr_type ctx) loc
  in
  Llvm_ops.Addr_space_cast_op.create_value builder ~arg:addr
    ~result_type:(llvm_value_type ctx) loc

let next_static_symbol state =
  state.const_index <- state.const_index + 1;
  Printf.sprintf "caml%s.%d" state.module_name state.const_index

(* Emits [bytes] (a header followed by the fields) as constant data and returns
   the symbol of the header. *)
let define_static_block state builder loc bytes =
  let ctx = OpBuilder.get_context builder in
  let sym_name = next_static_symbol state in
  at_module_level state builder (fun () ->
      ignore
        (Llvm_ops.Global_op.create builder
           ~global_type:
             (Type.parse ctx
                (Printf.sprintf "!llvm.array<%d x i8>" (String.length bytes)))
           ~constant:(OpBuilder.get_unit_attr builder)
           ~sym_name
           ~linkage:(Attribute.parse ctx "#llvm.linkage<external>")
           ~value:(OpBuilder.get_string_attr builder bytes)
           ~addr_space:(Attribute.parse ctx "0 : i32")
           ~visibility_:(Attribute.parse ctx "0 : i64")
           ~initializer_:(Operation.Region.create ())
           loc
          : Operation.t));
  sym_name

let static_block_address builder loc sym_name =
  let ctx = OpBuilder.get_context builder in
  let header =
    Llvm_ops.Address_of_op.create_value builder ~global_name:sym_name
      ~result_type:(llvm_ptr_type ctx) loc
  in
  llvm_gep_const builder loc ~elem_type:(Type.i8 ctx) ~base:header ~index:8

let static_block_value builder loc sym_name =
  let ctx = OpBuilder.get_context builder in
  Llvm_ops.Addr_space_cast_op.create_value builder
    ~arg:(static_block_address builder loc sym_name)
    ~result_type:(llvm_value_type ctx) loc

let string_block_bytes s =
  let data_words = (String.length s + 1 + 7) / 8 in
  let padding = (data_words * 8) - 1 - String.length s in
  let buf = Buffer.create (8 + (data_words * 8)) in
  encode_le64 buf (create_boxed_header ~tag:Obj.string_tag ~data_words);
  Buffer.add_string buf s;
  Buffer.add_string buf (String.make padding '\000');
  Buffer.add_char buf (Char.chr padding);
  Buffer.contents buf

let static_string state builder loc s =
  static_block_value builder loc
    (define_static_block state builder loc (string_block_bytes s))

let add_module_asm state ~name lines =
  if not (List.mem_assoc name state.module_asm)
  then state.module_asm <- (name, lines) :: state.module_asm

let inline_asm ?(side_effects = true) builder loc ~asm ~constraints ~operands
    ~results =
  let ctx = OpBuilder.get_context builder in
  let attrs =
    [ OpBuilder.get_named_attr builder "asm_string"
        (OpBuilder.get_string_attr builder asm);
      OpBuilder.get_named_attr builder "constraints"
        (OpBuilder.get_string_attr builder constraints);
      OpBuilder.get_named_attr builder "tail_call_kind"
        (Attribute.parse ctx "#llvm.tailcallkind<none>") ]
    @
    if side_effects
    then
      [ OpBuilder.get_named_attr builder "has_side_effects"
          (OpBuilder.get_unit_attr builder) ]
    else []
  in
  OpBuilder.create_op builder ~attrs ~operands ~results "llvm.inline_asm" loc

(* The OCaml frametable cannot describe a pointer into the middle of a block, so
   a field address must not be live across a safepoint: rewriting statepoints
   recomputes it from its block afterwards, provided it reaches the block
   through address arithmetic alone. Casts from integers do not end that search,
   so a block whose address is computed as an integer is turned into a pointer
   by an opaque asm. *)
let block_at_address builder loc addr =
  let ctx = OpBuilder.get_context builder in
  Operation.get_result
    (inline_asm ~side_effects:false builder loc ~asm:"" ~constraints:"=r,0"
       ~operands:[addr]
       ~results:[llvm_value_type ctx])
    0

let current_frame state = Option.get state.frame

let load_ds state builder loc =
  let ctx = OpBuilder.get_context builder in
  create_llvm_load builder loc ~addr:(current_frame state).ds_slot
    ~result_type:(Type.i64 ctx)

let load_young state builder loc =
  let ctx = OpBuilder.get_context builder in
  create_llvm_load builder loc ~addr:(current_frame state).young_slot
    ~result_type:(Type.i64 ctx)

let store_young state builder loc value =
  create_llvm_store builder loc ~value ~addr:(current_frame state).young_slot

let domain_field_addr state builder loc field =
  let ctx = OpBuilder.get_context builder in
  let ds =
    Llvm_ops.Int_to_ptr_op.create_value builder
      ~arg:(load_ds state builder loc)
      ~result_type:(llvm_ptr_type ctx) loc
  in
  llvm_gep_const builder loc ~elem_type:(Type.i8 ctx) ~base:ds
    ~index:(domain_field_offset field)

let extract_value builder loc container index result_type =
  let ctx = OpBuilder.get_context builder in
  Llvm_ops.Extract_value_op.create_value builder
    ~position:(Attribute.parse ctx (Printf.sprintf "array<i64: %d>" index))
    ~container ~result_type loc

let build_struct builder loc struct_type values =
  let ctx = OpBuilder.get_context builder in
  List.fold_left
    (fun (acc, i) value ->
      ( Llvm_ops.Insert_value_op.create_value builder
          ~position:(Attribute.parse ctx (Printf.sprintf "array<i64: %d>" i))
          ~container:acc ~value ~result_type:struct_type loc,
        i + 1 ))
    (Llvm_ops.Undef_op.create_value builder ~result_type:struct_type loc, 0)
    values
  |> fst

(* Unpacks what an OCaml-ABI call or [caml_c_call] returns, updating the runtime
   registers of the current frame. *)
let unpack_runtime_results state builder loc res ~result_types =
  let ctx = OpBuilder.get_context builder in
  let i64 = Type.i64 ctx in
  let frame = current_frame state in
  create_llvm_store builder loc
    ~value:(extract_value builder loc res 0 i64)
    ~addr:frame.ds_slot;
  create_llvm_store builder loc
    ~value:(extract_value builder loc res 1 i64)
    ~addr:frame.young_slot;
  List.mapi (fun i ty -> extract_value builder loc res (i + 2) ty) result_types

type callee =
  | Symbol of string
  | Pointer of Value.t

let call_ocaml_multi state builder loc callee ~args ~result_types =
  let ctx = OpBuilder.get_context builder in
  let runtime = [load_ds state builder loc; load_young state builder loc] in
  let result_type = ocaml_results_type ctx result_types in
  let res =
    match callee with
    | Symbol sym ->
      create_llvm_call builder loc ~callee:sym ~cconv:ocaml_cconv
        ~args:(runtime @ args) ~result_type ()
    | Pointer code ->
      create_llvm_call builder loc ~cconv:ocaml_cconv
        ~args:((code :: runtime) @ args)
        ~result_type ()
  in
  unpack_runtime_results state builder loc res ~result_types

let call_ocaml state builder loc callee ~args ~result_type =
  List.hd
    (call_ocaml_multi state builder loc callee ~args ~result_types:[result_type])

(* Every C call goes through [caml_c_call], which switches to the C stack and
   publishes the young pointer, so the callee may allocate, raise or trigger a
   collection. The call is a safepoint described in the frametable. *)
let call_c state builder loc ~symbol ~args ~result_type =
  let ctx = OpBuilder.get_context builder in
  let target = function_address state builder loc symbol in
  let c_call = function_address state builder loc "caml_c_call" in
  let runtime = [load_ds state builder loc; load_young state builder loc] in
  let no_stack_args = llvm_i64_const builder loc 0L in
  let res =
    create_llvm_call builder loc ~cconv:c_call_cconv
      ~args:((c_call :: runtime) @ (target :: no_stack_args :: args))
      ~result_type:(ocaml_results_type ctx [result_type])
      ()
  in
  List.hd
    (unpack_runtime_results state builder loc res ~result_types:[result_type])

let return_ocaml_multi state builder loc values =
  let ctx = OpBuilder.get_context builder in
  let res =
    build_struct builder loc
      (ocaml_results_type ctx (List.map Value.get_type values))
      (load_ds state builder loc :: load_young state builder loc :: values)
  in
  ignore (Llvm_ops.Return_op.create builder ~arg:res loc : Operation.t)

let return_ocaml state builder loc value =
  return_ocaml_multi state builder loc [value]

(* Defines an OCaml-ABI function and lowers its body with [lower_body], which
   receives the parameters (without the runtime registers) and must leave the
   builder in a terminated block. *)
let define_ocaml_function state builder loc ?(linkage = "external")
    ?(noinline = false) ~sym_name ~arg_types ~result_types lower_body =
  let ctx = OpBuilder.get_context builder in
  let i64 = Type.i64 ctx in
  let body = Operation.Region.create () in
  let entry =
    Operation.Block.create_with_args ~arg_types:(i64 :: i64 :: arg_types) ~loc
  in
  Operation.Region.append_owned_block body entry;
  ignore
    (create_llvm_func state builder loc ~linkage ~cconv:ocaml_cconv ~noinline
       ~sym_name
       ~function_type:
         (ocaml_func_type ctx ~inputs:arg_types ~results:result_types)
       ~body ()
      : Operation.t);
  let saved_block = OpBuilder.get_insertion_block builder in
  let saved_frame = state.frame in
  OpBuilder.set_insertion_point_to_end builder entry;
  let slot () =
    Llvm_ops.Alloca_op.create_value builder ~elem_type:i64
      ~array_size:(llvm_i64_const builder loc 1L)
      ~result_type:(llvm_ptr_type ctx) loc
  in
  let frame = { ds_slot = slot (); young_slot = slot () } in
  create_llvm_store builder loc
    ~value:(Operation.Block.get_argument entry 0)
    ~addr:frame.ds_slot;
  create_llvm_store builder loc
    ~value:(Operation.Block.get_argument entry 1)
    ~addr:frame.young_slot;
  state.frame <- Some frame;
  lower_body
    (List.filteri (fun i _ -> i >= 2) (Operation.Block.get_arguments entry));
  state.frame <- saved_frame;
  Option.iter (OpBuilder.set_insertion_point_to_end builder) saved_block

let current_region builder =
  Operation.get_parent_region
    (Option.get (OpBuilder.get_insertion_block builder))

let append_block builder ?(arg_types = []) loc =
  let block = Operation.Block.create_with_args ~arg_types ~loc in
  Operation.Region.append_owned_block (current_region builder) block;
  block

(* Code following an operation that never returns lands in a fresh block without
   predecessors, so the structured lowering can carry on. *)
let continue_in_dead_block builder loc =
  OpBuilder.set_insertion_point_to_end builder (append_block builder loc)

(* A call in tail position to code of this unit reuses the caller's frame as in
   native code. Code after it is unreachable. The call is marked [tail] here and
   becomes [musttail] once it has the OCaml convention, under which prototypes
   may differ (see [Caml_bindings.remap_ocaml_calling_conventions]). *)
let tail_call_ocaml state builder loc sym ~args ~result_type =
  let ctx = OpBuilder.get_context builder in
  let res =
    create_llvm_call builder loc ~callee:sym ~cconv:ocaml_cconv
      ~tail_kind:"tail"
      ~args:(load_ds state builder loc :: load_young state builder loc :: args)
      ~result_type:(ocaml_results_type ctx [result_type])
      ()
  in
  ignore (Llvm_ops.Return_op.create builder ~arg:res loc : Operation.t);
  continue_in_dead_block builder loc;
  Llvm_ops.Zero_op.create_value builder ~result_type loc

let max_young_wosize = 256

let no_scan_tag = 251

(* Allocation in the minor heap, as native code does it: the young pointer goes
   down by the size of the block, and when it crosses the young limit the
   runtime is entered as from OCaml code, which may run a minor collection and
   asynchronous callbacks (signal handlers, finalisers, memprof) before it makes
   room. Fields are left for the caller to fill. *)
let alloc_small state builder loc ~tag ~wosize =
  let ctx = OpBuilder.get_context builder in
  let i64 = Type.i64 ctx in
  let new_young =
    Llvm_ops.Sub_op.create_value builder
      ~lhs:(load_young state builder loc)
      ~rhs:(llvm_i64_const builder loc (Int64.of_int ((wosize + 1) * 8)))
      ~result_type:i64 loc
  in
  let limit =
    create_llvm_load builder loc
      ~addr:(domain_field_addr state builder loc Domainstate.Domain_young_limit)
      ~result_type:i64
  in
  let fits =
    Llvm_ops.Icmp_op.create_value builder
      ~predicate:(OpBuilder.get_i64_integer_attr builder 9L (* uge *))
      ~lhs:new_young ~rhs:limit ~result_type:(Type.i1 ctx) loc
  in
  store_young state builder loc new_young;
  let slow = append_block builder loc in
  let allocated = append_block builder loc in
  create_llvm_cond_br builder loc ~cond:fits ~true_dest:allocated
    ~true_operands:[] ~false_dest:slow ~false_operands:[];
  OpBuilder.set_insertion_point_to_end builder slow;
  let from_caml_and_track = 3 in
  ignore
    (call_c state builder loc ~symbol:"caml_alloc_small_dispatch"
       ~args:
         [ load_ds state builder loc;
           llvm_i64_const builder loc (Int64.of_int wosize);
           llvm_i32_const builder loc from_caml_and_track;
           llvm_i32_const builder loc 1;
           llvm_i64_const builder loc 0L ]
       ~result_type:i64
      : Value.t);
  create_llvm_br builder loc ~dest:allocated ~operands:[];
  OpBuilder.set_insertion_point_to_end builder allocated;
  let header_addr = load_young state builder loc in
  let header = Int64.(logor (shift_left (of_int wosize) 10) (of_int tag)) in
  create_llvm_store builder loc
    ~value:(llvm_i64_const builder loc header)
    ~addr:
      (Llvm_ops.Int_to_ptr_op.create_value builder ~arg:header_addr
         ~result_type:(llvm_ptr_type ctx) loc);
  block_at_address builder loc
    (Llvm_ops.Add_op.create_value builder ~lhs:header_addr
       ~rhs:(llvm_i64_const builder loc 8L)
       ~result_type:i64 loc)

(* Allocates a block of [tag] whose one-word fields are [fields] (LLVM values of
   type i64, f64 or GC pointer). This is the single allocation path of the
   backend. *)
let alloc_block state builder loc ~tag fields =
  let ctx = OpBuilder.get_context builder in
  let wosize = List.length fields in
  let field_addr block i =
    llvm_gep_const builder loc ~elem_type:(Type.i64 ctx) ~base:block ~index:i
  in
  if wosize = 0
  then (
    (* A block without fields is static data, like the runtime's atoms: in the
       minor heap its zero header would read as a forwarding mark. *)
    let header = Buffer.create 8 in
    encode_le64 header (create_boxed_header ~tag ~data_words:0);
    static_block_value builder loc
      (define_static_block state builder loc (Buffer.contents header)))
  else if wosize <= max_young_wosize
  then (
    let block = alloc_small state builder loc ~tag ~wosize in
    List.iteri
      (fun i value ->
        create_llvm_store builder loc ~value ~addr:(field_addr block i))
      fields;
    block)
  else
    let block =
      call_c state builder loc ~symbol:"caml_alloc_shr_check_gc"
        ~args:
          [ llvm_i64_const builder loc (Int64.of_int wosize);
            llvm_i32_const builder loc tag ]
        ~result_type:(llvm_value_type ctx)
    in
    List.iteri
      (fun i value ->
        if tag >= no_scan_tag
        then create_llvm_store builder loc ~value ~addr:(field_addr block i)
        else
          ignore
            (call_c state builder loc ~symbol:"caml_initialize"
               ~args:[field_addr block i; value]
               ~result_type:(Type.i64 ctx)
              : Value.t))
      fields;
    block

let box_float state builder loc f64_val =
  alloc_block state builder loc ~tag:Obj.double_tag [f64_val]

let unbox_if_ptr builder loc v =
  let ctx = OpBuilder.get_context builder in
  if Type.equal (Value.get_type v) (llvm_value_type ctx)
  then create_llvm_load builder loc ~addr:v ~result_type:(Type.f64 ctx)
  else v

(* Storing a value that may be a pointer goes through the write barrier:
   [caml_initialize] for the first write of a field, [caml_modify] otherwise.
   For [caml_modify], immediates are stored directly without entering the
   runtime. Words statically known to be immediates or raw data are stored
   directly without a tag check. *)
let store_field ?(initialize = false) state builder loc ~addr ~value =
  let ctx = OpBuilder.get_context builder in
  if Type.equal (Value.get_type value) (llvm_value_type ctx)
  then (
    if initialize
    then
      ignore
        (call_c state builder loc ~symbol:"caml_initialize" ~args:[addr; value]
           ~result_type:(Type.i64 ctx)
          : Value.t)
    else
      let i64 = Type.i64 ctx in
      let word = value_to_int builder loc value in
      let tag_bit =
        Llvm_ops.And_op.create_value builder ~lhs:word
          ~rhs:(llvm_i64_const builder loc 1L)
          ~result_type:i64 loc
      in
      let is_imm =
        Llvm_ops.Icmp_op.create_value builder
          ~predicate:(OpBuilder.get_i64_integer_attr builder 1L (* ne *))
          ~lhs:tag_bit
          ~rhs:(llvm_i64_const builder loc 0L)
          ~result_type:(Type.i1 ctx) loc
      in
      let imm_bb = append_block builder loc in
      let ptr_bb = append_block builder loc in
      let cont_bb = append_block builder loc in
      create_llvm_cond_br builder loc ~cond:is_imm ~true_dest:imm_bb
        ~true_operands:[] ~false_dest:ptr_bb ~false_operands:[];
      OpBuilder.set_insertion_point_to_end builder imm_bb;
      create_llvm_store builder loc ~value ~addr;
      create_llvm_br builder loc ~dest:cont_bb ~operands:[];
      OpBuilder.set_insertion_point_to_end builder ptr_bb;
      ignore
        (call_c state builder loc ~symbol:"caml_modify" ~args:[addr; value]
           ~result_type:i64
          : Value.t);
      create_llvm_br builder loc ~dest:cont_bb ~operands:[];
      OpBuilder.set_insertion_point_to_end builder cont_bb)
  else create_llvm_store builder loc ~value ~addr

type raise_kind =
  | Raise_regular
  | Raise_reraise
  | Raise_notrace

let raise_notrace_stub = "caml_mlir_raise_notrace"

let raise_exn state builder loc kind exn =
  let ctx = OpBuilder.get_context builder in
  let raise_with symbol =
    ignore
      (call_ocaml state builder loc
         (Pointer (function_address state builder loc symbol))
         ~args:[exn] ~result_type:(Type.i64 ctx)
        : Value.t)
  in
  (match kind with
  | Raise_regular ->
    create_llvm_store builder loc
      ~value:(llvm_i64_const builder loc 0L)
      ~addr:
        (domain_field_addr state builder loc Domainstate.Domain_backtrace_pos);
    raise_with "caml_raise_exn"
  | Raise_reraise -> raise_with "caml_reraise_exn"
  | Raise_notrace ->
    let exn_handler = domain_field_offset Domainstate.Domain_exn_handler in
    add_module_asm state ~name:raise_notrace_stub
      [ "\t.text";
        "\t.p2align 4";
        raise_notrace_stub ^ ":";
        Printf.sprintf "\tmovq %d(%%r14), %%rsp" exn_handler;
        Printf.sprintf "\tpopq %d(%%r14)" exn_handler;
        "\tret" ];
    raise_with raise_notrace_stub);
  ignore (Llvm_ops.Unreachable_op.create builder loc : Operation.t)

let raise_predef_exn state builder loc name =
  raise_exn state builder loc Raise_regular
    (static_value state builder loc ("caml_exn_" ^ name))

let rec split_at n l =
  match n, l with
  | 0, _ | _, [] -> [], l
  | n, x :: l ->
    let before, after = split_at (n - 1) l in
    x :: before, after

(* Word offsets, from the start of a set of closures, of the slot of each
   function of the given arities, and of the environment. Slots after the first
   are preceded by an [Infix_tag] header. *)
let closure_layout arities =
  let slot_size arity = if arity = 1 then 2 else 3 in
  let next, rev_offsets =
    List.fold_left
      (fun (next, offsets) arity ->
        let offset = if offsets = [] then next else next + 1 in
        offset + slot_size arity, offset :: offsets)
      (0, []) arities
  in
  List.rev rev_offsets, next

type lower_ctx =
  { state : state;
    builder : OpBuilder.t;
    lower_region :
      lower_ctx ->
      Value.t Value_map.t ->
      Operation.Region.t ->
      Value.t Value_map.t
  }

module type PATTERN = sig
  val op_name : string

  val lower :
    lower_ctx ->
    Location.t ->
    Operation.t ->
    Value.t Value_map.t ->
    Value.t Value_map.t
end
