open Omlir
open Helpers

module Extern_call_op : PATTERN = struct
  let op_name = "ocaml.extern_call"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let ptr = llvm_ptr_type mlir_ctx in
    let callee =
      Option.get (Operation.get_attr op "callee")
      |> Attribute.get_flat_symbol_ref_value
    in
    let raw_args =
      Operation.get_operands op |> List.map (fun v -> Value_map.find v env)
    in
    let res = Operation.get_result op 0 in
    let ocaml_res_type = Value.get_type res in
    let target = Hashtbl.find state.extern_targets callee in
    let args =
      match Hashtbl.find_opt state.extern_types callee with
      | Some ft ->
        let expected_inputs = Type.function_inputs ft in
        List.map2
          (fun arg expected_ty ->
            let arg_ty = Value.get_type arg in
            match expected_ty with
            | t
              when Type.equal t (Ocaml_ops.float_type mlir_ctx)
                   || Type.equal t (Ocaml_ops.string_type mlir_ctx) ->
              arg
            | _ when Type.equal arg_ty ptr ->
              Llvm_ops.Ptr_to_int_op.create_value builder ~arg ~result_type:i64
                loc
            | _ -> arg)
          raw_args expected_inputs
      | None -> raw_args
    in
    let result_type = convert_type mlir_ctx ocaml_res_type in
    let arg_types = List.map Value.get_type args in
    let target_ft =
      llvm_func_type mlir_ctx ~inputs:arg_types ~result:result_type
    in
    ensure_extern_func state builder loc ~sym_name:target
      ~function_type:target_ft;
    ensure_caml_state state builder loc;
    let caml_state_sym =
      Llvm_ops.Address_of_op.create_value builder ~global_name:"caml_state"
        ~result_type:ptr loc
    in
    let caml_state =
      create_llvm_load builder loc ~addr:caml_state_sym ~result_type:ptr
    in
    let caml_state_int =
      Llvm_ops.Ptr_to_int_op.create_value builder ~arg:caml_state
        ~result_type:i64 loc
    in
    let young_ptr_addr =
      llvm_gep_const builder loc ~elem_type:(Type.i8 mlir_ctx) ~base:caml_state
        ~index:8
    in
    let young_ptr_ptr =
      create_llvm_load builder loc ~addr:young_ptr_addr ~result_type:ptr
    in
    let young_ptr =
      Llvm_ops.Ptr_to_int_op.create_value builder ~arg:young_ptr_ptr
        ~result_type:i64 loc
    in
    let target_addr =
      Llvm_ops.Address_of_op.create_value builder ~global_name:target
        ~result_type:ptr loc
    in
    let zero = llvm_i64_const builder loc 0L in
    let c_call_ft =
      llvm_func_type mlir_ctx ~inputs:[i64; i64; ptr; i64] ~result:i64
    in
    ensure_extern_func state builder loc ~sym_name:"caml_c_call"
      ~function_type:c_call_ft;
    set_calling_convention state "caml_c_call" caml_c_call_calling_convention;
    let c_call_addr =
      Llvm_ops.Address_of_op.create_value builder ~global_name:"caml_c_call"
        ~result_type:ptr loc
    in
    let call_args = [caml_state_int; young_ptr; target_addr; zero] @ args in
    let llvm_res =
      create_llvm_call builder loc ~args:(c_call_addr :: call_args)
        ~result_type:i64 ()
    in
    let llvm_val =
      if Type.equal result_type i64
      then llvm_res
      else if Type.equal result_type ptr
      then
        Llvm_ops.Int_to_ptr_op.create_value builder ~arg:llvm_res
          ~result_type:ptr loc
      else
        Llvm_ops.Bitcast_op.create_value builder ~arg:llvm_res ~result_type loc
    in
    Value_map.add res llvm_val env
end

module Call_op : PATTERN = struct
  let op_name = "ocaml.call"

  let lower ctx loc op env =
    let builder = ctx.builder in
    if Option.is_some (Operation.get_attr op "module_name")
    then failwith "External module calls are unimplemented in lowering";
    let mangled_name =
      Option.get (Operation.get_attr op "mangled_name")
      |> Attribute.get_string_value
    in
    let args =
      Operation.get_operands op |> List.map (fun v -> Value_map.find v env)
    in
    let res = Operation.get_result op 0 in
    let result_type =
      convert_type (OpBuilder.get_context builder) (Value.get_type res)
    in
    let llvm_val =
      create_llvm_call builder loc ~callee:mangled_name ~args ~result_type ()
    in
    Value_map.add res llvm_val env
end

module Module_op : PATTERN = struct
  let op_name = "ocaml.module"

  let lower ctx loc op env =
    let region = Operation.get_first_region op in
    let env = ctx.lower_region ctx env region in
    emit_gc_globals ctx.state ctx.builder loc;
    env
end

module Extern_op : PATTERN = struct
  let op_name = "ocaml.extern"

  let lower _ctx _loc _op env = env
end

module Entry_op : PATTERN = struct
  let op_name = "ocaml.entry"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let entry_name = Printf.sprintf "caml%s__entry" state.module_name in
    let function_type =
      llvm_func_type mlir_ctx ~inputs:[] ~result:(Type.i64 mlir_ctx)
    in
    let body = Operation.Region.create () in
    let entry_block = Operation.Block.create () in
    Operation.Region.append_owned_block body entry_block;
    ignore
      (create_llvm_func state builder loc ~sym_name:entry_name ~function_type
         ~body
        : Operation.t);
    let saved_block = OpBuilder.get_insertion_block builder in
    OpBuilder.set_insertion_point_to_end builder entry_block;
    let env = ctx.lower_region ctx env (Operation.get_first_region op) in
    let cur_block =
      Option.value ~default:entry_block (OpBuilder.get_insertion_block builder)
    in
    OpBuilder.set_insertion_point_to_end builder cur_block;
    let unit_val = llvm_i64_const builder loc 1L in
    ignore (Llvm_ops.Return_op.create builder ~arg:unit_val loc : Operation.t);
    Option.iter (OpBuilder.set_insertion_point_to_end builder) saved_block;
    env
end

module Function_op : PATTERN = struct
  let op_name = "ocaml.function"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let mangled_name =
      Option.get (Operation.get_attr op "mangled_name")
      |> Attribute.get_string_value
    in
    let ocaml_ft =
      Option.get (Operation.get_attr op "function_type")
      |> Attribute.get_type_value
    in
    let arg_types =
      Type.function_inputs ocaml_ft |> List.map (convert_type mlir_ctx)
    in
    let res_type =
      match Type.function_results ocaml_ft with
      | [r] -> convert_type mlir_ctx r
      | _ -> failwith "Expected single result type in ocaml.function"
    in
    let function_type =
      llvm_func_type mlir_ctx ~inputs:arg_types ~result:res_type
    in
    let body = Operation.Region.create () in
    let fn_block = Operation.Block.create_with_args ~arg_types ~loc in
    Operation.Region.append_owned_block body fn_block;
    ignore
      (create_llvm_func state builder loc ~sym_name:mangled_name ~function_type
         ~body
        : Operation.t);
    let src_region = Operation.get_first_region op in
    let src_block = Operation.Region.get_first_block src_region in
    let src_args = Operation.Block.get_arguments src_block in
    let dst_args = Operation.Block.get_arguments fn_block in
    let fn_env =
      List.fold_left2
        (fun acc s d -> Value_map.add s d acc)
        env src_args dst_args
    in
    let saved_block = OpBuilder.get_insertion_block builder in
    OpBuilder.set_insertion_point_to_end builder fn_block;
    let _ = ctx.lower_region ctx fn_env src_region in
    Option.iter (OpBuilder.set_insertion_point_to_end builder) saved_block;
    env
end

let patterns : (module PATTERN) list =
  [ (module Module_op);
    (module Extern_op);
    (module Entry_op);
    (module Function_op);
    (module Extern_call_op);
    (module Call_op) ]
