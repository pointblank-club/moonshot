open Omlir
open Helpers

module Constant_op : PATTERN = struct
  let op_name = "ocaml.constant"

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
        || Type.equal ty (Ocaml_ops.bool_type mlir_ctx)
        || Type.equal ty (Ocaml_ops.unit_type mlir_ctx)
      then
        let raw =
          if Attribute.is_unit attr then 0L else Attribute.get_int64_value attr
        in
        let tagged = Int64.logor (Int64.shift_left raw 1) 1L in
        llvm_i64_const builder loc tagged
      else if Type.equal ty (Ocaml_ops.string_type mlir_ctx)
      then static_string state builder loc (Attribute.get_string_value attr)
      else if Type.equal ty (Ocaml_ops.float_type mlir_ctx)
      then (
        let f = Attribute.get_float_value attr in
        let bits = Int64.bits_of_float f in
        let buf = Buffer.create 16 in
        encode_le64 buf (create_boxed_header ~tag:253 ~data_words:1);
        encode_le64 buf bits;
        static_block_value builder loc
          (define_static_block state builder loc (Buffer.contents buf)))
      else failwith "Unsupported constant type in pure-OCaml lowering"
    in
    Value_map.add res llvm_val env
end

let patterns : (module PATTERN) list = [(module Constant_op)]
