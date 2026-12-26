open Omlir
open Helpers
module BuiltinAttributes = Bindings.BuiltinAttributes

let tag_int n = Int64.logor (Int64.shift_left n 1) 1L

let dense_elements (attr : Attribute.t) element =
  List.init (BuiltinAttributes.mlirDenseArrayGetNumElements attr.raw) element

module Constant_op : PATTERN = struct
  let op_name = "ocaml.constant"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let static_words ~tag words =
      let buf = Buffer.create (8 * (List.length words + 1)) in
      encode_le64 buf (create_boxed_header ~tag ~data_words:(List.length words));
      List.iter (encode_le64 buf) words;
      static_block_value builder loc
        (define_static_block state builder loc (Buffer.contents buf))
    in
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
        llvm_i64_const builder loc (tag_int raw)
      else if Type.equal ty (Ocaml_ops.string_type mlir_ctx)
      then static_string state builder loc (Attribute.get_string_value attr)
      else if Type.equal ty (Ocaml_ops.float_type mlir_ctx)
      then
        static_words ~tag:Obj.double_tag
          [Int64.bits_of_float (Attribute.get_float_value attr)]
      else if BuiltinAttributes.mlirAttributeIsADenseF64Array attr.raw
      then
        static_words ~tag:Obj.double_array_tag
          (dense_elements attr (fun i ->
               Int64.bits_of_float
                 (BuiltinAttributes.mlirDenseF64ArrayGetElement attr.raw i)))
      else if BuiltinAttributes.mlirAttributeIsADenseI64Array attr.raw
      then
        static_words ~tag:0
          (dense_elements attr (fun i ->
               tag_int
                 (BuiltinAttributes.mlirDenseI64ArrayGetElement attr.raw i)))
      else failwith "Unsupported constant type in pure-OCaml lowering"
    in
    Value_map.add res llvm_val env
end

let patterns : (module PATTERN) list = [(module Constant_op)]
