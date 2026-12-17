open Omlir
module OpBuilder = Builders.OpBuilder
module Llvm_ops = Dialects.Llvm_ops

module Value_map = Map.Make (struct
  type t = Value.t

  let compare a b =
    Nativeint.compare
      (Bindings.Ir.mlir_value_ptr a.Value.raw)
      (Bindings.Ir.mlir_value_ptr b.Value.raw)
end)

let llvm_ptr_type ctx = Type.parse ctx "!llvm.ptr"

let convert_type ctx ty =
  if
    Type.equal ty (Ocaml_ops.int_type ctx)
    || Type.equal ty (Ocaml_ops.bool_type ctx)
    || Type.equal ty (Ocaml_ops.unit_type ctx)
  then Type.i64 ctx
  else if
    Type.equal ty (Ocaml_ops.string_type ctx)
    || Type.equal ty (Ocaml_ops.float_type ctx)
    || Type.equal ty (Ocaml_ops.array_type ctx)
    || Type.equal ty (Ocaml_ops.float_array_type ctx)
    || Type.equal ty (Ocaml_ops.record_type ctx)
    || Type.equal ty (Ocaml_ops.value_type ctx)
    || Type.equal ty (Ocaml_ops.closure_type ctx)
  then llvm_ptr_type ctx
  else Type.i64 ctx

type state =
  { module_name : string;
    mod_block : Operation.Block.t;
    extern_targets : (string, string) Hashtbl.t;
    extern_types : (string, Type.t) Hashtbl.t;
    functions : (string, Type.t) Hashtbl.t;
    static_closures : (string, unit) Hashtbl.t;
    mutable declared_externs : string list;
    mutable calling_conventions : (string * int) list;
    mutable copy_double_declared : bool;
    mutable const_index : int
  }

let create_state ~module_name ~mod_block =
  { module_name;
    mod_block;
    extern_targets = Hashtbl.create 16;
    extern_types = Hashtbl.create 16;
    functions = Hashtbl.create 16;
    static_closures = Hashtbl.create 16;
    declared_externs = [];
    calling_conventions = [];
    copy_double_declared = false;
    const_index = 0
  }

let collect_module_metadata state ocaml_mod =
  let region = Operation.get_first_region ocaml_mod in
  let block = Operation.Region.get_first_block region in
  Operation.Block.iter_ops
    (fun op ->
      let string_attr name =
        Option.get (Operation.get_attr op name) |> Attribute.get_string_value
      in
      match Operation.get_name op with
      | "ocaml.function" ->
        Hashtbl.replace state.functions
          (string_attr "mangled_name")
          (Option.get (Operation.get_attr op "function_type")
          |> Attribute.get_type_value)
      | "ocaml.static_closure" ->
        Hashtbl.replace state.static_closures (string_attr "symbol") ()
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
    ~dynamic_indices:[] ~result_type:(llvm_ptr_type ctx) loc

let llvm_gep_dynamic builder loc ~elem_type ~base ~index =
  let ctx = OpBuilder.get_context builder in
  let raw_constant_indices = Attribute.parse ctx "array<i32: -2147483648>" in
  Llvm_ops.Gepop.create_value builder ~raw_constant_indices ~elem_type ~base
    ~dynamic_indices:[index] ~result_type:(llvm_ptr_type ctx) loc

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

let create_llvm_call_op builder loc ?callee ~args ~results () =
  let ctx = OpBuilder.get_context builder in
  let cconv = Attribute.parse ctx "#llvm.cconv<ccc>" in
  let tail_call_kind = Attribute.parse ctx "#llvm.tailcallkind<none>" in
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
        Some (OpBuilder.get_named_attr builder "CConv" cconv);
        Some (OpBuilder.get_named_attr builder "TailCallKind" tail_call_kind);
        Some
          (OpBuilder.get_named_attr builder "op_bundle_sizes" op_bundle_sizes);
        Some (OpBuilder.get_named_attr builder "operandSegmentSizes" segs) ]
  in
  OpBuilder.create_op builder ~attrs ~operands:args ~results "llvm.call" loc

let create_llvm_call builder loc ?callee ~args ~result_type () =
  Operation.get_result
    (create_llvm_call_op builder loc ?callee ~args ~results:[result_type] ())
    0

let create_llvm_void_call builder loc ~callee ~args =
  ignore
    (create_llvm_call_op builder loc ~callee ~args ~results:[] () : Operation.t)

(* What a function following the native OCaml calling convention returns: the
   domain state and allocation pointers, then the result. *)
let ocaml_abi_result_type ctx = Type.parse ctx "!llvm.struct<(i64, i64, i64)>"

let llvm_type_to_string ctx ty =
  if Type.equal ty (ocaml_abi_result_type ctx)
  then "!llvm.struct<(i64, i64, i64)>"
  else if Type.equal ty (Type.i64 ctx)
  then "i64"
  else if Type.equal ty (Type.i32 ctx)
  then "i32"
  else if Type.equal ty (Type.f64 ctx)
  then "f64"
  else if Type.equal ty (llvm_ptr_type ctx)
  then "!llvm.ptr"
  else "i64"

let llvm_func_type ctx ~inputs ~result =
  let args_str =
    String.concat ", " (List.map (llvm_type_to_string ctx) inputs)
  in
  let res_str = llvm_type_to_string ctx result in
  Type.parse ctx (Printf.sprintf "!llvm.func<%s (%s)>" res_str args_str)

let create_llvm_func state builder loc ~sym_name ~function_type ~body =
  let ctx = OpBuilder.get_context builder in
  let linkage = Attribute.parse ctx "#llvm.linkage<external>" in
  let cconv = Attribute.parse ctx "#llvm.cconv<ccc>" in
  let visibility_ = Attribute.parse ctx "0 : i64" in
  let saved_block = OpBuilder.get_insertion_block builder in
  OpBuilder.set_insertion_point_to_end builder state.mod_block;
  let op =
    Llvm_ops.Llvmfunc_op.create builder ~sym_name ~function_type ~linkage ~cconv
      ~visibility_ ~body loc
  in
  Option.iter (OpBuilder.set_insertion_point_to_end builder) saved_block;
  op

let emit_gc_globals state builder loc =
  let ctx = OpBuilder.get_context builder in
  let saved_block = OpBuilder.get_insertion_block builder in
  OpBuilder.set_insertion_point_to_end builder state.mod_block;
  let global_type = Type.i64 ctx in
  let linkage = Attribute.parse ctx "#llvm.linkage<external>" in
  let addr_space = Attribute.parse ctx "0 : i32" in
  let visibility_ = Attribute.parse ctx "0 : i64" in
  let zero = OpBuilder.get_i64_integer_attr builder 0L in
  List.iter
    (fun suffix ->
      let sym_name = Printf.sprintf "caml%s__%s" state.module_name suffix in
      let initializer_ = Operation.Region.create () in
      ignore
        (Llvm_ops.Global_op.create builder ~global_type ~sym_name ~linkage
           ~value:zero ~addr_space ~visibility_ ~initializer_ loc
          : Operation.t))
    ["data_begin"; "data_end"; "code_begin"; "code_end"];
  Option.iter (OpBuilder.set_insertion_point_to_end builder) saved_block

let unbox_if_ptr builder loc v =
  let ctx = OpBuilder.get_context builder in
  if Type.equal (Value.get_type v) (llvm_ptr_type ctx)
  then create_llvm_load builder loc ~addr:v ~result_type:(Type.f64 ctx)
  else v

let ensure_extern_func state builder loc ~sym_name ~function_type =
  if not (List.mem sym_name state.declared_externs)
  then (
    let body = Operation.Region.create () in
    ignore
      (create_llvm_func state builder loc ~sym_name ~function_type ~body
        : Operation.t);
    state.declared_externs <- sym_name :: state.declared_externs)

let ensure_copy_double state builder loc =
  if not state.copy_double_declared
  then (
    let ctx = OpBuilder.get_context builder in
    let function_type =
      llvm_func_type ctx ~inputs:[Type.f64 ctx] ~result:(Type.i64 ctx)
    in
    let body = Operation.Region.create () in
    ignore
      (create_llvm_func state builder loc ~sym_name:"caml_copy_double"
         ~function_type ~body
        : Operation.t);
    state.copy_double_declared <- true)

let ensure_caml_alloc state builder loc =
  let ctx = OpBuilder.get_context builder in
  let function_type =
    llvm_func_type ctx
      ~inputs:[Type.i64 ctx; Type.i32 ctx]
      ~result:(llvm_ptr_type ctx)
  in
  ensure_extern_func state builder loc ~sym_name:"caml_alloc" ~function_type

let ensure_caml_state state builder loc =
  if not (List.mem "caml_state" state.declared_externs)
  then (
    let ctx = OpBuilder.get_context builder in
    let saved_block = OpBuilder.get_insertion_block builder in
    OpBuilder.set_insertion_point_to_end builder state.mod_block;
    let global_type = llvm_ptr_type ctx in
    let linkage = Attribute.parse ctx "#llvm.linkage<external>" in
    let addr_space = Attribute.parse ctx "0 : i32" in
    let visibility_ = Attribute.parse ctx "0 : i64" in
    let thread_local_ = OpBuilder.get_unit_attr builder in
    let initializer_ = Operation.Region.create () in
    ignore
      (Llvm_ops.Global_op.create builder ~global_type ~sym_name:"caml_state"
         ~linkage ~thread_local_ ~addr_space ~visibility_ ~initializer_ loc
        : Operation.t);
    Option.iter (OpBuilder.set_insertion_point_to_end builder) saved_block;
    state.declared_externs <- "caml_state" :: state.declared_externs)

let box_float state builder loc f64_val =
  let ctx = OpBuilder.get_context builder in
  let i64 = Type.i64 ctx in
  ensure_copy_double state builder loc;
  let boxed =
    create_llvm_call builder loc ~callee:"caml_copy_double" ~args:[f64_val]
      ~result_type:i64 ()
  in
  Llvm_ops.Int_to_ptr_op.create_value builder ~arg:boxed
    ~result_type:(llvm_ptr_type ctx) loc

(* LLVM calling convention ids of the OxCaml LLVM fork, applied to functions and
   their direct calls by name after translation to LLVM IR. *)
let ocaml_calling_convention = 128

let caml_c_call_calling_convention = 129

let set_calling_convention state sym cc =
  if not (List.mem_assoc sym state.calling_conventions)
  then state.calling_conventions <- (sym, cc) :: state.calling_conventions

let load_domain_state state builder loc =
  let ptr = llvm_ptr_type (OpBuilder.get_context builder) in
  ensure_caml_state state builder loc;
  let addr =
    Llvm_ops.Address_of_op.create_value builder ~global_name:"caml_state"
      ~result_type:ptr loc
  in
  create_llvm_load builder loc ~addr ~result_type:ptr

let young_ptr_addr builder loc domain_state =
  llvm_gep_const builder loc
    ~elem_type:(Type.i8 (OpBuilder.get_context builder))
    ~base:domain_state ~index:8

let to_ocaml_abi_value builder loc v =
  let ctx = OpBuilder.get_context builder in
  if Type.equal (Value.get_type v) (llvm_ptr_type ctx)
  then
    Llvm_ops.Ptr_to_int_op.create_value builder ~arg:v
      ~result_type:(Type.i64 ctx) loc
  else v

let of_ocaml_abi_value builder loc v ~result_type =
  if Type.equal result_type (llvm_ptr_type (OpBuilder.get_context builder))
  then Llvm_ops.Int_to_ptr_op.create_value builder ~arg:v ~result_type loc
  else v

let extract_ocaml_abi_result builder loc res index =
  let ctx = OpBuilder.get_context builder in
  Llvm_ops.Extract_value_op.create_value builder
    ~position:(Attribute.parse ctx (Printf.sprintf "array<i64: %d>" index))
    ~container:res ~result_type:(Type.i64 ctx) loc

(* Native code built without frame pointers uses %rbp as an ordinary register,
   while the OCaml calling convention of the LLVM fork treats it as preserved:
   an empty asm statement clobbering it right after such calls keeps values out
   of it. *)
let clobber_frame_pointer_register builder loc =
  let ctx = OpBuilder.get_context builder in
  let attrs =
    [ OpBuilder.get_named_attr builder "asm_string"
        (OpBuilder.get_string_attr builder "");
      OpBuilder.get_named_attr builder "constraints"
        (OpBuilder.get_string_attr builder "~{rbp}");
      OpBuilder.get_named_attr builder "has_side_effects"
        (OpBuilder.get_unit_attr builder);
      OpBuilder.get_named_attr builder "tail_call_kind"
        (Attribute.parse ctx "#llvm.tailcallkind<none>") ]
  in
  ignore
    (OpBuilder.create_op builder ~attrs ~operands:[] ~results:[]
       "llvm.inline_asm" loc
      : Operation.t)

(* Calls [callee], a function following the native OCaml calling convention
   (such as [caml_applyN]), from code that keeps the allocation pointer in the
   domain state. *)
let call_ocaml_abi state builder loc ~callee ~args ~result_type =
  let ctx = OpBuilder.get_context builder in
  let i64 = Type.i64 ctx in
  let abi_res = ocaml_abi_result_type ctx in
  let args = List.map (to_ocaml_abi_value builder loc) args in
  ensure_extern_func state builder loc ~sym_name:callee
    ~function_type:
      (llvm_func_type ctx
         ~inputs:(i64 :: i64 :: List.map Value.get_type args)
         ~result:abi_res);
  set_calling_convention state callee ocaml_calling_convention;
  let domain_state = load_domain_state state builder loc in
  let young_addr = young_ptr_addr builder loc domain_state in
  let young = create_llvm_load builder loc ~addr:young_addr ~result_type:i64 in
  let ds =
    Llvm_ops.Ptr_to_int_op.create_value builder ~arg:domain_state
      ~result_type:i64 loc
  in
  let res =
    create_llvm_call builder loc ~callee ~args:(ds :: young :: args)
      ~result_type:abi_res ()
  in
  clobber_frame_pointer_register builder loc;
  create_llvm_store builder loc
    ~value:(extract_ocaml_abi_result builder loc res 1)
    ~addr:young_addr;
  of_ocaml_abi_value builder loc
    (extract_ocaml_abi_result builder loc res 2)
    ~result_type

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
