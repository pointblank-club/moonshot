module Ocaml_location = Location
open Omlir
module OpBuilder = Builders.OpBuilder
module StringSet = Set.Make (String)

let ocaml_string_type = Ocaml_ops.string_type

let ocaml_int_type = Ocaml_ops.int_type

let ocaml_float_type = Ocaml_ops.float_type

let ocaml_bool_type = Ocaml_ops.bool_type

let ocaml_unit_type = Ocaml_ops.unit_type

let ocaml_array_type = Ocaml_ops.array_type

let ocaml_float_array_type = Ocaml_ops.float_array_type

let ocaml_i64_type ctx = Type.i64 ctx

let file_line_col_loc builder (pos : Lexing.position) =
  if pos.Lexing.pos_fname = ""
  then OpBuilder.get_unknown_loc builder
  else
    OpBuilder.get_file_line_col_loc builder ~filename:pos.Lexing.pos_fname
      ~line:pos.Lexing.pos_lnum
      ~col:(pos.Lexing.pos_cnum - pos.Lexing.pos_bol + 1)

let with_block builder block f =
  OpBuilder.set_insertion_point_to_end builder block;
  f ()

let create_string builder loc block value =
  let ctx = OpBuilder.get_context builder in
  with_block builder block (fun () ->
      Ocaml_ops.Constant_op.create_value builder
        ~value:(OpBuilder.get_string_attr builder value)
        ~result_type:(ocaml_string_type ctx) loc)

let create_bool builder loc block b =
  let ctx = OpBuilder.get_context builder in
  let value = if b then 1L else 0L in
  with_block builder block (fun () ->
      Ocaml_ops.Constant_op.create_value builder
        ~value:(OpBuilder.get_i64_integer_attr builder value)
        ~result_type:(ocaml_bool_type ctx) loc)

let create_int builder loc block value =
  let ctx = OpBuilder.get_context builder in
  with_block builder block (fun () ->
      Ocaml_ops.Constant_op.create_value builder
        ~value:(OpBuilder.get_i64_integer_attr builder (Int64.of_int value))
        ~result_type:(ocaml_int_type ctx) loc)

let create_char builder loc block value =
  let ctx = OpBuilder.get_context builder in
  with_block builder block (fun () ->
      Ocaml_ops.Constant_op.create_value builder
        ~value:
          (OpBuilder.get_i64_integer_attr builder
             (Int64.of_int (Char.code value)))
        ~result_type:(Ocaml_ops.char_type ctx) loc)

let create_int32 builder loc block value =
  let ctx = OpBuilder.get_context builder in
  with_block builder block (fun () ->
      Ocaml_ops.Constant_op.create_value builder
        ~value:(OpBuilder.get_i64_integer_attr builder (Int64.of_int32 value))
        ~result_type:(Ocaml_ops.int32_type ctx) loc)

let create_int64 builder loc block value =
  let ctx = OpBuilder.get_context builder in
  with_block builder block (fun () ->
      Ocaml_ops.Constant_op.create_value builder
        ~value:(OpBuilder.get_i64_integer_attr builder value)
        ~result_type:(Ocaml_ops.int64_type ctx) loc)

let create_nativeint builder loc block value =
  let ctx = OpBuilder.get_context builder in
  with_block builder block (fun () ->
      Ocaml_ops.Constant_op.create_value builder
        ~value:
          (OpBuilder.get_i64_integer_attr builder (Int64.of_nativeint value))
        ~result_type:(Ocaml_ops.nativeint_type ctx)
        loc)

let create_float builder loc block value =
  let ctx = OpBuilder.get_context builder in
  with_block builder block (fun () ->
      Ocaml_ops.Constant_op.create_value builder
        ~value:(OpBuilder.get_f64_float_attr builder value)
        ~result_type:(ocaml_float_type ctx) loc)

let create_unit builder loc block =
  let ctx = OpBuilder.get_context builder in
  with_block builder block (fun () ->
      Ocaml_ops.Constant_op.create_value builder
        ~value:(OpBuilder.get_unit_attr builder)
        ~result_type:(ocaml_unit_type ctx) loc)

let create_alloc_array builder loc block elements =
  with_block builder block (fun () ->
      Ocaml_ops.Alloc_array_op.create_value builder ~elements loc)

let create_array_get builder loc block array index result_type =
  with_block builder block (fun () ->
      Ocaml_ops.Array_get_op.create_value builder ~array ~index ~result_type loc)

let create_array_set builder loc block array index value =
  with_block builder block (fun () ->
      Ocaml_ops.Array_set_op.create_value builder ~array ~index ~value loc)

let create_array_length builder loc block array =
  with_block builder block (fun () ->
      Ocaml_ops.Array_len_op.create_value builder ~array loc)

let create_alloc_float_array builder loc block elements =
  with_block builder block (fun () ->
      Ocaml_ops.Alloc_float_array_op.create_value builder ~elements loc)

let create_float_array_get builder loc block array index =
  with_block builder block (fun () ->
      Ocaml_ops.Float_array_get_op.create_value builder ~array ~index loc)

let create_float_array_set builder loc block array index value =
  with_block builder block (fun () ->
      Ocaml_ops.Float_array_set_op.create_value builder ~array ~index ~value loc)

let create_float_array_length builder loc block array =
  with_block builder block (fun () ->
      Ocaml_ops.Float_array_len_op.create_value builder ~array loc)

let create_binop builder loc block op_name lhs rhs =
  let ctx = OpBuilder.get_context builder in
  with_block builder block (fun () ->
      Ocaml_ops.Bin_op.create_value builder ~op_name ~lhs ~rhs
        ~result_type:(ocaml_int_type ctx) loc)

let create_float_binop builder loc block op_name lhs rhs =
  let ctx = OpBuilder.get_context builder in
  with_block builder block (fun () ->
      Ocaml_ops.Bin_op.create_value builder ~op_name ~lhs ~rhs
        ~result_type:(ocaml_float_type ctx) loc)

let is_float_type ty =
  match (Types.Transient_expr.repr ty).desc with
  | Types.Tconstr (path, _, _) when Path.same path Predef.path_float -> true
  | _ -> false

let map_ocaml_type_to_mlir ?(ocaml_env = Env.empty) ctx ty =
  match (Types.Transient_expr.repr ty).desc with
  | Types.Tconstr (path, _, _) when Path.same path Predef.path_int ->
    ocaml_int_type ctx
  | Types.Tconstr (path, _, _) when Path.same path Predef.path_char ->
    Ocaml_ops.char_type ctx
  | Types.Tconstr (path, _, _) when Path.same path Predef.path_int32 ->
    Ocaml_ops.int32_type ctx
  | Types.Tconstr (path, _, _) when Path.same path Predef.path_int64 ->
    Ocaml_ops.int64_type ctx
  | Types.Tconstr (path, _, _) when Path.same path Predef.path_nativeint ->
    Ocaml_ops.nativeint_type ctx
  | Types.Tconstr (path, _, _) when Path.same path Predef.path_string ->
    ocaml_string_type ctx
  | Types.Tconstr (path, _, _) when Path.same path Predef.path_float ->
    ocaml_float_type ctx
  | Types.Tconstr (path, _, _) when Path.same path Predef.path_bool ->
    ocaml_bool_type ctx
  | Types.Tconstr (path, _, _) when Path.same path Predef.path_unit ->
    ocaml_unit_type ctx
  | Types.Tconstr (path, [elem_ty], _) when Path.same path Predef.path_array ->
    if is_float_type elem_ty
    then ocaml_float_array_type ctx
    else ocaml_array_type ctx
  | Types.Tconstr (path, _, _) when Path.same path Predef.path_array ->
    ocaml_array_type ctx
  | Types.Tconstr (path, _, _) -> (
    match try Some (Env.find_type path ocaml_env) with Not_found -> None with
    | Some
        { Types.type_kind = Types.Type_record (_, Types.Record_boxed _, _); _ }
      ->
      Ocaml_ops.record_type ctx
    | _ ->
      failwith
        (Format.asprintf "Unimplemented type: %a" Printtyp.Compat.type_expr ty))
  | _ ->
    failwith
      (Format.asprintf "Unimplemented type: %a" Printtyp.Compat.type_expr ty)

let rec decompose_function_type ty =
  match (Types.Transient_expr.repr ty).desc with
  | Types.Tarrow (_, arg, res, _) ->
    let args, ret = decompose_function_type res in
    arg :: args, ret
  | _ -> [], ty

let map_repr_and_type_to_mlir ctx (_mode, repr) ocaml_ty_opt =
  try
    match repr with
    | Primitive.Unboxed_or_untagged_integer _ -> ocaml_i64_type ctx
    | Primitive.Same_as_ocaml_repr sort -> (
      if sort = Jkind_types.Sort.Const.untagged_immediate
      then ocaml_i64_type ctx
      else
        match ocaml_ty_opt with
        | Some ty -> map_ocaml_type_to_mlir ctx ty
        | None -> failwith "Unimplemented type representation")
    | _ -> failwith "Unimplemented representation"
  with
  | Failure _ as exn -> raise exn
  | _ -> failwith "Failed to map type representation"

let map_repr_to_type ctx repr = map_repr_and_type_to_mlir ctx repr None

(* Compare two tagged ints or boxed floats, yielding an OCaml bool. *)
let create_cmp builder loc block predicate lhs rhs =
  with_block builder block (fun () ->
      Ocaml_ops.Cmp_op.create_value builder ~predicate ~lhs ~rhs loc)

let create_float_cmp = create_cmp

(* ocaml.and / ocaml.or on two bools *)
let create_logical builder loc block create_op lhs rhs =
  with_block builder block (fun () -> create_op builder ~lhs ~rhs loc)

(* ocaml.not on a bool *)
let create_not builder loc block value =
  with_block builder block (fun () ->
      Ocaml_ops.Not_op.create_value builder ~value loc)

let primitive_function_type builder prim =
  let ctx = OpBuilder.get_context builder in
  let args =
    List.map (map_repr_to_type ctx) prim.Primitive.prim_native_repr_args
  in
  let res_type = map_repr_to_type ctx prim.Primitive.prim_native_repr_res in
  OpBuilder.get_function_type builder args [res_type]

let create_extern ?target builder loc block name prim func_type_opt =
  let function_type =
    match func_type_opt with
    | Some t -> t
    | None -> primitive_function_type builder prim
  in
  let target =
    match target with Some t -> t | None -> Primitive.native_name prim
  in
  ignore
    (with_block builder block (fun () ->
         Ocaml_ops.Extern_op.create builder ~sym_name:name ~function_type
           ~target loc)
      : Operation.t)

(* target overrides the C symbol; val_type is the OCaml type the result is
   derived from. *)
let create_extern_call ?target builder loc module_block block created_externs
    name prim val_type args =
  let ctx = OpBuilder.get_context builder in
  let _, ocaml_res = decompose_function_type val_type in
  let result_type =
    map_repr_and_type_to_mlir ctx prim.Primitive.prim_native_repr_res
      (Some ocaml_res)
  in
  let arg_types = List.map Value.get_type args in
  let func_type = OpBuilder.get_function_type builder arg_types [result_type] in
  (* Ensure module-level ocaml.extern with accurate function_type exists *)
  if not (StringSet.mem name !created_externs)
  then (
    create_extern ?target builder loc module_block name prim (Some func_type);
    created_externs := StringSet.add name !created_externs);
  with_block builder block (fun () ->
      Ocaml_ops.Extern_call_op.create_value builder ~callee:name ~args
        ~result_type loc)

let is_constr_type path ty =
  match Types.get_desc ty with
  | Types.Tconstr (p, [], _) -> Path.same p path
  | _ -> false

let is_int_type = is_constr_type Predef.path_int

let is_char_type = is_constr_type Predef.path_char

let is_float_type = is_constr_type Predef.path_float

let find_linkage_name cu field_name =
  let cu_prefix =
    Symbol.for_compilation_unit cu
    |> Symbol.linkage_name |> Linkage_name.to_string
  in
  let target_prefix = cu_prefix ^ "__" ^ field_name in
  match Compilenv.get_unit_export_info cu with
  | None -> target_prefix
  | Some cmx -> (
    let typing_env, _ =
      Flambda2_cmx.Flambda_cmx_format.import_typing_env_and_code cmx
    in
    let names = Flambda2_types.Typing_env.Serializable.name_domain typing_env in
    let found = ref None in
    Flambda2_identifiers.Name.Set.iter
      (fun name ->
        Flambda2_identifiers.Name.pattern_match name
          ~var:(fun _var -> ())
          ~symbol:(fun sym ->
            let linkage_str =
              Flambda2_identifiers.Symbol.linkage_name_as_string sym
            in
            if
              linkage_str = target_prefix
              || String.length linkage_str > String.length target_prefix
                 && String.sub linkage_str 0 (String.length target_prefix + 1)
                    = target_prefix ^ "_"
            then found := Some linkage_str))
      names;
    match !found with Some name -> name | None -> target_prefix)

let create_call builder loc block module_name function_name mangled_name args
    result_type =
  with_block builder block (fun () ->
      Ocaml_ops.Call_op.create_value builder ?module_name ~function_name
        ~mangled_name ~args ~result_type loc)

(* The body block carries the parameters as block arguments; the caller fills it
   in and terminates it with ocaml.return. *)
let create_function builder loc module_block sym_name mangled_name param_types
    result_type =
  let body = Operation.Region.create () in
  let block = Operation.Block.create_with_args ~arg_types:param_types ~loc in
  Operation.Region.append_owned_block body block;
  let function_type =
    OpBuilder.get_function_type builder param_types [result_type]
  in
  ignore
    (with_block builder module_block (fun () ->
         Ocaml_ops.Function_op.create builder ~sym_name ~mangled_name
           ~function_type ~body loc)
      : Operation.t);
  block

let create_return builder loc block value =
  ignore
    (with_block builder block (fun () ->
         Ocaml_ops.Return_op.create builder ~value loc)
      : Operation.t)

(* Emit ocaml.yield at the end of a branch block. *)
let create_yield builder loc block value =
  ignore
    (with_block builder block (fun () ->
         Ocaml_ops.Yield_op.create builder ~value loc)
      : Operation.t)

let rec compile_expr env builder module_block block created_externs
    (expr : Typedtree.expression) =
  let loc = file_line_col_loc builder expr.exp_loc.loc_start in
  match expr.exp_desc with
  | Texp_ident { path; _ } -> (
    let name = Path.name path in
    try Some (List.assoc name env) with Not_found -> None)
  | Texp_constant (Const_int value) -> Some (create_int builder loc block value)
  | Texp_constant (Const_char value) ->
    Some (create_char builder loc block value)
  | Texp_constant (Const_int32 value) ->
    Some (create_int32 builder loc block value)
  | Texp_constant (Const_int64 value) ->
    Some (create_int64 builder loc block value)
  | Texp_constant (Const_nativeint value) ->
    Some (create_nativeint builder loc block value)
  | Texp_constant (Const_string (value, _, _)) ->
    Some (create_string builder loc block value)
  | Texp_constant (Const_float value) ->
    Some (create_float builder loc block (float_of_string value))
  | Texp_construct (_, { cstr_name = "true"; _ }, [], _) ->
    Some (create_bool builder loc block true)
  | Texp_construct (_, { cstr_name = "false"; _ }, [], _) ->
    Some (create_bool builder loc block false)
  | Texp_construct (_, { cstr_name = "()"; _ }, _, _) ->
    Some (create_unit builder loc block)
  | Texp_array (_mut, _sort, exprs, _alloc_mode) ->
    let is_float_elem =
      match Types.get_desc expr.exp_type with
      | Types.Tconstr (p, [elem_ty], _) when Path.same p Predef.path_array ->
        is_float_type elem_ty
      | _ ->
        List.exists
          (fun e ->
            match e.Typedtree.exp_desc with
            | Texp_constant (Const_float _) -> true
            | _ -> is_float_type e.Typedtree.exp_type)
          exprs
    in
    let compiled_elems =
      List.map
        (compile_expr env builder module_block block created_externs)
        exprs
      |> List.filter_map Fun.id
    in
    if is_float_elem
    then Some (create_alloc_float_array builder loc block compiled_elems)
    else Some (create_alloc_array builder loc block compiled_elems)
  | Texp_apply
      ( { exp_desc =
            Texp_ident
              { lid = { txt = Longident.Lident name; _ };
                desc = { Types.val_kind = Types.Val_prim prim; val_type; _ };
                _
              };
          _
        },
        args,
        _,
        _,
        _ ) -> (
    let arg_exprs =
      List.filter_map
        (fun (_label, arg) ->
          match arg with
          | Typedtree.Arg (expr, _) -> Some expr
          | Typedtree.Omitted _ -> None)
        args
    in
    let args =
      List.map
        (compile_expr env builder module_block block created_externs)
        arg_exprs
      |> List.filter_map Fun.id
    in
    let fallback () =
      Some
        (create_extern_call builder loc module_block block created_externs name
           prim val_type args)
    in
    let all_operands pred =
      List.for_all (fun e -> pred e.Typedtree.exp_type) arg_exprs
    in
    let binop op_name =
      match args with
      | [lhs; rhs] -> Some (create_binop builder loc block op_name lhs rhs)
      | _ -> fallback ()
    in
    (* int, char and float compares lower natively; other types go through the
       runtime compare (caml_lessthan, ...). *)
    let cmp ?runtime_sym predicate =
      match args with
      | [lhs; rhs] when all_operands is_int_type || all_operands is_char_type ->
        Some (create_cmp builder loc block predicate lhs rhs)
      | [lhs; rhs] when all_operands is_float_type ->
        Some (create_float_cmp builder loc block predicate lhs rhs)
      | [lhs; rhs] -> (
        match runtime_sym with
        | Some sym ->
          Some
            (create_extern_call ~target:sym builder loc module_block block
               created_externs sym prim val_type [lhs; rhs])
        | None -> fallback ())
      | _ -> fallback ()
    in
    let logical create_op =
      match args with
      | [lhs; rhs] -> Some (create_logical builder loc block create_op lhs rhs)
      | _ -> fallback ()
    in
    let float_binop op_name =
      match args with
      | [lhs; rhs] ->
        Some (create_float_binop builder loc block op_name lhs rhs)
      | _ -> fallback ()
    in
    match prim.Primitive.prim_name with
    | "%addint" -> binop Ocaml_ops.Bin_op_kind.Add
    | "%subint" -> binop Ocaml_ops.Bin_op_kind.Sub
    | "%mulint" -> binop Ocaml_ops.Bin_op_kind.Mul
    | "%divint" -> binop Ocaml_ops.Bin_op_kind.Div
    | "%andint" -> binop Ocaml_ops.Bin_op_kind.Land
    | "%orint" -> binop Ocaml_ops.Bin_op_kind.Lor
    | "%xorint" -> binop Ocaml_ops.Bin_op_kind.Lxor
    | "%lslint" -> binop Ocaml_ops.Bin_op_kind.Lsl
    | "%lsrint" -> binop Ocaml_ops.Bin_op_kind.Lsr
    | "%asrint" -> binop Ocaml_ops.Bin_op_kind.Asr
    | "%addfloat" -> float_binop Ocaml_ops.Bin_op_kind.Add
    | "%subfloat" -> float_binop Ocaml_ops.Bin_op_kind.Sub
    | "%mulfloat" -> float_binop Ocaml_ops.Bin_op_kind.Mul
    | "%divfloat" -> float_binop Ocaml_ops.Bin_op_kind.Div
    | "%lessthan" -> cmp ~runtime_sym:"caml_lessthan" "lt"
    | "%greaterthan" -> cmp ~runtime_sym:"caml_greaterthan" "gt"
    | "%lessequal" -> cmp ~runtime_sym:"caml_lessequal" "le"
    | "%greaterequal" -> cmp ~runtime_sym:"caml_greaterequal" "ge"
    | "%equal" -> cmp ~runtime_sym:"caml_equal" "eq"
    | "%notequal" -> cmp ~runtime_sym:"caml_notequal" "ne"
    (* physical ==, != : tagged ints and chars only *)
    | "%eq" -> cmp "eq"
    | "%noteq" -> cmp "ne"
    | "%sequand" -> logical Ocaml_ops.And_op.create_value
    | "%sequor" -> logical Ocaml_ops.Or_op.create_value
    | "%boolnot" -> (
      match args with
      | [value] -> Some (create_not builder loc block value)
      | _ -> fallback ())
    | "%array_safe_get" | "%array_unsafe_get" -> (
      match args with
      | [arr; idx] ->
        let is_float_res = is_float_type expr.exp_type in
        if is_float_res
        then Some (create_float_array_get builder loc block arr idx)
        else
          let res_type =
            map_ocaml_type_to_mlir ~ocaml_env:expr.exp_env
              builder.Builders.OpBuilder.ctx expr.exp_type
          in
          Some (create_array_get builder loc block arr idx res_type)
      | _ -> fallback ())
    | "%array_safe_set" -> (
      match args with
      | [arr; idx; v] -> Some (create_array_set builder loc block arr idx v)
      | _ -> fallback ())
    | "%array_length" -> (
      match args with
      | [arr] -> Some (create_array_length builder loc block arr)
      | _ -> fallback ())
    | "%floatarray_safe_get" | "%floatarray_unsafe_get" -> (
      match args with
      | [arr; idx] -> Some (create_float_array_get builder loc block arr idx)
      | _ -> fallback ())
    | "%floatarray_safe_set" | "%floatarray_unsafe_set" -> (
      match args with
      | [arr; idx; v] ->
        Some (create_float_array_set builder loc block arr idx v)
      | _ -> fallback ())
    | "%floatarray_length" -> (
      match args with
      | [arr] -> Some (create_float_array_length builder loc block arr)
      | _ -> fallback ())
    | "%makemutable" -> (
      match args with
      | [value] ->
        Some
          (with_block builder block (fun () ->
               Ocaml_ops.Alloc_record_op.create_value builder ~fields:[value]
                 loc))
      | _ -> fallback ())
    | "%field0" -> (
      match args with
      | [ref_val] ->
        let result_type =
          map_ocaml_type_to_mlir ~ocaml_env:expr.exp_env
            (OpBuilder.get_context builder)
            expr.exp_type
        in
        Some
          (with_block builder block (fun () ->
               Ocaml_ops.Record_get_op.create_value builder ~index:0L
                 ~record:ref_val ~result_type loc))
      | _ -> fallback ())
    | "%setfield0" -> (
      match args with
      | [ref_val; value] ->
        Some
          (with_block builder block (fun () ->
               Ocaml_ops.Record_set_op.create_value builder ~index:0L
                 ~record:ref_val ~value loc))
      | _ -> fallback ())
    | "%incr" | "%decr" -> (
      match args with
      | [ref_val] ->
        let ctx = OpBuilder.get_context builder in
        let op_name =
          if String.equal prim.Primitive.prim_name "%incr"
          then Ocaml_ops.Bin_op_kind.Add
          else Ocaml_ops.Bin_op_kind.Sub
        in
        let cur =
          with_block builder block (fun () ->
              Ocaml_ops.Record_get_op.create_value builder ~index:0L
                ~record:ref_val ~result_type:(Ocaml_ops.int_type ctx) loc)
        in
        let one = create_int builder loc block 1 in
        let next = create_binop builder loc block op_name cur one in
        Some
          (with_block builder block (fun () ->
               Ocaml_ops.Record_set_op.create_value builder ~index:0L
                 ~record:ref_val ~value:next loc))
      | _ -> fallback ())
    | _ -> fallback ())
  | Texp_let (_, bindings, body) ->
    let new_env =
      List.fold_left
        (fun acc (binding : Typedtree.value_binding) ->
          let res =
            compile_expr env builder module_block block created_externs
              binding.vb_expr
          in
          match res, binding.vb_pat.pat_desc with
          | Some val_obj, Tpat_var { id; _ } -> (Ident.name id, val_obj) :: acc
          | _ -> acc)
        env bindings
    in
    compile_expr new_env builder module_block block created_externs body
  | Texp_sequence (first, _, second) ->
    ignore
      (compile_expr env builder module_block block created_externs first
        : Value.t option);
    compile_expr env builder module_block block created_externs second
  | Texp_apply (func, args, _, _, _) -> (
    let arg_values =
      List.filter_map
        (fun (_label, arg) ->
          match arg with
          | Typedtree.Arg (expr, _) ->
            compile_expr env builder module_block block created_externs expr
          | Typedtree.Omitted _ -> None)
        args
    in
    match func.exp_desc with
    | Texp_ident { path; _ } -> (
      let address_opt =
        try Some (Env.find_value_address path expr.exp_env) with _ -> None
      in
      match address_opt with
      | Some address -> (
        let resolved =
          try
            match address with
            | Env.Alocal id ->
              let sym = Symbol.for_local_ident id in
              let mangled = Symbol.linkage_name sym |> Linkage_name.to_string in
              Some (None, Ident.name id, mangled)
            | Env.Adot (Env.Aunit cu, _, _pos) ->
              let field_name = Path.last path in
              let mangled = find_linkage_name cu field_name in
              let mod_name = Compilation_unit.name_as_string cu in
              Some (Some mod_name, field_name, mangled)
            | Env.Aunit cu ->
              let sym = Symbol.for_compilation_unit cu in
              let mangled = Symbol.linkage_name sym |> Linkage_name.to_string in
              let mod_name = Compilation_unit.name_as_string cu in
              Some (Some mod_name, Path.last path, mangled)
            | _ -> None
          with _ -> None
        in
        match resolved with
        | Some (module_name_opt, function_name, mangled_name) ->
          let res_type =
            map_ocaml_type_to_mlir ~ocaml_env:expr.exp_env
              (OpBuilder.get_context builder)
              expr.exp_type
          in
          Some
            (create_call builder loc block module_name_opt function_name
               mangled_name arg_values res_type)
        | None -> None)
      | None -> None)
    | _ -> None)
  | Texp_ifthenelse (cond_expr, then_expr, else_expr_opt) -> (
    match
      compile_expr env builder module_block block created_externs cond_expr
    with
    | None -> None
    | Some cond_val -> (
      let ctx = OpBuilder.get_context builder in
      let result_type =
        map_ocaml_type_to_mlir ~ocaml_env:then_expr.exp_env ctx
          then_expr.Typedtree.exp_type
      in
      let then_region = Operation.Region.create () in
      let then_block = Operation.Block.create () in
      Operation.Region.append_owned_block then_region then_block;
      match
        compile_expr env builder module_block then_block created_externs
          then_expr
      with
      | None -> None
      | Some then_val ->
        create_yield builder loc then_block then_val;
        let else_region = Operation.Region.create () in
        let else_block = Operation.Block.create () in
        Operation.Region.append_owned_block else_region else_block;
        let else_ok =
          match else_expr_opt with
          | Some else_expr -> (
            match
              compile_expr env builder module_block else_block created_externs
                else_expr
            with
            | None -> false
            | Some else_val ->
              create_yield builder loc else_block else_val;
              true)
          | None ->
            let unit_val = create_unit builder loc else_block in
            create_yield builder loc else_block unit_val;
            true
        in
        if not else_ok
        then None
        else
          Some
            (with_block builder block (fun () ->
                 Ocaml_ops.If_then_else_op.create_value builder ~cond:cond_val
                   ~result_type ~then_region ~else_region loc))))
  | Texp_record { fields; representation; extended_expression; _ } ->
    (match representation with
    | Types.Record_boxed _ -> ()
    | _ ->
      Ocaml_location.raise_errorf ~loc:expr.exp_loc
        "unsupported record representation");
    let ext_val_opt =
      match extended_expression with
      | Some (ext_expr, _, _) ->
        compile_expr env builder module_block block created_externs ext_expr
      | None -> None
    in
    let ctx = OpBuilder.get_context builder in
    let sorted_fields =
      Array.to_list fields
      |> List.sort (fun (l1, _) (l2, _) ->
          Int.compare l1.Types.lbl_pos l2.Types.lbl_pos)
    in
    let compiled_fields =
      List.filter_map
        (fun (lbl, def) ->
          match def with
          | Typedtree.Overridden (_, field_expr) ->
            compile_expr env builder module_block block created_externs
              field_expr
          | Typedtree.Kept _ -> (
            match ext_val_opt with
            | Some ext_val ->
              let index = Int64.of_int lbl.Types.lbl_pos in
              let result_type =
                map_ocaml_type_to_mlir ~ocaml_env:expr.exp_env ctx
                  lbl.Types.lbl_arg
              in
              Some
                (with_block builder block (fun () ->
                     Ocaml_ops.Record_get_op.create_value builder ~index
                       ~record:ext_val ~result_type loc))
            | None -> None))
        sorted_fields
    in
    Some
      (with_block builder block (fun () ->
           Ocaml_ops.Alloc_record_op.create_value builder
             ~fields:compiled_fields loc))
  | Texp_field (rec_expr, _sort, _lid, lbl, _boxing, _barrier) -> (
    match
      compile_expr env builder module_block block created_externs rec_expr
    with
    | None -> None
    | Some rec_val -> (
      let index = Int64.of_int lbl.Types.lbl_pos in
      match lbl.Types.lbl_repres with
      | Types.Record_boxed _ ->
        let result_type =
          map_ocaml_type_to_mlir ~ocaml_env:expr.exp_env
            (OpBuilder.get_context builder)
            expr.exp_type
        in
        Some
          (with_block builder block (fun () ->
               Ocaml_ops.Record_get_op.create_value builder ~index
                 ~record:rec_val ~result_type loc))
      | _ ->
        Ocaml_location.raise_errorf ~loc:expr.exp_loc
          "unsupported record representation"))
  | Texp_setfield (rec_expr, _mode, _lid, lbl, val_expr) -> (
    match
      ( compile_expr env builder module_block block created_externs rec_expr,
        compile_expr env builder module_block block created_externs val_expr )
    with
    | Some rec_val, Some value -> (
      let index = Int64.of_int lbl.Types.lbl_pos in
      match lbl.Types.lbl_repres with
      | Types.Record_boxed _ ->
        Some
          (with_block builder block (fun () ->
               Ocaml_ops.Record_set_op.create_value builder ~index
                 ~record:rec_val ~value loc))
      | _ ->
        Ocaml_location.raise_errorf ~loc:expr.exp_loc
          "unsupported record representation")
    | _ -> None)
  | Texp_while { wh_cond; wh_body; _ } -> (
    let cond_region = Operation.Region.create () in
    let cond_block = Operation.Block.create () in
    Operation.Region.append_owned_block cond_region cond_block;
    match
      compile_expr env builder module_block cond_block created_externs wh_cond
    with
    | None -> None
    | Some cond_val -> (
      create_yield builder loc cond_block cond_val;
      let body_region = Operation.Region.create () in
      let body_block = Operation.Block.create () in
      Operation.Region.append_owned_block body_region body_block;
      match
        compile_expr env builder module_block body_block created_externs wh_body
      with
      | None -> None
      | Some _ ->
        Some
          (with_block builder block (fun () ->
               Ocaml_ops.While_op.create_value builder ~cond_region ~body_region
                 loc))))
  | Texp_for { for_id; for_from; for_to; for_dir; for_body; _ } -> (
    match
      ( compile_expr env builder module_block block created_externs for_from,
        compile_expr env builder module_block block created_externs for_to )
    with
    | Some lower_val, Some upper_val -> (
      let ctx = OpBuilder.get_context builder in
      let int_type = Ocaml_ops.int_type ctx in
      let direction =
        match for_dir with
        | Asttypes.Upto -> "upto"
        | Asttypes.Downto -> "downto"
      in
      let body_region = Operation.Region.create () in
      let body_block =
        Operation.Block.create_with_args ~arg_types:[int_type] ~loc
      in
      Operation.Region.append_owned_block body_region body_block;
      let iv = Operation.Block.get_argument body_block 0 in
      let loop_env = (Ident.name for_id, iv) :: env in
      match
        compile_expr loop_env builder module_block body_block created_externs
          for_body
      with
      | None -> None
      | Some _ ->
        Some
          (with_block builder block (fun () ->
               Ocaml_ops.For_op.create_value builder ~direction ~lower:lower_val
                 ~upper:upper_val ~body_region loc)))
    | _ -> None)
  | _ -> Ocaml_location.raise_errorf ~loc:expr.exp_loc "unsupported expression"

(* [let f x y = body], with plain unlabelled parameters. Anything richer
   (labels, optional defaults, [function] cases) is left unsupported. *)
let simple_function_binding (binding : Typedtree.value_binding) =
  let simple_param (param : Typedtree.function_param) =
    match param.fp_arg_label, param.fp_kind with
    | Typedtree.Nolabel, Typedtree.Tparam_pat pat -> Some (param.fp_param, pat)
    | _ -> None
  in
  match binding.vb_pat.pat_desc, binding.vb_expr.exp_desc with
  | Tpat_var { id; _ }, Texp_function { params; body = Tfunction_body body; _ }
    ->
    let simple = List.filter_map simple_param params in
    if params <> [] && List.compare_lengths simple params = 0
    then Some (id, simple, body)
    else None
  | _ -> None

let compile_function builder module_block created_externs id params
    (body : Typedtree.expression) =
  let ctx = builder.Builders.OpBuilder.ctx in
  let loc = file_line_col_loc builder body.exp_loc.loc_start in
  let param_types =
    List.map
      (fun (_, (pat : Typedtree.pattern)) ->
        map_ocaml_type_to_mlir ~ocaml_env:pat.pat_env ctx pat.pat_type)
      params
  in
  let result_type =
    map_ocaml_type_to_mlir ~ocaml_env:body.exp_env ctx body.exp_type
  in
  let mangled_name =
    Symbol.for_local_ident id |> Symbol.linkage_name |> Linkage_name.to_string
  in
  let block =
    create_function builder loc module_block (Ident.name id) mangled_name
      param_types result_type
  in
  let env =
    List.mapi
      (fun i (param_id, _) ->
        Ident.name param_id, Operation.Block.get_argument block i)
      params
  in
  match compile_expr env builder module_block block created_externs body with
  | Some value -> create_return builder loc block value
  | None ->
    Ocaml_location.raise_errorf ~loc:body.exp_loc "unsupported function body"

let compile_structure builder module_block entry_block created_externs
    (impl : Typedtree.implementation) =
  let global_env = ref [] in
  List.iter
    (fun (item : Typedtree.structure_item) ->
      match item.str_desc with
      | Tstr_eval (expr, _, _) ->
        ignore
          (compile_expr !global_env builder module_block entry_block
             created_externs expr
            : Value.t option)
      | Tstr_value (_, bindings) ->
        let new_bindings =
          List.filter_map
            (fun (binding : Typedtree.value_binding) ->
              match simple_function_binding binding with
              | Some (id, params, body) ->
                compile_function builder module_block created_externs id params
                  body;
                None
              | None -> (
                match
                  compile_expr !global_env builder module_block entry_block
                    created_externs binding.vb_expr
                with
                | Some val_obj -> (
                  match binding.vb_pat.pat_desc with
                  | Tpat_var { id; _ } -> Some (Ident.name id, val_obj)
                  | _ -> None)
                | None -> None))
            bindings
        in
        global_env := new_bindings @ !global_env
      | _ -> ())
    impl.structure.str_items

let compile_from_typed ~module_name ~output_prefix ~ppf_dump _impl =
  Format.fprintf ppf_dump "Compiling module %s to MLIR\n%!" module_name;
  let ctx = MlirContext.create () in
  let raw_ctx = Bindings.Ir.mlir_context_ptr ctx.raw in
  (* Register custom ocaml dialect on the context *)
  Caml_bindings.register_ocaml_dialect raw_ctx;
  (* Register all dialects *)
  let registry = Bindings.Ir.mlirDialectRegistryCreate () in
  Bindings.RegisterEverything.mlirRegisterAllDialects registry;
  Bindings.Ir.mlirContextAppendDialectRegistry ctx.raw registry;
  Bindings.Ir.mlirContextLoadAllAvailableDialects ctx.raw;
  Bindings.RegisterEverything.mlirRegisterAllLLVMTranslations ctx.raw;
  Bindings.Ir.mlirDialectRegistryDestroy registry;
  let builder = OpBuilder.create ctx in
  let loc = OpBuilder.get_unknown_loc builder in
  (* Create ocaml.module operation as the top-level operation. *)
  let region = Operation.Region.create () in
  let block = Operation.Block.create () in
  Operation.Region.append_owned_block region block;
  let ocaml_mod =
    Ocaml_ops.Module_op.create builder ~sym_name:module_name ~body:region loc
  in
  let created_externs = ref StringSet.empty in
  (* Create ocaml.entry operation *)
  let entry_region = Operation.Region.create () in
  let entry_block = Operation.Block.create () in
  Operation.Region.append_owned_block entry_region entry_block;
  ignore
    (with_block builder block (fun () ->
         Ocaml_ops.Entry_op.create builder ~body:entry_region loc)
      : Operation.t);
  compile_structure builder block entry_block created_externs _impl;
  let oc = open_out (output_prefix ^ ".mlir") in
  output_string oc (Operation.to_string ~debug_info:true ocaml_mod);
  close_out oc;
  let std_mod = Lower_to_llvm.lower_module ~module_name ocaml_mod in
  let std_op = BuiltinOps.ModuleOp.get_operation std_mod in
  let std_oc = open_out (output_prefix ^ "_std.mlir") in
  output_string std_oc (Operation.to_string std_op);
  close_out std_oc;
  let open Target.Llvmir in
  Llvm.initialize_native_target ();
  let llvm_ctx = Llvm.Context.create () in
  let llvm_mod = Llvm.Module.create_from_mlir_module std_mod llvm_ctx in
  Llvm.Module.set_function_and_calls_cc llvm_mod ~name:"caml_c_call" ~cc:129;
  let ident = "OCaml MLIR dialect unknown" in
  Llvm.Module.add_ident_metadata llvm_mod llvm_ctx ident;
  let source_filename = Filename.basename output_prefix ^ ".ml" in
  Llvm.Module.set_identifier_and_source_file_name llvm_mod
    ~ident:source_filename ~source_filename;
  let triple = Llvm.get_default_target_triple () in
  Llvm.Module.set_target llvm_mod triple;
  let target = Llvm.get_target_from_triple triple in
  let tm =
    Llvm.create_target_machine target triple "generic" ""
      LLVMCodeGenLevelDefault LLVMRelocDefault LLVMCodeModelDefault
  in
  Llvm.Module.set_data_layout_from_target_machine llvm_mod tm;
  Llvm.Module.print_to_file llvm_mod (output_prefix ^ ".ll");
  Llvm.target_machine_emit_to_file tm llvm_mod.raw (output_prefix ^ ".o")
    LLVMObjectFile;
  Format.fprintf ppf_dump "Generated object file: %s.o\n%!" output_prefix
