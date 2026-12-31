open Omlir
open Helpers
open Runtime_calls

let closure_tag = 247

(* Native code passes at most ten arguments in registers, the closure being one
   of them; [caml_applyN] calls are split above that. *)
let max_apply_args = 9

let string_array_attr op name =
  let attr = Option.get (Operation.get_attr op name) in
  List.init
    (Bindings.BuiltinAttributes.mlirArrayAttrGetNumElements attr.Attribute.raw)
    (fun i ->
      Attribute.get_string_value
        { Attribute.raw =
            Bindings.BuiltinAttributes.mlirArrayAttrGetElement attr.raw i
        })

type code =
  { mangled_name : string;
    inputs : Type.t list;
    result : Type.t
  }

let function_code state ctx mangled_name =
  match Hashtbl.find_opt state.functions mangled_name with
  | None -> failwith ("Closure of an undefined function " ^ mangled_name)
  | Some ft -> (
    match Type.function_results ft with
    | [result] ->
      { mangled_name;
        inputs = Type.function_inputs ft |> List.map (convert_type ctx);
        result = convert_type ctx result
      }
    | _ -> failwith "Expected single result type in ocaml.function")

let arity code ~takes_env = List.length code.inputs - if takes_env then 1 else 0

let with_insertion_block builder block f =
  let saved_block = OpBuilder.get_insertion_block builder in
  OpBuilder.set_insertion_point_to_end builder block;
  let res = f () in
  Option.iter (OpBuilder.set_insertion_point_to_end builder) saved_block;
  res

let address_of builder loc global_name =
  Llvm_ops.Address_of_op.create_value builder ~global_name
    ~result_type:(llvm_ptr_type (OpBuilder.get_context builder))
    loc

let insert_value builder loc ~container ~index ~value =
  Llvm_ops.Insert_value_op.create_value builder
    ~position:
      (Attribute.parse
         (OpBuilder.get_context builder)
         (Printf.sprintf "array<i64: %d>" index))
    ~container ~value ~result_type:(Value.get_type container) loc

(* [caml_curryN], generated at link time, takes one argument and the closure. *)
let curry_function arity =
  let sym =
    Cmm_helpers.curry_function_sym
      (Lambda.Curried { nlocal = 0 })
      (List.init arity (fun _ -> Cmm.typ_val))
      Cmm.typ_val
  in
  sym.sym_name

(* The arguments of the code of a closure: its parameters, then the closure. *)
let closure_code_args ctx code ~takes_env =
  if takes_env then code.inputs else code.inputs @ [llvm_value_type ctx]

let closure_entry_symbol ctx code ~takes_env =
  if
    List.compare_length_with
      (closure_code_args ctx code ~takes_env)
      Lower_calls.max_register_args
    <= 0
  then code.mangled_name
  else code.mangled_name ^ "_closure_entry"

(* Code taking more arguments than fit in registers is called from native code
   through an entry point that reads the others from the domain state. *)
let define_closure_entry state builder loc code ~takes_env =
  let ctx = OpBuilder.get_context builder in
  let sym_name = closure_entry_symbol ctx code ~takes_env in
  if
    (not (String.equal sym_name code.mangled_name))
    && not (List.mem sym_name state.declared_externs)
  then (
    state.declared_externs <- sym_name :: state.declared_externs;
    let in_registers, in_domain_state =
      split_at Lower_calls.max_register_args
        (closure_code_args ctx code ~takes_env)
    in
    define_ocaml_function state builder loc ~sym_name ~arg_types:in_registers
      ~result_types:[code.result] (fun params ->
        let extra =
          List.mapi
            (fun index result_type ->
              create_llvm_load builder loc
                ~addr:(Lower_calls.extra_param_addr state builder loc index)
                ~result_type)
            in_domain_state
        in
        let args =
          List.filteri (fun i _ -> i < List.length code.inputs) (params @ extra)
        in
        return_ocaml state builder loc
          (call_ocaml state builder loc (Symbol code.mangled_name) ~args
             ~result_type:code.result)))

(* The code pointer and closure information words of a function slot. The
   compiled function itself is the code pointer when its arguments fit in
   registers: it follows the native calling convention, with the closure as an
   extra last argument that functions without an environment ignore. *)
let slot_fields state builder loc ~takes_env ~startenv ~is_last code =
  let i64_const v = llvm_i64_const builder loc (Int64.of_nativeint v) in
  let arity = arity code ~takes_env in
  let entry =
    address_of builder loc
      (closure_entry_symbol (OpBuilder.get_context builder) code ~takes_env)
  in
  let info =
    i64_const (Cmm_helpers.pack_closure_info ~arity ~startenv ~is_last)
  in
  if arity = 1
  then [entry; info]
  else [function_address state builder loc (curry_function arity); info; entry]

module Closures_op : PATTERN = struct
  let op_name = "ocaml.closures"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let codes =
      string_array_attr op "functions"
      |> List.map (function_code state mlir_ctx)
    in
    List.iter (define_closure_entry state builder loc ~takes_env:true) codes;
    let offsets, env_start =
      closure_layout (List.map (arity ~takes_env:true) codes)
    in
    let last = List.length codes - 1 in
    let slots =
      List.concat
        (List.mapi
           (fun k (code, offset) ->
             let infix_header =
               if k = 0
               then []
               else
                 [ llvm_i64_const builder loc
                     (Int64.of_nativeint (Cmm_helpers.infix_header offset)) ]
             in
             infix_header
             @ slot_fields state builder loc ~takes_env:true
                 ~startenv:(env_start - offset) ~is_last:(k = last) code)
           (List.combine codes offsets))
    in
    let captured =
      Operation.get_operands op
      |> List.map (fun v -> box_if_f64 state builder loc (Value_map.find v env))
    in
    let block =
      alloc_block state builder loc ~tag:closure_tag (slots @ captured)
    in
    List.fold_left
      (fun env (k, offset) ->
        let closure =
          if offset = 0
          then block
          else
            llvm_gep_const builder loc ~elem_type:(Type.i64 mlir_ctx)
              ~base:block ~index:offset
        in
        Value_map.add (Operation.get_result op k) closure env)
      env
      (List.mapi (fun k offset -> k, offset) offsets)
end

module Static_closure_op : PATTERN = struct
  let op_name = "ocaml.static_closure"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let symbol = string_attr op "symbol" in
    let block_symbol = symbol ^ "_block" in
    let code = function_code state mlir_ctx (string_attr op "function") in
    define_closure_entry state builder loc code ~takes_env:false;
    let linkage = Attribute.parse mlir_ctx "#llvm.linkage<external>" in
    let visibility_ = Attribute.parse mlir_ctx "0 : i64" in
    let with_initializer f =
      let initializer_ = Operation.Region.create () in
      let init_block = Operation.Block.create () in
      Operation.Region.append_owned_block initializer_ init_block;
      with_insertion_block builder init_block (fun () ->
          let value = f () in
          ignore
            (Llvm_ops.Return_op.create builder ~arg:value loc : Operation.t));
      initializer_
    in
    let arity = arity code ~takes_env:false in
    let global_type =
      Type.parse mlir_ctx
        (if arity = 1
         then "!llvm.struct<(i64, ptr, i64)>"
         else "!llvm.struct<(i64, ptr, i64, ptr)>")
    in
    let block_initializer =
      with_initializer (fun () ->
          let slot =
            slot_fields state builder loc ~takes_env:false
              ~startenv:(snd (closure_layout [arity]))
              ~is_last:true code
          in
          let header =
            llvm_i64_const builder loc
              (Int64.of_nativeint
                 (Cmm_helpers.black_closure_header (List.length slot)))
          in
          List.fold_left
            (fun (container, index) value ->
              insert_value builder loc ~container ~index ~value, index + 1)
            ( Llvm_ops.Undef_op.create_value builder ~result_type:global_type loc,
              0 )
            (header :: slot)
          |> fst)
    in
    with_insertion_block builder state.mod_block (fun () ->
        ignore
          (Llvm_ops.Global_op.create builder ~global_type ~sym_name:block_symbol
             ~constant:(OpBuilder.get_unit_attr builder)
             ~linkage
             ~addr_space:(Attribute.parse mlir_ctx "0 : i32")
             ~visibility_ ~initializer_:block_initializer loc
            : Operation.t);
        let alias_initializer =
          with_initializer (fun () ->
              llvm_gep_const builder loc ~elem_type:i64
                ~base:(address_of builder loc block_symbol)
                ~index:1)
        in
        ignore
          (Llvm_ops.Alias_op.create builder ~alias_type:i64 ~sym_name:symbol
             ~linkage ~visibility_ ~initializer_:alias_initializer loc
            : Operation.t));
    env
end

module Closure_symbol_op : PATTERN = struct
  let op_name = "ocaml.closure_symbol"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let symbol = string_attr op "symbol" in
    let closure =
      if Hashtbl.mem state.static_closures symbol
      then
        Llvm_ops.Addr_space_cast_op.create_value builder
          ~arg:(address_of builder loc symbol)
          ~result_type:(llvm_value_type (OpBuilder.get_context builder))
          loc
      else static_value state builder loc symbol
    in
    Value_map.add (Operation.get_result op 0) closure env
end

module Closure_field_op : PATTERN = struct
  let op_name = "ocaml.closure_field"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let closure = Value_map.find (Operation.get_operand op 0) env in
    let index =
      Option.get (Operation.get_attr op "index")
      |> Attribute.get_int64_value |> Int64.to_int
    in
    let addr =
      llvm_gep_const builder loc ~elem_type:(Type.i64 mlir_ctx) ~base:closure
        ~index
    in
    let res = Operation.get_result op 0 in
    let result_type = convert_type mlir_ctx (Value.get_type res) in
    Value_map.add res (create_llvm_load builder loc ~addr ~result_type) env
end

module Closure_offset_op : PATTERN = struct
  let op_name = "ocaml.closure_offset"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let closure = Value_map.find (Operation.get_operand op 0) env in
    let index =
      Option.get (Operation.get_attr op "offset")
      |> Attribute.get_int64_value |> Int64.to_int
    in
    Value_map.add
      (Operation.get_result op 0)
      (llvm_gep_const builder loc
         ~elem_type:(Type.i64 (OpBuilder.get_context builder))
         ~base:closure ~index)
      env
end

module Apply_op : PATTERN = struct
  let op_name = "ocaml.apply"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let res = Operation.get_result op 0 in
    let result_type = convert_type mlir_ctx (Value.get_type res) in
    let call closure args ~result_type =
      let sym =
        Cmm_helpers.apply_function_sym
          (List.map (fun _ -> Cmm_helpers.Extended_machtype.typ_val) args)
          Cmm_helpers.Extended_machtype.typ_val Cmx_format.Alloc_heap
      in
      call_ocaml state builder loc
        (Pointer (function_address state builder loc sym.sym_name))
        ~args:(args @ [closure]) ~result_type
    in
    let call_known_arity closure args ~result_type =
      let n = List.length args in
      let code_field = if n = 1 then 0 else 2 in
      let i64 = Type.i64 mlir_ctx in
      let ptr = llvm_ptr_type mlir_ctx in
      let info =
        create_llvm_load builder loc
          ~addr:
            (llvm_gep_const builder loc ~elem_type:i64 ~base:closure ~index:1)
          ~result_type:i64
      in
      let arity =
        Llvm_ops.Ashr_op.create_value builder ~lhs:info
          ~rhs:(llvm_i64_const builder loc 56L)
          ~result_type:i64 loc
      in
      let matches_arity =
        Llvm_ops.Icmp_op.create_value builder
          ~predicate:(OpBuilder.get_i64_integer_attr builder 0L)
          ~lhs:arity
          ~rhs:(llvm_i64_const builder loc (Int64.of_int n))
          ~result_type:(Type.i1 mlir_ctx) loc
      in
      let fast_block = append_block builder loc in
      let slow_block = append_block builder loc in
      let merge_block = append_block builder ~arg_types:[result_type] loc in
      create_llvm_cond_br builder loc ~cond:matches_arity ~true_dest:fast_block
        ~true_operands:[] ~false_dest:slow_block ~false_operands:[];
      OpBuilder.set_insertion_point_to_end builder fast_block;
      let code =
        create_llvm_load builder loc
          ~addr:
            (llvm_gep_const builder loc ~elem_type:i64 ~base:closure
               ~index:code_field)
          ~result_type:ptr
      in
      let fast_res =
        call_ocaml state builder loc (Pointer code) ~args:(args @ [closure])
          ~result_type
      in
      create_llvm_br builder loc ~dest:merge_block ~operands:[fast_res];
      OpBuilder.set_insertion_point_to_end builder slow_block;
      let slow_res = call closure args ~result_type in
      create_llvm_br builder loc ~dest:merge_block ~operands:[slow_res];
      OpBuilder.set_insertion_point_to_end builder merge_block;
      Operation.Block.get_argument merge_block 0
    in
    let rec apply closure args =
      match split_at max_apply_args args with
      | (_ :: _ as args), [] -> call_known_arity closure args ~result_type
      | args, [] -> call closure args ~result_type
      | args, rest ->
        apply (call closure args ~result_type:(llvm_value_type mlir_ctx)) rest
    in
    match
      Operation.get_operands op
      |> List.map (fun v -> box_if_f64 state builder loc (Value_map.find v env))
    with
    | closure :: args -> Value_map.add res (apply closure args) env
    | [] -> failwith "ocaml.apply without a callee"
end

let patterns : (module PATTERN) list =
  [ (module Closures_op);
    (module Static_closure_op);
    (module Closure_symbol_op);
    (module Closure_field_op);
    (module Closure_offset_op);
    (module Apply_op) ]
