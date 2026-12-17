open Omlir
open Helpers

let with_module_insertion state builder f =
  let saved_block = OpBuilder.get_insertion_block builder in
  OpBuilder.set_insertion_point_to_end builder state.mod_block;
  let result = f () in
  Option.iter (OpBuilder.set_insertion_point_to_end builder) saved_block;
  result

let global_attrs ctx =
  ( Attribute.parse ctx "#llvm.linkage<external>",
    Attribute.parse ctx "0 : i32",
    Attribute.parse ctx "0 : i64" )

let ensure_extern_global state builder loc sym_name =
  if not (List.mem sym_name state.declared_externs)
  then (
    let ctx = OpBuilder.get_context builder in
    let linkage, addr_space, visibility_ = global_attrs ctx in
    with_module_insertion state builder (fun () ->
        ignore
          (Llvm_ops.Global_op.create builder ~global_type:(Type.i64 ctx)
             ~sym_name ~linkage ~addr_space ~visibility_
             ~initializer_:(Operation.Region.create ())
             loc
            : Operation.t));
    state.declared_externs <- sym_name :: state.declared_externs)

let region_returning builder loc f =
  let region = Operation.Region.create () in
  let block = Operation.Block.create () in
  Operation.Region.append_owned_block region block;
  let saved_block = OpBuilder.get_insertion_block builder in
  OpBuilder.set_insertion_point_to_end builder block;
  let arg = f () in
  ignore (Llvm_ops.Return_op.create builder ~arg loc : Operation.t);
  Option.iter (OpBuilder.set_insertion_point_to_end builder) saved_block;
  region

(* A static block of [fields] fields, all [()]. [symbol] names the first field,
   as native code expects; the header lives in [symbol ^ "__mlir_block"]. *)
let define_static_block state builder loc ~symbol ~fields =
  let ctx = OpBuilder.get_context builder in
  let ptr = llvm_ptr_type ctx in
  let storage = symbol ^ "__mlir_block" in
  let header = create_boxed_header ~tag:0 ~data_words:fields in
  let words = header :: List.init fields (fun _ -> 1L) in
  let value =
    Attribute.parse ctx
      (Printf.sprintf "dense<[%s]> : tensor<%dxi64>"
         (String.concat ", " (List.map Int64.to_string words))
         (fields + 1))
  in
  let linkage, addr_space, visibility_ = global_attrs ctx in
  let global_type =
    Type.parse ctx (Printf.sprintf "!llvm.array<%d x i64>" (fields + 1))
  in
  with_module_insertion state builder (fun () ->
      ignore
        (Llvm_ops.Global_op.create builder ~global_type
           ~sym_name:storage ~linkage ~value ~addr_space ~visibility_
           ~initializer_:(Operation.Region.create ())
           loc
          : Operation.t);
      let initializer_ =
        region_returning builder loc (fun () ->
            let base =
              Llvm_ops.Address_of_op.create_value builder ~global_name:storage
                ~result_type:ptr loc
            in
            llvm_gep_const builder loc ~elem_type:(Type.i8 ctx) ~base ~index:8)
      in
      ignore
        (Llvm_ops.Alias_op.create builder ~alias_type:(Type.i64 ctx)
           ~sym_name:symbol ~linkage ~visibility_ ~initializer_ loc
          : Operation.t));
  state.declared_externs <- symbol :: state.declared_externs

(* The null-terminated table of the unit's root blocks, scanned by the GC
   through [caml_globals]. *)
let define_gc_roots state builder loc roots =
  let ctx = OpBuilder.get_context builder in
  let ptr = llvm_ptr_type ctx in
  let table_type =
    Type.parse ctx
      (Printf.sprintf "!llvm.array<%d x ptr>" (List.length roots + 1))
  in
  let linkage, addr_space, visibility_ = global_attrs ctx in
  with_module_insertion state builder (fun () ->
      let initializer_ =
        region_returning builder loc (fun () ->
            let entries =
              List.map
                (fun global_name ->
                  Llvm_ops.Address_of_op.create_value builder ~global_name
                    ~result_type:ptr loc)
                roots
              @ [Llvm_ops.Zero_op.create_value builder ~result_type:ptr loc]
            in
            List.fold_left
              (fun (i, container) value ->
                let position =
                  Attribute.parse ctx (Printf.sprintf "array<i64: %d>" i)
                in
                ( i + 1,
                  Llvm_ops.Insert_value_op.create_value builder ~position
                    ~container ~value ~result_type:table_type loc ))
              ( 0,
                Llvm_ops.Undef_op.create_value builder ~result_type:table_type
                  loc )
              entries
            |> snd)
      in
      ignore
        (Llvm_ops.Global_op.create builder ~global_type:table_type
           ~sym_name:(Printf.sprintf "caml%s__gc_roots" state.module_name)
           ~linkage ~addr_space ~visibility_ ~initializer_ loc
          : Operation.t))

let int_attr op name =
  Option.get (Operation.get_attr op name) |> Attribute.get_int64_value
  |> Int64.to_int

let string_attr op name =
  Option.get (Operation.get_attr op name) |> Attribute.get_string_value

let operand env op i = Value_map.find (Operation.get_operand op i) env

let as_ptr builder loc v =
  let ctx = OpBuilder.get_context builder in
  if Type.equal (Value.get_type v) (llvm_ptr_type ctx)
  then v
  else
    Llvm_ops.Int_to_ptr_op.create_value builder ~arg:v
      ~result_type:(llvm_ptr_type ctx) loc

let as_word builder loc v =
  let ctx = OpBuilder.get_context builder in
  if Type.equal (Value.get_type v) (llvm_ptr_type ctx)
  then
    Llvm_ops.Ptr_to_int_op.create_value builder ~arg:v
      ~result_type:(Type.i64 ctx) loc
  else v

let retag builder loc v =
  let i64 = Type.i64 (OpBuilder.get_context builder) in
  let one = llvm_i64_const builder loc 1L in
  let shifted =
    Llvm_ops.Shl_op.create_value builder ~lhs:v ~rhs:one ~result_type:i64 loc
  in
  Llvm_ops.Or_op.create_value builder ~lhs:shifted ~rhs:one ~result_type:i64
    loc

module Module_block_op : PATTERN = struct
  let op_name = "ocaml.module_block"

  let lower ctx loc op env =
    let symbol = string_attr op "symbol" in
    let private_symbol = string_attr op "private_symbol" in
    let private_fields = int_attr op "private_fields" in
    define_static_block ctx.state ctx.builder loc ~symbol
      ~fields:(int_attr op "fields");
    let roots =
      if private_fields = 0
      then [symbol]
      else (
        define_static_block ctx.state ctx.builder loc ~symbol:private_symbol
          ~fields:private_fields;
        [symbol; private_symbol])
    in
    define_gc_roots ctx.state ctx.builder loc roots;
    env
end

module Global_op : PATTERN = struct
  let op_name = "ocaml.global"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let global_name = string_attr op "symbol" in
    ensure_extern_global ctx.state builder loc global_name;
    let addr =
      Llvm_ops.Address_of_op.create_value builder ~global_name
        ~result_type:(llvm_ptr_type (OpBuilder.get_context builder))
        loc
    in
    Value_map.add (Operation.get_result op 0) addr env
end

module Alloc_block_op : PATTERN = struct
  let op_name = "ocaml.alloc_block"

  let lower ctx loc op env =
    Lower_blocks.lower_alloc_boxed ~tag:(int_attr op "tag")
      ~is_float_elems:false ctx loc op env
end

let field_address builder loc op env =
  let ctx = OpBuilder.get_context builder in
  let base = as_ptr builder loc (operand env op 0) in
  llvm_gep_const builder loc ~elem_type:(Type.i64 ctx) ~base
    ~index:(int_attr op "index")

module Block_get_op : PATTERN = struct
  let op_name = "ocaml.block_get"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let addr = field_address builder loc op env in
    let res = Operation.get_result op 0 in
    let result_type =
      convert_type (OpBuilder.get_context builder) (Value.get_type res)
    in
    Value_map.add res (create_llvm_load builder loc ~addr ~result_type) env
end

module Block_set_op : PATTERN = struct
  let op_name = "ocaml.block_set"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let addr = field_address builder loc op env in
    let value = as_word builder loc (operand env op 1) in
    let is_immediate =
      List.exists
        (Type.equal (Value.get_type (Operation.get_operand op 1)))
        [ Ocaml_ops.int_type mlir_ctx;
          Ocaml_ops.bool_type mlir_ctx;
          Ocaml_ops.unit_type mlir_ctx ]
    in
    (if is_immediate
    then create_llvm_store builder loc ~value ~addr
    else
      let callee =
        if Option.is_some (Operation.get_attr op "initialize")
        then "caml_initialize"
        else "caml_modify"
      in
      ensure_extern_func state builder loc ~sym_name:callee
        ~function_type:
          (Type.parse mlir_ctx "!llvm.func<void (!llvm.ptr, i64)>");
      create_llvm_void_call builder loc ~callee ~args:[addr; value]);
    Value_map.add
      (Operation.get_result op 0)
      (llvm_i64_const builder loc 1L)
      env
end

module Is_int_op : PATTERN = struct
  let op_name = "ocaml.is_int"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let i64 = Type.i64 (OpBuilder.get_context builder) in
    let word = as_word builder loc (operand env op 0) in
    let low_bit =
      Llvm_ops.And_op.create_value builder ~lhs:word
        ~rhs:(llvm_i64_const builder loc 1L)
        ~result_type:i64 loc
    in
    Value_map.add (Operation.get_result op 0) (retag builder loc low_bit) env
end

module Get_tag_op : PATTERN = struct
  let op_name = "ocaml.get_tag"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let base = as_ptr builder loc (operand env op 0) in
    let tag_addr =
      llvm_gep_const builder loc ~elem_type:(Type.i8 mlir_ctx) ~base ~index:(-8)
    in
    let tag =
      create_llvm_load builder loc ~addr:tag_addr
        ~result_type:(Type.i8 mlir_ctx)
    in
    let tag =
      Llvm_ops.Zext_op.create_value builder ~arg:tag
        ~result_type:(Type.i64 mlir_ctx) loc
    in
    Value_map.add (Operation.get_result op 0) (retag builder loc tag) env
end

module Coerce_op : PATTERN = struct
  let op_name = "ocaml.coerce"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let res = Operation.get_result op 0 in
    let value = operand env op 0 in
    let converted =
      if
        Type.equal
          (convert_type mlir_ctx (Value.get_type res))
          (Type.i64 mlir_ctx)
      then as_word builder loc value
      else as_ptr builder loc value
    in
    Value_map.add res converted env
end

let patterns : (module PATTERN) list =
  [ (module Module_block_op);
    (module Global_op);
    (module Alloc_block_op);
    (module Block_get_op);
    (module Block_set_op);
    (module Is_int_op);
    (module Get_tag_op);
    (module Coerce_op) ]
