open Omlir
open Helpers

module Constant_op : PATTERN = struct
  let op_name = "ocaml.constant"

  let lower_boxed_constant state builder loc global_bytes =
    let ctx = OpBuilder.get_context builder in
    let saved_block = OpBuilder.get_insertion_block builder in
    state.const_index <- state.const_index + 1;
    let global_name =
      Printf.sprintf "caml%s.%d" state.module_name state.const_index
    in
    let len = String.length global_bytes in
    let global_type =
      Type.parse ctx (Printf.sprintf "!llvm.array<%d x i8>" len)
    in
    let linkage = Attribute.parse ctx "#llvm.linkage<external>" in
    let addr_space = Attribute.parse ctx "0 : i32" in
    let visibility_ = Attribute.parse ctx "0 : i64" in
    let value = OpBuilder.get_string_attr builder global_bytes in
    let constant = OpBuilder.get_unit_attr builder in
    let initializer_ = Operation.Region.create () in
    OpBuilder.set_insertion_point_to_end builder state.mod_block;
    ignore
      (Llvm_ops.Global_op.create builder ~global_type ~constant
         ~sym_name:global_name ~linkage ~value ~addr_space ~visibility_
         ~initializer_ loc
        : Operation.t);
    Option.iter (OpBuilder.set_insertion_point_to_end builder) saved_block;
    let addr =
      Llvm_ops.Address_of_op.create_value builder ~global_name
        ~result_type:(llvm_ptr_type ctx) loc
    in
    llvm_gep_const builder loc ~elem_type:(Type.i8 ctx) ~base:addr ~index:8

  let lower_boxed_integer state builder loc ~ops value =
    let ctx = OpBuilder.get_context builder in
    let saved_block = OpBuilder.get_insertion_block builder in
    state.const_index <- state.const_index + 1;
    let global_name =
      Printf.sprintf "caml%s.%d" state.module_name state.const_index
    in
    let linkage = Attribute.parse ctx "#llvm.linkage<external>" in
    let addr_space = Attribute.parse ctx "0 : i32" in
    let visibility_ = Attribute.parse ctx "0 : i64" in
    let constant = OpBuilder.get_unit_attr builder in
    OpBuilder.set_insertion_point_to_end builder state.mod_block;
    if not (List.mem ops state.declared_externs)
    then (
      (* Only the address of the runtime's custom_operations is used. *)
      let initializer_ = Operation.Region.create () in
      ignore
        (Llvm_ops.Global_op.create builder ~global_type:(Type.i8 ctx) ~constant
           ~sym_name:ops ~linkage ~addr_space ~visibility_ ~initializer_ loc
          : Operation.t);
      state.declared_externs <- ops :: state.declared_externs);
    (* A custom block consists of a header, an operations pointer, and the
       integer payload. Use a global initializer to relocate the pointer. *)
    let global_type = Type.parse ctx "!llvm.struct<(i64, ptr, i64)>" in
    let initializer_ = Operation.Region.create () in
    let block = Operation.Block.create () in
    Operation.Region.append_owned_block initializer_ block;
    OpBuilder.set_insertion_point_to_end builder block;
    let undef =
      OpBuilder.create_op builder ~results:[global_type] "llvm.mlir.undef" loc
    in
    let aggregate = Operation.get_result undef 0 in
    let insert container position value =
      let position =
        Attribute.parse ctx (Printf.sprintf "array<i64: %d>" position)
      in
      let attrs = [OpBuilder.get_named_attr builder "position" position] in
      let op =
        OpBuilder.create_op builder ~attrs ~operands:[container; value]
          ~results:[global_type] "llvm.insertvalue" loc
      in
      Operation.get_result op 0
    in
    let header =
      llvm_i64_const builder loc (create_boxed_header ~tag:255 ~data_words:2)
    in
    let ops_addr =
      Llvm_ops.Address_of_op.create_value builder ~global_name:ops
        ~result_type:(llvm_ptr_type ctx) loc
    in
    let payload = llvm_i64_const builder loc value in
    let aggregate = insert aggregate 0 header in
    let aggregate = insert aggregate 1 ops_addr in
    let aggregate = insert aggregate 2 payload in
    ignore (Llvm_ops.Return_op.create builder ~arg:aggregate loc : Operation.t);
    OpBuilder.set_insertion_point_to_end builder state.mod_block;
    ignore
      (Llvm_ops.Global_op.create builder ~global_type ~constant
         ~sym_name:global_name ~linkage ~addr_space ~visibility_ ~initializer_
         loc
        : Operation.t);
    Option.iter (OpBuilder.set_insertion_point_to_end builder) saved_block;
    let addr =
      Llvm_ops.Address_of_op.create_value builder ~global_name
        ~result_type:(llvm_ptr_type ctx) loc
    in
    llvm_gep_const builder loc ~elem_type:(Type.i8 ctx) ~base:addr ~index:8

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let res = Operation.get_result op 0 in
    let ty = Value.get_type res in
    let attr = Option.get (Operation.get_attr op "value") in
    let llvm_val =
      if
        Type.equal ty (Ocaml_ops.int_type mlir_ctx)
        || Type.equal ty (Ocaml_ops.char_type mlir_ctx)
        || Type.equal ty (Ocaml_ops.bool_type mlir_ctx)
        || Type.equal ty (Ocaml_ops.unit_type mlir_ctx)
      then
        let raw =
          if Attribute.is_unit attr then 0L else Attribute.get_int64_value attr
        in
        let tagged = Int64.logor (Int64.shift_left raw 1) 1L in
        llvm_i64_const builder loc tagged
      else if Type.equal ty (Ocaml_ops.string_type mlir_ctx)
      then (
        let s = Attribute.get_string_value attr in
        let data_words = (String.length s + 1 + 7) / 8 in
        let padding = (data_words * 8) - 1 - String.length s in
        let buf = Buffer.create (8 + (data_words * 8)) in
        encode_le64 buf (create_boxed_header ~tag:252 ~data_words);
        Buffer.add_string buf s;
        for _ = 1 to padding do
          Buffer.add_char buf '\000'
        done;
        Buffer.add_char buf (Char.chr padding);
        lower_boxed_constant state builder loc (Buffer.contents buf))
      else if Type.equal ty (Ocaml_ops.float_type mlir_ctx)
      then (
        let f = Attribute.get_float_value attr in
        let bits = Int64.bits_of_float f in
        let buf = Buffer.create 16 in
        encode_le64 buf (create_boxed_header ~tag:253 ~data_words:1);
        encode_le64 buf bits;
        lower_boxed_constant state builder loc (Buffer.contents buf))
      else
        let ops =
          if Type.equal ty (Ocaml_ops.int32_type mlir_ctx)
          then "caml_int32_ops"
          else if Type.equal ty (Ocaml_ops.int64_type mlir_ctx)
          then "caml_int64_ops"
          else if Type.equal ty (Ocaml_ops.nativeint_type mlir_ctx)
          then "caml_nativeint_ops"
          else failwith "Unsupported constant type in pure-OCaml lowering"
        in
        lower_boxed_integer state builder loc ~ops
          (Attribute.get_int64_value attr)
    in
    Value_map.add res llvm_val env
end

let patterns : (module PATTERN) list = [(module Constant_op)]
