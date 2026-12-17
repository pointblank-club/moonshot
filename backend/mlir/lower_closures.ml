open Omlir
open Helpers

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

let string_attr op name =
  Option.get (Operation.get_attr op name) |> Attribute.get_string_value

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

(* The code pointer stored in closures: a function following the native OCaml
   calling convention that takes the arguments then the closure, and calls the
   compiled function [code]. *)
let ocaml_abi_entry state builder loc ~takes_env code =
  let sym_name = code.mangled_name ^ "_abi" in
  if not (List.mem_assoc sym_name state.calling_conventions)
  then (
    let ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 ctx in
    let abi_res = ocaml_abi_result_type ctx in
    let arity = arity code ~takes_env in
    let abi_inputs = List.init (arity + 3) (fun _ -> i64) in
    let body = Operation.Region.create () in
    let block = Operation.Block.create_with_args ~arg_types:abi_inputs ~loc in
    Operation.Region.append_owned_block body block;
    ignore
      (create_llvm_func state builder loc ~sym_name
         ~function_type:(llvm_func_type ctx ~inputs:abi_inputs ~result:abi_res)
         ~body
        : Operation.t);
    set_calling_convention state sym_name ocaml_calling_convention;
    with_insertion_block builder block (fun () ->
        match Operation.Block.get_arguments block with
        | ds :: alloc :: params_and_closure ->
          let domain_state =
            Llvm_ops.Int_to_ptr_op.create_value builder ~arg:ds
              ~result_type:(llvm_ptr_type ctx) loc
          in
          let young_addr = young_ptr_addr builder loc domain_state in
          create_llvm_store builder loc ~value:alloc ~addr:young_addr;
          let params, closure = split_at arity params_and_closure in
          let args =
            List.map2
              (fun v result_type ->
                of_ocaml_abi_value builder loc v ~result_type)
              (if takes_env then params @ closure else params)
              code.inputs
          in
          let res =
            create_llvm_call builder loc ~callee:code.mangled_name ~args
              ~result_type:code.result ()
          in
          let young =
            create_llvm_load builder loc ~addr:young_addr ~result_type:i64
          in
          let undef =
            Llvm_ops.Undef_op.create_value builder ~result_type:abi_res loc
          in
          let ret =
            List.fold_left
              (fun container (index, value) ->
                insert_value builder loc ~container ~index ~value)
              undef
              [0, ds; 1, young; 2, to_ocaml_abi_value builder loc res]
          in
          ignore (Llvm_ops.Return_op.create builder ~arg:ret loc : Operation.t)
        | [] | [_] -> failwith "OCaml ABI entry without runtime registers"));
  sym_name

(* [caml_curryN], generated at link time, takes one argument and the closure. *)
let curry_function state builder loc arity =
  let ctx = OpBuilder.get_context builder in
  let i64 = Type.i64 ctx in
  let sym =
    Cmm_helpers.curry_function_sym
      (Lambda.Curried { nlocal = 0 })
      (List.init arity (fun _ -> Cmm.typ_val))
      Cmm.typ_val
  in
  ensure_extern_func state builder loc ~sym_name:sym.sym_name
    ~function_type:
      (llvm_func_type ctx ~inputs:[i64; i64; i64; i64]
         ~result:(ocaml_abi_result_type ctx));
  set_calling_convention state sym.sym_name ocaml_calling_convention;
  sym.sym_name

(* The code pointer and closure information words of a function slot. *)
let slot_fields state builder loc ~takes_env ~startenv ~is_last code =
  let i64_const v = llvm_i64_const builder loc (Int64.of_nativeint v) in
  let arity = arity code ~takes_env in
  let entry =
    address_of builder loc (ocaml_abi_entry state builder loc ~takes_env code)
  in
  let info =
    i64_const (Cmm_helpers.pack_closure_info ~arity ~startenv ~is_last)
  in
  if arity = 1
  then [entry; info]
  else
    let curry = curry_function state builder loc arity in
    [address_of builder loc curry; info; entry]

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
      Operation.get_operands op |> List.map (fun v -> Value_map.find v env)
    in
    let block =
      Lower_blocks.lower_alloc_block state builder loc ~tag:closure_tag
        ~is_float_elems:false (slots @ captured)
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
    let mlir_ctx = OpBuilder.get_context builder in
    let symbol = string_attr op "symbol" in
    if
      not
        (Hashtbl.mem state.static_closures symbol
        || List.mem symbol state.declared_externs)
    then (
      with_insertion_block builder state.mod_block (fun () ->
          ignore
            (Llvm_ops.Global_op.create builder ~global_type:(Type.i64 mlir_ctx)
               ~sym_name:symbol
               ~linkage:(Attribute.parse mlir_ctx "#llvm.linkage<external>")
               ~addr_space:(Attribute.parse mlir_ctx "0 : i32")
               ~visibility_:(Attribute.parse mlir_ctx "0 : i64")
               ~initializer_:(Operation.Region.create ())
               loc
              : Operation.t));
      state.declared_externs <- symbol :: state.declared_externs);
    Value_map.add
      (Operation.get_result op 0)
      (address_of builder loc symbol)
      env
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
      call_ocaml_abi state builder loc ~callee:sym.sym_name
        ~args:(args @ [closure]) ~result_type
    in
    let rec apply closure args =
      match split_at max_apply_args args with
      | args, [] -> call closure args ~result_type
      | args, rest ->
        apply (call closure args ~result_type:(llvm_ptr_type mlir_ctx)) rest
    in
    match
      Operation.get_operands op |> List.map (fun v -> Value_map.find v env)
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
