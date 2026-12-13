open Omlir
open Helpers

let lower_alloc_block state builder loc ~tag ~is_float_elems elems =
  let ctx = OpBuilder.get_context builder in
  let i64 = Type.i64 ctx in
  let ptr = llvm_ptr_type ctx in
  ensure_caml_alloc state builder loc;
  let size_c = llvm_i64_const builder loc (Int64.of_int (List.length elems)) in
  let tag_c = llvm_i32_const builder loc tag in
  let block_ptr =
    create_llvm_call builder loc ~callee:"caml_alloc" ~args:[size_c; tag_c]
      ~result_type:ptr ()
  in
  let elem_type = if is_float_elems then Type.f64 ctx else i64 in
  List.iteri
    (fun i elem ->
      let value =
        if is_float_elems then unbox_if_ptr builder loc elem else elem
      in
      let gep =
        llvm_gep_const builder loc ~elem_type ~base:block_ptr ~index:i
      in
      create_llvm_store builder loc ~value ~addr:gep)
    elems;
  block_ptr

let lower_alloc_boxed ~tag ~is_float_elems ctx loc op env =
  let elems =
    Operation.get_operands op |> List.map (fun v -> Value_map.find v env)
  in
  let ptr =
    lower_alloc_block ctx.state ctx.builder loc ~tag ~is_float_elems elems
  in
  Value_map.add (Operation.get_result op 0) ptr env

let lower_block_length builder loc arr =
  let ctx = OpBuilder.get_context builder in
  let i64 = Type.i64 ctx in
  let header_gep =
    llvm_gep_const builder loc ~elem_type:i64 ~base:arr ~index:(-1)
  in
  let header_val =
    create_llvm_load builder loc ~addr:header_gep ~result_type:i64
  in
  let nine = llvm_i64_const builder loc 9L in
  let shifted =
    Llvm_ops.Lshr_op.create_value builder ~lhs:header_val ~rhs:nine
      ~result_type:i64 loc
  in
  let one = llvm_i64_const builder loc 1L in
  Llvm_ops.Or_op.create_value builder ~lhs:shifted ~rhs:one ~result_type:i64 loc

module Alloc_array_op : PATTERN = struct
  let op_name = "ocaml.alloc_array"

  let lower = lower_alloc_boxed ~tag:0 ~is_float_elems:false
end

module Alloc_record_op : PATTERN = struct
  let op_name = "ocaml.alloc_record"

  let lower = lower_alloc_boxed ~tag:0 ~is_float_elems:false
end

module Alloc_float_array_op : PATTERN = struct
  let op_name = "ocaml.alloc_float_array"

  let lower = lower_alloc_boxed ~tag:254 ~is_float_elems:true
end

module Array_get_op : PATTERN = struct
  let op_name = "ocaml.array_get"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let arr = Value_map.find (Operation.get_operand op 0) env in
    let idx = Value_map.find (Operation.get_operand op 1) env in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let one = llvm_i64_const builder loc 1L in
    let untagged_idx =
      Llvm_ops.Lshr_op.create_value builder ~lhs:idx ~rhs:one ~result_type:i64
        loc
    in
    let gep =
      llvm_gep_dynamic builder loc ~elem_type:i64 ~base:arr ~index:untagged_idx
    in
    let res = Operation.get_result op 0 in
    let result_type = convert_type mlir_ctx (Value.get_type res) in
    let loaded = create_llvm_load builder loc ~addr:gep ~result_type in
    Value_map.add res loaded env
end

module Array_set_op : PATTERN = struct
  let op_name = "ocaml.array_set"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let arr = Value_map.find (Operation.get_operand op 0) env in
    let idx = Value_map.find (Operation.get_operand op 1) env in
    let value = Value_map.find (Operation.get_operand op 2) env in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let one = llvm_i64_const builder loc 1L in
    let untagged_idx =
      Llvm_ops.Lshr_op.create_value builder ~lhs:idx ~rhs:one ~result_type:i64
        loc
    in
    let gep =
      llvm_gep_dynamic builder loc ~elem_type:i64 ~base:arr ~index:untagged_idx
    in
    create_llvm_store builder loc ~value ~addr:gep;
    Value_map.add
      (Operation.get_result op 0)
      (llvm_i64_const builder loc 1L)
      env
end

module Array_length_op : PATTERN = struct
  let op_name = "ocaml.array_length"

  let lower ctx loc op env =
    let arr = Value_map.find (Operation.get_operand op 0) env in
    let len = lower_block_length ctx.builder loc arr in
    Value_map.add (Operation.get_result op 0) len env
end

module Float_array_get_op : PATTERN = struct
  let op_name = "ocaml.float_array_get"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let arr = Value_map.find (Operation.get_operand op 0) env in
    let idx = Value_map.find (Operation.get_operand op 1) env in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let f64 = Type.f64 mlir_ctx in
    let one = llvm_i64_const builder loc 1L in
    let untagged_idx =
      Llvm_ops.Lshr_op.create_value builder ~lhs:idx ~rhs:one ~result_type:i64
        loc
    in
    let gep =
      llvm_gep_dynamic builder loc ~elem_type:f64 ~base:arr ~index:untagged_idx
    in
    let loaded = create_llvm_load builder loc ~addr:gep ~result_type:f64 in
    let boxed = box_float ctx.state builder loc loaded in
    Value_map.add (Operation.get_result op 0) boxed env
end

module Float_array_set_op : PATTERN = struct
  let op_name = "ocaml.float_array_set"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let arr = Value_map.find (Operation.get_operand op 0) env in
    let idx = Value_map.find (Operation.get_operand op 1) env in
    let raw_val = Value_map.find (Operation.get_operand op 2) env in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let f64 = Type.f64 mlir_ctx in
    let one = llvm_i64_const builder loc 1L in
    let untagged_idx =
      Llvm_ops.Lshr_op.create_value builder ~lhs:idx ~rhs:one ~result_type:i64
        loc
    in
    let gep =
      llvm_gep_dynamic builder loc ~elem_type:f64 ~base:arr ~index:untagged_idx
    in
    let value = unbox_if_ptr builder loc raw_val in
    create_llvm_store builder loc ~value ~addr:gep;
    Value_map.add
      (Operation.get_result op 0)
      (llvm_i64_const builder loc 1L)
      env
end

module Float_array_length_op : PATTERN = struct
  let op_name = "ocaml.float_array_length"

  let lower = Array_length_op.lower
end

module Record_get_op : PATTERN = struct
  let op_name = "ocaml.record_get"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let rec_ptr = Value_map.find (Operation.get_operand op 0) env in
    let idx =
      Option.get (Operation.get_attr op "index")
      |> Attribute.get_int64_value |> Int64.to_int
    in
    let mlir_ctx = OpBuilder.get_context builder in
    let gep =
      llvm_gep_const builder loc ~elem_type:(Type.i64 mlir_ctx) ~base:rec_ptr
        ~index:idx
    in
    let res = Operation.get_result op 0 in
    let result_type = convert_type mlir_ctx (Value.get_type res) in
    let loaded = create_llvm_load builder loc ~addr:gep ~result_type in
    Value_map.add res loaded env
end

module Record_set_op : PATTERN = struct
  let op_name = "ocaml.record_set"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let rec_ptr = Value_map.find (Operation.get_operand op 0) env in
    let value = Value_map.find (Operation.get_operand op 1) env in
    let idx =
      Option.get (Operation.get_attr op "index")
      |> Attribute.get_int64_value |> Int64.to_int
    in
    let mlir_ctx = OpBuilder.get_context builder in
    let gep =
      llvm_gep_const builder loc ~elem_type:(Type.i64 mlir_ctx) ~base:rec_ptr
        ~index:idx
    in
    create_llvm_store builder loc ~value ~addr:gep;
    Value_map.add
      (Operation.get_result op 0)
      (llvm_i64_const builder loc 1L)
      env
end

let patterns : (module PATTERN) list =
  [ (module Alloc_array_op);
    (module Alloc_record_op);
    (module Alloc_float_array_op);
    (module Array_get_op);
    (module Array_set_op);
    (module Array_length_op);
    (module Float_array_get_op);
    (module Float_array_set_op);
    (module Float_array_length_op);
    (module Record_get_op);
    (module Record_set_op) ]
