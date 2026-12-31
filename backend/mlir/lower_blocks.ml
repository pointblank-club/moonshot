open Omlir
open Helpers
open Runtime_calls

let lower_alloc_boxed ~tag ~is_float_elems ctx loc op env =
  let builder = ctx.builder in
  let elems =
    Operation.get_operands op
    |> List.map (fun v ->
        let elem = Value_map.find v env in
        if is_float_elems
        then unbox_if_ptr builder loc elem
        else box_if_f64 ctx.state builder loc elem)
  in
  let block = alloc_block ctx.state builder loc ~tag elems in
  Value_map.add (Operation.get_result op 0) block env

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
    let addr =
      llvm_gep_dynamic builder loc ~elem_type:i64 ~base:arr ~index:untagged_idx
    in
    store_field ctx.state builder loc ~addr ~value;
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
    Value_map.add (Operation.get_result op 0) loaded env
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
    let addr =
      llvm_gep_const builder loc ~elem_type:(Type.i64 mlir_ctx) ~base:rec_ptr
        ~index:idx
    in
    store_field ctx.state builder loc ~addr ~value;
    Value_map.add
      (Operation.get_result op 0)
      (llvm_i64_const builder loc 1L)
      env
end

module Box_int64_op : PATTERN = struct
  let op_name = "ocaml.box_int64"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let value = Value_map.find (Operation.get_operand op 0) env in
    let mlir_ctx = OpBuilder.get_context builder in
    let boxed =
      call_c ctx.state builder loc ~symbol:"caml_copy_int64" ~args:[value]
        ~result_type:(llvm_value_type mlir_ctx)
    in
    Value_map.add (Operation.get_result op 0) boxed env
end

module Unbox_int64_op : PATTERN = struct
  let op_name = "ocaml.unbox_int64"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let value = Value_map.find (Operation.get_operand op 0) env in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let payload =
      llvm_gep_const builder loc ~elem_type:i64 ~base:value ~index:1
    in
    let loaded = create_llvm_load builder loc ~addr:payload ~result_type:i64 in
    Value_map.add (Operation.get_result op 0) loaded env
end

module Get_idx_int64_op : PATTERN = struct
  let op_name = "ocaml.get_idx_int64"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let base = Value_map.find (Operation.get_operand op 0) env in
    let offset = Value_map.find (Operation.get_operand op 1) env in
    let mlir_ctx = OpBuilder.get_context builder in
    let i8 = Type.i8 mlir_ctx in
    let i64 = Type.i64 mlir_ctx in
    let addr = llvm_gep_dynamic builder loc ~elem_type:i8 ~base ~index:offset in
    let loaded = create_llvm_load builder loc ~addr ~result_type:i64 in
    Value_map.add (Operation.get_result op 0) loaded env
end

module Set_idx_int64_op : PATTERN = struct
  let op_name = "ocaml.set_idx_int64"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let base = Value_map.find (Operation.get_operand op 0) env in
    let offset = Value_map.find (Operation.get_operand op 1) env in
    let value = Value_map.find (Operation.get_operand op 2) env in
    let mlir_ctx = OpBuilder.get_context builder in
    let i8 = Type.i8 mlir_ctx in
    let addr = llvm_gep_dynamic builder loc ~elem_type:i8 ~base ~index:offset in
    create_llvm_store builder loc ~value ~addr;
    Value_map.add
      (Operation.get_result op 0)
      (llvm_i64_const builder loc 1L)
      env
end

module Cpu_relax_op : PATTERN = struct
  let op_name = "ocaml.cpu_relax"

  let lower ctx loc op env =
    let asm =
      if String.equal Config.architecture "arm64" then "yield" else "pause"
    in
    ignore
      (inline_asm ctx.builder loc ~asm ~constraints:"" ~operands:[] ~results:[]
        : Operation.t);
    Value_map.add
      (Operation.get_result op 0)
      (llvm_i64_const ctx.builder loc 1L)
      env
end

module Bytes_get_op : PATTERN = struct
  let op_name = "ocaml.bytes_get"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let bytes = Value_map.find (Operation.get_operand op 0) env in
    let tagged_idx = Value_map.find (Operation.get_operand op 1) env in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let i8 = Type.i8 mlir_ctx in
    let one = llvm_i64_const builder loc 1L in
    let idx =
      Llvm_ops.Lshr_op.create_value builder ~lhs:tagged_idx ~rhs:one
        ~result_type:i64 loc
    in
    let addr =
      llvm_gep_dynamic builder loc ~elem_type:i8 ~base:bytes ~index:idx
    in
    let byte_i8 = create_llvm_load builder loc ~addr ~result_type:i8 in
    let byte =
      Llvm_ops.Zext_op.create_value builder ~arg:byte_i8 ~result_type:i64 loc
    in
    let shifted =
      Llvm_ops.Shl_op.create_value builder ~lhs:byte ~rhs:one ~result_type:i64
        loc
    in
    let tagged =
      Llvm_ops.Or_op.create_value builder ~lhs:shifted ~rhs:one ~result_type:i64
        loc
    in
    Value_map.add (Operation.get_result op 0) tagged env
end

module Bytes_set_op : PATTERN = struct
  let op_name = "ocaml.bytes_set"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let bytes = Value_map.find (Operation.get_operand op 0) env in
    let tagged_idx = Value_map.find (Operation.get_operand op 1) env in
    let tagged_ch = Value_map.find (Operation.get_operand op 2) env in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let i8 = Type.i8 mlir_ctx in
    let one = llvm_i64_const builder loc 1L in
    let idx =
      Llvm_ops.Lshr_op.create_value builder ~lhs:tagged_idx ~rhs:one
        ~result_type:i64 loc
    in
    let ch_i64 =
      Llvm_ops.Lshr_op.create_value builder ~lhs:tagged_ch ~rhs:one
        ~result_type:i64 loc
    in
    let ch =
      Llvm_ops.Trunc_op.create_value builder ~arg:ch_i64 ~result_type:i8 loc
    in
    let addr =
      llvm_gep_dynamic builder loc ~elem_type:i8 ~base:bytes ~index:idx
    in
    create_llvm_store builder loc ~value:ch ~addr;
    Value_map.add (Operation.get_result op 0) one env
end

module Bytes_len_op : PATTERN = struct
  let op_name = "ocaml.bytes_length"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let bytes = Value_map.find (Operation.get_operand op 0) env in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let i8 = Type.i8 mlir_ctx in
    let one = llvm_i64_const builder loc 1L in
    let header_gep =
      llvm_gep_const builder loc ~elem_type:i64 ~base:bytes ~index:(-1)
    in
    let header =
      create_llvm_load builder loc ~addr:header_gep ~result_type:i64
    in
    let wosize =
      Llvm_ops.Lshr_op.create_value builder ~lhs:header
        ~rhs:(llvm_i64_const builder loc 10L)
        ~result_type:i64 loc
    in
    let byte_size =
      Llvm_ops.Shl_op.create_value builder ~lhs:wosize
        ~rhs:(llvm_i64_const builder loc 3L)
        ~result_type:i64 loc
    in
    let last_idx =
      Llvm_ops.Sub_op.create_value builder ~lhs:byte_size ~rhs:one
        ~result_type:i64 loc
    in
    let pad_addr =
      llvm_gep_dynamic builder loc ~elem_type:i8 ~base:bytes ~index:last_idx
    in
    let pad_i8 = create_llvm_load builder loc ~addr:pad_addr ~result_type:i8 in
    let pad =
      Llvm_ops.Zext_op.create_value builder ~arg:pad_i8 ~result_type:i64 loc
    in
    let len =
      Llvm_ops.Sub_op.create_value builder ~lhs:last_idx ~rhs:pad
        ~result_type:i64 loc
    in
    let shifted =
      Llvm_ops.Shl_op.create_value builder ~lhs:len ~rhs:one ~result_type:i64
        loc
    in
    let tagged =
      Llvm_ops.Or_op.create_value builder ~lhs:shifted ~rhs:one ~result_type:i64
        loc
    in
    Value_map.add (Operation.get_result op 0) tagged env
end

module Domain_index_op : PATTERN = struct
  let op_name = "ocaml.domain_index"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let addr = domain_field_addr ctx.state builder loc Domainstate.Domain_id in
    let id = create_llvm_load builder loc ~addr ~result_type:i64 in
    Value_map.add (Operation.get_result op 0) id env
end

module Tag_int_op : PATTERN = struct
  let op_name = "ocaml.tag_int"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let v = Value_map.find (Operation.get_operand op 0) env in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let one = llvm_i64_const builder loc 1L in
    let shifted =
      Llvm_ops.Shl_op.create_value builder ~lhs:v ~rhs:one ~result_type:i64 loc
    in
    let tagged =
      Llvm_ops.Or_op.create_value builder ~lhs:shifted ~rhs:one ~result_type:i64
        loc
    in
    Value_map.add (Operation.get_result op 0) tagged env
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
    (module Bytes_get_op);
    (module Bytes_set_op);
    (module Bytes_len_op);
    (module Record_get_op);
    (module Record_set_op);
    (module Box_int64_op);
    (module Unbox_int64_op);
    (module Get_idx_int64_op);
    (module Set_idx_int64_op);
    (module Cpu_relax_op);
    (module Domain_index_op);
    (module Tag_int_op) ]
