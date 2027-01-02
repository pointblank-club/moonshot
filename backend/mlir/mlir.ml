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

let ocaml_record_type = Ocaml_ops.record_type

let ocaml_value_type = Ocaml_ops.value_type

type st =
  { builder : OpBuilder.t;
    module_block : Operation.Block.t;
    created_externs : StringSet.t ref;
    module_name : string;
    tmc_arguments : Typedtree.expression list
  }

let unsupported ~loc fmt = Ocaml_location.raise_errorf ~loc fmt

exception Unsupported_type of Types.type_expr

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

(* Compare two tagged ints or boxed floats, yielding an OCaml bool. *)
let create_cmp builder loc block predicate lhs rhs =
  with_block builder block (fun () ->
      Ocaml_ops.Cmp_op.create_value builder ~predicate ~lhs ~rhs loc)

let create_not builder loc block value =
  with_block builder block (fun () ->
      Ocaml_ops.Not_op.create_value builder ~value loc)

let create_coerce builder loc block value result_type =
  if Type.equal (Value.get_type value) result_type
  then value
  else
    with_block builder block (fun () ->
        Ocaml_ops.Coerce_op.create_value builder ~value ~result_type loc)

let create_global builder loc block symbol =
  with_block builder block (fun () ->
      Ocaml_ops.Global_op.create_value builder ~symbol loc)

let create_empty_block builder loc block =
  with_block builder block (fun () ->
      Ocaml_ops.Empty_block_op.create_value builder loc)

let create_alloc_block builder loc block tag fields =
  with_block builder block (fun () ->
      Ocaml_ops.Alloc_block_op.create_value builder ~tag:(Int64.of_int tag)
        ~fields loc)

let create_block_get builder loc block value index result_type =
  with_block builder block (fun () ->
      Ocaml_ops.Block_get_op.create_value builder ~index:(Int64.of_int index)
        ~block:value ~result_type loc)

let create_block_set ?(initialize = false) builder loc block target index value
    =
  let initialize =
    if initialize then Some (OpBuilder.get_unit_attr builder) else None
  in
  with_block builder block (fun () ->
      Ocaml_ops.Block_set_op.create_value builder ~index:(Int64.of_int index)
        ?initialize ~block:target ~value loc)

let create_is_int builder loc block value =
  with_block builder block (fun () ->
      Ocaml_ops.Is_int_op.create_value builder ~value loc)

let create_get_tag builder loc block value =
  with_block builder block (fun () ->
      Ocaml_ops.Get_tag_op.create_value builder ~value loc)

let create_record_get builder loc block record index result_type =
  with_block builder block (fun () ->
      Ocaml_ops.Record_get_op.create_value builder ~index:(Int64.of_int index)
        ~record ~result_type loc)

let create_record_set builder loc block record index value =
  with_block builder block (fun () ->
      Ocaml_ops.Record_set_op.create_value builder ~index:(Int64.of_int index)
        ~record ~value loc)

let create_yield builder loc block value =
  ignore
    (with_block builder block (fun () ->
         Ocaml_ops.Yield_op.create builder ~value loc)
      : Operation.t)

let create_return builder loc block value =
  ignore
    (with_block builder block (fun () ->
         Ocaml_ops.Return_op.create builder ~value loc)
      : Operation.t)

let single_block_region ?(arg_types = []) loc =
  let region = Operation.Region.create () in
  let block = Operation.Block.create_with_args ~arg_types ~loc in
  Operation.Region.append_owned_block region block;
  region, block

(* [if cond then then_ else else_], each branch built in its own block and
   coerced to [result_type]. *)
let create_if builder loc block ~cond ~result_type ~then_ ~else_ =
  let branch f =
    let region, branch_block = single_block_region loc in
    let value = f branch_block in
    create_yield builder loc branch_block
      (create_coerce builder loc branch_block value result_type);
    region
  in
  let then_region = branch then_ in
  let else_region = branch else_ in
  with_block builder block (fun () ->
      Ocaml_ops.If_then_else_op.create_value builder ~cond ~result_type
        ~then_region ~else_region loc)

(* Calls the C function [symbol] of the runtime (or of a C stub) with OCaml
   values, through [caml_c_call]. *)
let create_runtime_call ?(noalloc = false) ?(unboxed_float = false) st loc block
    symbol args result_type =
  let builder = st.builder in
  if not (StringSet.mem symbol !(st.created_externs))
  then (
    let function_type =
      OpBuilder.get_function_type builder
        (List.map Value.get_type args)
        [result_type]
    in
    ignore
      (with_block builder st.module_block (fun () ->
           Ocaml_ops.Extern_op.create builder ~sym_name:symbol ~function_type
             ~target:symbol loc)
        : Operation.t);
    st.created_externs := StringSet.add symbol !(st.created_externs));
  let noalloc = if noalloc then Some 1L else None in
  let unboxed_float = if unboxed_float then Some 1L else None in
  with_block builder block (fun () ->
      Ocaml_ops.Extern_call_op.create_value builder ~callee:symbol ?noalloc
        ?unboxed_float ~args ~result_type loc)

(* Types *)

let predef_value_types =
  Predef.
    [ path_exn;
      path_list;
      path_option;
      path_lazy_t;
      path_int32;
      path_int64;
      path_nativeint;
      path_extension_constructor ]

let is_predef_path path =
  match path with Path.Pident id -> Ident.is_predef id | _ -> false

let expand env ty = Ctype.expand_head env ty

let is_constr_type env path ty =
  match Types.get_desc (expand env ty) with
  | Types.Tconstr (p, _, _) -> Path.same p path
  | _ -> false

let is_float_type env = is_constr_type env Predef.path_float

let is_string_type env ty =
  is_constr_type env Predef.path_string ty
  || is_constr_type env Predef.path_bytes ty

(* Types whose values are always immediates, compared as tagged words. *)
let is_immediate_type env ty =
  List.exists
    (fun path -> is_constr_type env path ty)
    Predef.[path_int; path_char; path_bool; path_unit]

type array_kind =
  | Float_array
  | Value_array
  | Generic_array

(* Like native code, an array whose element type might be [float] is only known
   to be flat or not at runtime. *)
let array_kind env elt_ty =
  let elt_ty = expand env elt_ty in
  match Types.get_desc elt_ty with
  | Types.Tconstr (path, _, _) when Path.same path Predef.path_float ->
    Float_array
  | Types.Tconstr (path, _, _) when is_predef_path path -> Value_array
  | Types.Tconstr (path, _, _) -> (
    match Env.find_type path env with
    | { Types.type_kind = Types.Type_abstract _; _ } -> Generic_array
    | _ -> Value_array
    | exception Not_found -> Generic_array)
  | Types.Tvar _ | Types.Tunivar _ | Types.Tpoly _ -> Generic_array
  | _ -> Value_array

let array_element_kind env array_ty =
  match Types.get_desc (expand env array_ty) with
  | Types.Tconstr (path, [elt_ty], _) when Path.same path Predef.path_array ->
    array_kind env elt_ty
  | Types.Tconstr (path, [], _) when Path.same path Predef.path_floatarray ->
    Float_array
  | _ -> Generic_array

(* Like native code, literals of more than four constants are static data that
   each evaluation copies (see [Translcore]). *)
let constant_array_literal ctx kind (elements : Typedtree.expression list) =
  let constants value =
    List.fold_right
      (fun (e : Typedtree.expression) acc ->
        match acc, e.exp_desc with
        | Some values, Texp_constant c ->
          Option.map (fun v -> v :: values) (value c)
        | _ -> None)
      elements (Some [])
  in
  let dense element_type print values =
    Attribute.parse ctx
      (Printf.sprintf "array<%s: %s>" element_type
         (String.concat ", " (List.map print values)))
  in
  if List.compare_length_with elements 4 <= 0
  then None
  else
    match kind with
    | Float_array ->
      constants (function
        | Const_float f -> Some (Int64.bits_of_float (float_of_string f))
        | _ -> None)
      |> Option.map (dense "f64" (Printf.sprintf "0x%016Lx"))
    | Value_array ->
      constants (function
        | Const_int n -> Some n
        | Const_char c -> Some (Char.code c)
        | _ -> None)
      |> Option.map (dense "i64" string_of_int)
    | Generic_array -> None

let rec map_ocaml_type_to_mlir ?(ocaml_env = Env.empty) ctx ty =
  let ty = expand ocaml_env ty in
  match Types.get_desc ty with
  | Types.Tconstr (path, args, _) -> map_constr ocaml_env ctx ty path args
  | Types.Tvar _ | Types.Tunivar _ | Types.Ttuple _ | Types.Tvariant _
  | Types.Tobject _ | Types.Tpackage _ ->
    ocaml_value_type ctx
  | Types.Tpoly (ty, _) -> map_ocaml_type_to_mlir ~ocaml_env ctx ty
  | Types.Tarrow _ -> Ocaml_ops.closure_type ctx
  | _ -> raise (Unsupported_type ty)

and map_constr env ctx ty path args =
  let is path' = Path.same path path' in
  if is Predef.path_int || is Predef.path_char
  then ocaml_int_type ctx
  else if is Predef.path_string || is Predef.path_bytes
  then ocaml_string_type ctx
  else if is Predef.path_float
  then ocaml_float_type ctx
  else if is Predef.path_bool
  then ocaml_bool_type ctx
  else if is Predef.path_unit
  then ocaml_unit_type ctx
  else if is Predef.path_floatarray
  then ocaml_float_array_type ctx
  else if is Predef.path_unboxed_int
  then Ocaml_ops.int64_utype ctx
  else if is Predef.path_lexing_position
  then ocaml_record_type ctx
  else if is Predef.path_unboxed_int64
  then Ocaml_ops.int64_utype ctx
  else if is Predef.path_array
  then
    match args with
    | [elt_ty] when array_kind env elt_ty = Float_array ->
      ocaml_float_array_type ctx
    | _ -> ocaml_array_type ctx
  else if List.exists is predef_value_types
  then ocaml_value_type ctx
  else if is_predef_path path
  then raise (Unsupported_type ty)
  else
    match Env.find_type path env with
    | { Types.type_kind = Types.Type_record (_, Types.Record_boxed _, _); _ } ->
      ocaml_record_type ctx
    | { Types.type_kind = Types.Type_record (_, Types.Record_float, _); _ } ->
      ocaml_float_array_type ctx
    | { Types.type_kind =
          Types.Type_record (_, (Types.Record_ufloat | Types.Record_mixed _), _);
        _
      }
    | { Types.type_kind = Types.Type_record_unboxed_product _; _ } ->
      raise (Unsupported_type ty)
    | _ -> ocaml_value_type ctx
    | exception Not_found -> ocaml_value_type ctx

let map_type st env ty =
  map_ocaml_type_to_mlir ~ocaml_env:env (OpBuilder.get_context st.builder) ty

let create_call builder loc block module_name function_name mangled_name args
    result_type =
  with_block builder block (fun () ->
      Ocaml_ops.Call_op.create_value builder ?module_name ~function_name
        ~mangled_name ~args ~result_type loc)

let create_apply builder loc block callee args result_type =
  with_block builder block (fun () ->
      Ocaml_ops.Apply_op.create_value builder ~callee ~args ~result_type loc)

(* The body block carries the parameters as block arguments; the caller fills it
   in and terminates it with ocaml.return. *)
let create_function builder loc module_block sym_name mangled_name param_types
    result_type =
  let body, block = single_block_region ~arg_types:param_types loc in
  let function_type =
    OpBuilder.get_function_type builder param_types [result_type]
  in
  ignore
    (with_block builder module_block (fun () ->
         Ocaml_ops.Function_op.create builder ~sym_name ~mangled_name
           ~function_type ~body loc)
      : Operation.t);
  block

(* Functions *)

(* A function whose code is known at a call site, so that full applications
   become direct calls. [takes_env] functions receive their closure as an extra
   last argument. *)
type known_function =
  { name : string;
    mangled_name : string;
    param_types : Type.t list;
    result_type : Type.t;
    takes_env : bool
  }

let arity known = List.length known.param_types

module Value_tbl = Hashtbl.Make (struct
  type t = Value.t

  let ptr v = Bindings.Ir.mlir_value_ptr v.Value.raw

  let equal a b = Nativeint.equal (ptr a) (ptr b)

  let hash v = Hashtbl.hash (ptr v)
end)

let known_closures : known_function Value_tbl.t = Value_tbl.create 16

(* Mangled function name to the symbol of its static closure. *)
let static_closure_symbols : (string, string) Hashtbl.t = Hashtbl.create 16

let reset_function_tables () =
  Value_tbl.reset known_closures;
  Hashtbl.reset static_closure_symbols

type callee =
  | Top_level of known_function
  | Known of known_function * Value.t
  | Unknown of Value.t

let callee_of_value value =
  match Value_tbl.find_opt known_closures value with
  | Some known -> Known (known, value)
  | None -> Unknown value

(* Native code passes ten arguments in registers and up to 64 others in the
   domain state, the closure being the last one. *)
let max_closure_arity = 73

let check_closure_arity ~loc known =
  if arity known > max_closure_arity
  then
    Ocaml_location.raise_errorf ~loc
      "functions of more than %d parameters cannot be closures yet"
      max_closure_arity

let mangled_name_of_ident id =
  Symbol.for_local_ident id |> Symbol.linkage_name |> Linkage_name.to_string

let create_closure_symbol builder loc block known symbol =
  let closure =
    with_block builder block (fun () ->
        Ocaml_ops.Closure_symbol_op.create_value builder ~symbol loc)
  in
  Value_tbl.replace known_closures closure known;
  closure

let static_closure builder loc module_block block known =
  let symbol =
    match Hashtbl.find_opt static_closure_symbols known.mangled_name with
    | Some symbol -> symbol
    | None ->
      let symbol = known.mangled_name ^ "_closure" in
      ignore
        (with_block builder module_block (fun () ->
             Ocaml_ops.Static_closure_op.create builder ~symbol
               ~function_:known.mangled_name loc)
          : Operation.t);
      Hashtbl.replace static_closure_symbols known.mangled_name symbol;
      symbol
  in
  create_closure_symbol builder loc block known symbol

let arrow_parts ~loc ocaml_env ty =
  match Types.get_desc (expand ocaml_env ty) with
  | Types.Tarrow (_, arg, res, _) when Btype.tpoly_is_mono arg ->
    Btype.tpoly_get_mono arg, res
  | _ ->
    Ocaml_location.raise_errorf ~loc "expected a function type, got %a"
      Printtyp.type_expr ty

(* The argument types and the result type of a function of type [ty] applied to
   [arity] arguments. *)
let rec split_arrows ~loc ocaml_env arity ty =
  if arity = 0
  then [], ty
  else
    let arg, res = arrow_parts ~loc ocaml_env ty in
    let args, res = split_arrows ~loc ocaml_env (arity - 1) res in
    arg :: args, res

(* Names *)

type component_kind =
  | Value_component
  | Module_component
  | Extension_component

(* Where a structure-level value lives: field [index] of the static block
   [symbol]. *)
type global =
  { symbol : string;
    index : int
  }

type binding =
  | Local of Value.t
  | Global of global
  | Function of known_function
  | Primitive of Primitive.description * Typedtree.expression
  | Structure of
      { value : binding;
        fields : ((component_kind * string) * binding) list
      }

type env = binding Ident.Map.t

let unit_symbol cu =
  Symbol.for_compilation_unit cu
  |> Symbol.linkage_name |> Linkage_name.to_string

let rec resolve_path (env : env) kind path =
  match (path : Path.t) with
  | Pident id -> Ident.Map.find_opt id env
  | Pdot (parent, name) -> (
    match resolve_path env Module_component parent with
    | Some (Structure { fields; _ }) -> List.assoc_opt (kind, name) fields
    | _ -> None)
  | _ -> None

let load_global st loc block { symbol; index } result_type =
  let base = create_global st.builder loc block symbol in
  create_block_get st.builder loc block base index result_type

let store_global st loc block { symbol; index } value =
  let base = create_global st.builder loc block symbol in
  ignore
    (create_block_set ~initialize:true st.builder loc block base index value
      : Value.t)

(* The runtime value of a binding that is not a direct function. *)
let rec binding_value st loc block ~(error_loc : Ocaml_location.t) name binding
    result_type =
  match binding with
  | Local value -> create_coerce st.builder loc block value result_type
  | Global global -> load_global st loc block global result_type
  | Structure { value; _ } ->
    binding_value st loc block ~error_loc name value result_type
  | Function known ->
    check_closure_arity ~loc:error_loc known;
    create_coerce st.builder loc block
      (static_closure st.builder loc st.module_block block known)
      result_type
  | Primitive _ ->
    unsupported ~loc:error_loc "the primitive %s is used as a first-class value"
      name

(* The value at [address], found by [Env]: identifiers of the unit being
   compiled, functor parameters among them, are bound in [env]. *)
let rec compile_address st env loc block ~(error_loc : Ocaml_location.t) path
    address =
  let value_type = ocaml_value_type (OpBuilder.get_context st.builder) in
  match (address : Env.address) with
  | Aunit cu ->
    Compilenv.require_global cu;
    create_global st.builder loc block (unit_symbol cu)
  | Adot (parent, _, pos) ->
    let parent = compile_address st env loc block ~error_loc path parent in
    create_block_get st.builder loc block parent pos value_type
  | Alocal id -> (
    match Ident.Map.find_opt id env with
    | Some binding ->
      binding_value st loc block ~error_loc (Ident.name id) binding value_type
    | None ->
      unsupported ~loc:error_loc "unbound identifier %s" (Path.name path))

let lookup_address ~(error_loc : Ocaml_location.t) find path ocaml_env =
  try find path ocaml_env
  with Not_found ->
    unsupported ~loc:error_loc "unbound identifier %s" (Path.name path)

let extension_constructor_value st loc block env ~ocaml_env ~error_loc path =
  let value_type = ocaml_value_type (OpBuilder.get_context st.builder) in
  match (path : Path.t) with
  | Pident id when Ident.is_predef id ->
    create_global st.builder loc block ("caml_exn_" ^ Ident.name id)
  | _ -> (
    match resolve_path env Extension_component path with
    | Some binding ->
      binding_value st loc block ~error_loc (Path.name path) binding value_type
    | None ->
      compile_address st env loc block ~error_loc path
        (lookup_address ~error_loc Env.find_constructor_address path ocaml_env))

let create_raise st loc block ~kind exn result_type =
  let exn =
    create_coerce st.builder loc block exn
      (ocaml_value_type (OpBuilder.get_context st.builder))
  in
  with_block st.builder block (fun () ->
      Ocaml_ops.Raise_op.create_value st.builder ~kind ~exn ~result_type loc)

(* [Match_failure] and [Assert_failure] carry the source position, as [(file,
   line, column)], like in native code. *)
let raise_located_failure st block ~(loc : Ocaml_location.t) exn_name =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let mloc = file_line_col_loc builder loc.loc_start in
  let start = loc.loc_start in
  let position =
    create_alloc_block builder mloc block 0
      [ create_string builder mloc block start.pos_fname;
        create_int builder mloc block start.pos_lnum;
        create_int builder mloc block (start.pos_cnum - start.pos_bol) ]
  in
  let exn =
    create_alloc_block builder mloc block 0
      [create_global builder mloc block ("caml_exn_" ^ exn_name); position]
  in
  create_raise st mloc block ~kind:"regular" exn (ocaml_value_type ctx)

let raise_match_failure st block ~loc =
  raise_located_failure st block ~loc "Match_failure"

let raise_assert_failure st block ~loc =
  raise_located_failure st block ~loc "Assert_failure"

(* Data *)

let create_exception_constructor st loc block name =
  let ctx = OpBuilder.get_context st.builder in
  let name = create_string st.builder loc block name in
  let id =
    create_runtime_call st loc block "caml_fresh_oo_id"
      [create_unit st.builder loc block]
      (ocaml_int_type ctx)
  in
  create_alloc_block st.builder loc block Obj.object_tag [name; id]

let boxed_integer_constant st loc block symbol literal =
  let ctx = OpBuilder.get_context st.builder in
  create_runtime_call st loc block symbol
    [create_string st.builder loc block literal]
    (ocaml_value_type ctx)

let field_offset (lbl : Types.label_description) =
  match lbl.lbl_repres with
  | Record_inlined (Extension _, _, _) -> lbl.lbl_pos + 1
  | _ -> lbl.lbl_pos

let record_field_get st loc block ~(error_loc : Ocaml_location.t) record
    (lbl : Types.label_description) result_type =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  match lbl.lbl_repres with
  | Record_boxed _ ->
    create_record_get builder loc block
      (create_coerce builder loc block record (ocaml_record_type ctx))
      lbl.lbl_pos result_type
  | Record_float ->
    let array =
      create_coerce builder loc block record (ocaml_float_array_type ctx)
    in
    create_coerce builder loc block
      (create_float_array_get builder loc block array
         (create_int builder loc block lbl.lbl_pos))
      result_type
  | Record_inlined (_, Constructor_uniform_value, _) ->
    create_block_get builder loc block record (field_offset lbl) result_type
  | Record_unboxed -> create_coerce builder loc block record result_type
  | Record_inlined (_, Constructor_mixed _, _) | Record_ufloat | Record_mixed _
    ->
    unsupported ~loc:error_loc "unsupported record representation"

let array_length st loc block kind array =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  match kind with
  | Float_array ->
    create_float_array_length builder loc block
      (create_coerce builder loc block array (ocaml_float_array_type ctx))
  | Value_array | Generic_array ->
    create_array_length builder loc block
      (create_coerce builder loc block array (ocaml_array_type ctx))

(* Runs [inline] when [index] is within the bounds of [array], and the runtime's
   checked access [checked] (which raises) otherwise. *)
let bounds_checked st loc block kind array index ~result_type ~inline ~checked =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let length = array_length st loc block kind array in
  let in_bounds =
    create_if builder loc block
      ~cond:
        (create_cmp builder loc block Ocaml_ops.Cmp_pred.Ge index
           (create_int builder loc block 0))
      ~result_type:(ocaml_bool_type ctx)
      ~then_:(fun b ->
        create_cmp builder loc b Ocaml_ops.Cmp_pred.Lt index length)
      ~else_:(fun b -> create_bool builder loc b false)
  in
  create_if builder loc block ~cond:in_bounds ~result_type ~then_:inline
    ~else_:checked

let array_get st loc block ~safe kind array index result_type =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let inline block =
    match kind with
    | Float_array ->
      create_float_array_get builder loc block
        (create_coerce builder loc block array (ocaml_float_array_type ctx))
        index
    | Value_array ->
      create_array_get builder loc block
        (create_coerce builder loc block array (ocaml_array_type ctx))
        index result_type
    | Generic_array ->
      let is_float =
        create_cmp builder loc block Ocaml_ops.Cmp_pred.Eq
          (create_get_tag builder loc block array)
          (create_int builder loc block Obj.double_array_tag)
      in
      create_if builder loc block ~cond:is_float ~result_type
        ~then_:(fun b ->
          create_coerce builder loc b
            (create_float_array_get builder loc b
               (create_coerce builder loc b array (ocaml_float_array_type ctx))
               index)
            result_type)
        ~else_:(fun b ->
          create_array_get builder loc b
            (create_coerce builder loc b array (ocaml_array_type ctx))
            index result_type)
  in
  let runtime symbol block =
    create_runtime_call st loc block symbol [array; index] result_type
  in
  if safe
  then
    bounds_checked st loc block kind array index ~result_type ~inline
      ~checked:(runtime "caml_array_get")
  else inline block

let array_set st loc block ~safe kind array index value =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let inline block =
    match kind with
    | Float_array ->
      create_float_array_set builder loc block
        (create_coerce builder loc block array (ocaml_float_array_type ctx))
        index
        (create_coerce builder loc block value (ocaml_float_type ctx))
    | Value_array ->
      create_array_set builder loc block
        (create_coerce builder loc block array (ocaml_array_type ctx))
        index value
    | Generic_array ->
      let is_float =
        create_cmp builder loc block Ocaml_ops.Cmp_pred.Eq
          (create_get_tag builder loc block array)
          (create_int builder loc block Obj.double_array_tag)
      in
      create_if builder loc block ~cond:is_float
        ~result_type:(ocaml_unit_type ctx)
        ~then_:(fun b ->
          create_float_array_set builder loc b
            (create_coerce builder loc b array (ocaml_float_array_type ctx))
            index
            (create_coerce builder loc b value (ocaml_float_type ctx)))
        ~else_:(fun b ->
          create_array_set builder loc b
            (create_coerce builder loc b array (ocaml_array_type ctx))
            index value)
  in
  let runtime symbol block =
    create_runtime_call st loc block symbol [array; index; value]
      (ocaml_unit_type ctx)
  in
  if safe
  then
    bounds_checked st loc block kind array index
      ~result_type:(ocaml_unit_type ctx) ~inline
      ~checked:(runtime "caml_array_set")
  else inline block

(* Lazy values *)

let force_lazy_block st loc block ~(error_loc : Ocaml_location.t) =
  let modname = "CamlinternalLazy" in
  match
    let ocaml_env =
      Env.add_persistent_structure
        (Ident.create_persistent modname)
        (Lazy.force Env.initial)
    in
    let _, _, ocaml_env = Env.open_pers_signature modname ocaml_env in
    let path, _ =
      Env.find_value_by_name_lazy (Longident.Lident "force_lazy_block")
        ocaml_env
    in
    path, Env.find_value_address path ocaml_env
  with
  | path, address ->
    compile_address st Ident.Map.empty loc block ~error_loc path address
  | exception Not_found ->
    unsupported ~loc:error_loc "%s.force_lazy_block is not available" modname

(* [Lazy.force value], inlining the tag tests of native code. *)
let lazy_force st block ~loc ~error_loc value result_type =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let value = create_coerce builder loc block value (ocaml_value_type ctx) in
  create_if builder loc block
    ~cond:(create_is_int builder loc block value)
    ~result_type
    ~then_:(fun _ -> value)
    ~else_:(fun b ->
      let tag = create_get_tag builder loc b value in
      let has_tag t b =
        create_cmp builder loc b Ocaml_ops.Cmp_pred.Eq tag
          (create_int builder loc b t)
      in
      create_if builder loc b
        ~cond:(has_tag Runtimetags.forward_tag b)
        ~result_type
        ~then_:(fun b -> create_block_get builder loc b value 0 result_type)
        ~else_:(fun b ->
          let unforced =
            create_if builder loc b
              ~cond:(has_tag Runtimetags.lazy_tag b)
              ~result_type:(ocaml_bool_type ctx)
              ~then_:(fun b -> create_bool builder loc b true)
              ~else_:(has_tag Runtimetags.forcing_tag)
          in
          create_if builder loc b ~cond:unforced ~result_type
            ~then_:(fun b ->
              create_apply builder loc b
                (create_coerce builder loc b
                   (force_lazy_block st loc b ~error_loc)
                   (Ocaml_ops.closure_type ctx))
                [value] result_type)
            ~else_:(fun _ -> value)))

(* Pattern matching *)

let is_single_constructor (cd : Types.constructor_description) =
  match cd.cstr_tag with
  | Ordinary _ -> cd.cstr_consts + cd.cstr_nonconsts = 1
  | Extension _ | Null -> false

(* Patterns that match every value of their type. *)
let rec irrefutable (pat : Typedtree.pattern) =
  match pat.pat_desc with
  | Tpat_any | Tpat_var _ -> true
  | Tpat_alias { pattern; _ } -> irrefutable pattern
  | Tpat_tuple pats -> List.for_all (fun (_, p) -> irrefutable p) pats
  | Tpat_record (fields, _) ->
    List.for_all (fun (_, _, p) -> irrefutable p) fields
  | Tpat_construct (_, cd, pats, _) ->
    is_single_constructor cd && List.for_all irrefutable pats
  | Tpat_or (p1, p2, _) -> irrefutable p1 || irrefutable p2
  | Tpat_lazy pat -> irrefutable pat
  | _ -> false

let int_equal st loc block value n =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  create_cmp builder loc block Ocaml_ops.Cmp_pred.Eq
    (create_coerce builder loc block value (ocaml_int_type ctx))
    (create_int builder loc block n)

let physical_equal st loc block lhs rhs =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let word v = create_coerce builder loc block v (ocaml_int_type ctx) in
  create_cmp builder loc block Ocaml_ops.Cmp_pred.Eq (word lhs) (word rhs)

(* Short-circuit conjunction of tests; [None] stands for a test that always
   succeeds. Each test is built only where the previous ones hold, so it may
   read fields they guarantee to exist. *)
let rec conj st loc block tests =
  match tests with
  | [] -> None
  | test :: rest -> (
    match test block, rest with
    | None, _ -> conj st loc block rest
    | Some cond, [] -> Some cond
    | Some cond, _ :: _ ->
      let builder = st.builder in
      Some
        (create_if builder loc block ~cond
           ~result_type:(ocaml_bool_type (OpBuilder.get_context builder))
           ~then_:(fun b ->
             match conj st loc b rest with
             | Some c -> c
             | None -> create_bool builder loc b true)
           ~else_:(fun b -> create_bool builder loc b false)))

let field_value st loc block value index =
  create_block_get st.builder loc block value index
    (ocaml_value_type (OpBuilder.get_context st.builder))

let constant_test st loc block ~(error_loc : Ocaml_location.t) value
    (const : Typedtree.constant) =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let boxed_equal symbol literal =
    create_runtime_call st loc block "caml_equal"
      [ create_coerce builder loc block value (ocaml_value_type ctx);
        boxed_integer_constant st loc block symbol literal ]
      (ocaml_bool_type ctx)
  in
  match const with
  | Const_int n -> int_equal st loc block value n
  | Const_char c -> int_equal st loc block value (Char.code c)
  | Const_string (s, _, _) ->
    create_runtime_call st loc block "caml_string_equal"
      [ create_coerce builder loc block value (ocaml_string_type ctx);
        create_string builder loc block s ]
      (ocaml_bool_type ctx)
  | Const_float f ->
    create_cmp builder loc block Ocaml_ops.Cmp_pred.Eq
      (create_coerce builder loc block value (ocaml_float_type ctx))
      (create_float builder loc block (float_of_string f))
  | Const_int32 n -> boxed_equal "caml_int32_of_string" (Int32.to_string n)
  | Const_int64 n -> boxed_equal "caml_int64_of_string" (Int64.to_string n)
  | Const_nativeint n ->
    boxed_equal "caml_nativeint_of_string" (Nativeint.to_string n)
  | _ -> unsupported ~loc:error_loc "unsupported constant pattern"

(* [Some cond] when [value] may fail to be built with [cd]. *)
let constructor_test st loc block env ~ocaml_env ~error_loc value
    (cd : Types.constructor_description) =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let as_value v = create_coerce builder loc v value (ocaml_value_type ctx) in
  match cd.cstr_tag, cd.cstr_repr with
  | _, Variant_unboxed -> None
  | Ordinary _, _ when is_single_constructor cd -> None
  | Ordinary { runtime_tag; _ }, _ when cd.cstr_constant ->
    Some (int_equal st loc block value runtime_tag)
  | Ordinary { runtime_tag; _ }, _ ->
    let tag_test b =
      if cd.cstr_nonconsts = 1
      then None
      else
        Some
          (int_equal st loc b
             (create_get_tag builder loc b (as_value b))
             runtime_tag)
    in
    let block_test b =
      if cd.cstr_consts = 0
      then None
      else
        Some
          (create_not builder loc b (create_is_int builder loc b (as_value b)))
    in
    conj st loc block [block_test; tag_test]
  | Extension path, _ ->
    let ctor =
      extension_constructor_value st loc block env ~ocaml_env ~error_loc path
    in
    let candidate =
      if cd.cstr_constant
      then value
      else field_value st loc block (as_value block) 0
    in
    Some (physical_equal st loc block candidate ctor)
  | Null, _ -> unsupported ~loc:error_loc "unsupported constructor pattern"

(* The value matched by the [i]-th argument pattern of [cd]. *)
let constructor_argument st loc block (cd : Types.constructor_description) value
    i =
  match cd.cstr_repr, cd.cstr_inlined, cd.cstr_tag with
  | Variant_unboxed, _, _ | _, Some _, _ -> value
  | _, None, Extension _ -> field_value st loc block value (i + 1)
  | _, None, _ -> field_value st loc block value i

let rec pattern_test st env block (pat : Typedtree.pattern) value =
  if irrefutable pat
  then None
  else
    let builder = st.builder in
    let ctx = OpBuilder.get_context builder in
    let loc = file_line_col_loc builder pat.pat_loc.loc_start in
    let error_loc = pat.pat_loc in
    let as_value b = create_coerce builder loc b value (ocaml_value_type ctx) in
    (* Tests of the sub-patterns that can fail, [extract] giving the value each
       one is matched against. *)
    let sub_tests pats extract =
      List.mapi (fun i p -> i, p) pats
      |> List.filter (fun (_, p) -> not (irrefutable p))
      |> List.map (fun (i, p) b -> pattern_test st env b p (extract b i))
    in
    match pat.pat_desc with
    | Tpat_any | Tpat_var _ -> None
    | Tpat_alias { pattern; _ } -> pattern_test st env block pattern value
    | Tpat_constant const ->
      Some (constant_test st loc block ~error_loc value const)
    | Tpat_tuple pats ->
      conj st loc block
        (sub_tests (List.map snd pats) (fun b i ->
             field_value st loc b (as_value b) i))
    | Tpat_construct (_, cd, pats, _) ->
      let head b =
        constructor_test st loc b env ~ocaml_env:pat.pat_env ~error_loc value cd
      in
      conj st loc block
        (head
        :: sub_tests pats (fun b i ->
            constructor_argument st loc b cd (as_value b) i))
    | Tpat_variant (label, arg, _) -> (
      let hash = Btype.hash_variant label in
      match arg with
      | None -> Some (int_equal st loc block value hash)
      | Some arg ->
        conj st loc block
          ([ (fun b ->
               Some
                 (create_not builder loc b
                    (create_is_int builder loc b (as_value b))));
             (fun b ->
               Some
                 (int_equal st loc b (field_value st loc b (as_value b) 0) hash))
           ]
          @ sub_tests [arg] (fun b _ -> field_value st loc b (as_value b) 1)))
    | Tpat_record (fields, _) ->
      let labels = Array.of_list (List.map (fun (_, lbl, _) -> lbl) fields) in
      conj st loc block
        (sub_tests
           (List.map (fun (_, _, p) -> p) fields)
           (fun b i ->
             record_field_get st loc b ~error_loc value labels.(i)
               (ocaml_value_type ctx)))
    | Tpat_array (_, _, pats) ->
      let kind = array_element_kind pat.pat_env pat.pat_type in
      let length_test b =
        Some
          (int_equal st loc b
             (array_length st loc b kind value)
             (List.length pats))
      in
      conj st loc block
        (length_test
        :: sub_tests pats (fun b i ->
            array_get st loc b ~safe:false kind value
              (create_int builder loc b i)
              (ocaml_value_type ctx)))
    | Tpat_or (p1, p2, _) -> (
      match pattern_test st env block p1 value with
      | None -> None
      | Some cond ->
        Some
          (create_if builder loc block ~cond ~result_type:(ocaml_bool_type ctx)
             ~then_:(fun b -> create_bool builder loc b true)
             ~else_:(fun b ->
               match pattern_test st env b p2 value with
               | Some c -> c
               | None -> create_bool builder loc b true)))
    | Tpat_lazy pat ->
      pattern_test st env block pat
        (lazy_force st block ~loc ~error_loc value
           (map_type st pat.pat_env pat.pat_type))
    | _ -> unsupported ~loc:error_loc "unsupported pattern"

(* Extends [env] with the variables bound by [pat], assuming that [value]
   matches it. *)
let rec bind_pattern st env block (pat : Typedtree.pattern) value : env =
  if Typedtree.pat_bound_idents pat = []
  then env
  else bind_pattern_vars st env block pat value

and bind_pattern_vars st env block (pat : Typedtree.pattern) value =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let loc = file_line_col_loc builder pat.pat_loc.loc_start in
  let error_loc = pat.pat_loc in
  let as_value () =
    create_coerce builder loc block value (ocaml_value_type ctx)
  in
  let bind_var id =
    Ident.Map.add id
      (Local
         (create_coerce builder loc block value
            (map_type st pat.pat_env pat.pat_type)))
      env
  in
  let bind_all env pats extract =
    List.mapi (fun i p -> i, p) pats
    |> List.filter (fun (_, p) -> Typedtree.pat_bound_idents p <> [])
    |> List.fold_left
         (fun env (i, p) -> bind_pattern_vars st env block p (extract i))
         env
  in
  match pat.pat_desc with
  | Tpat_var { id; _ } -> bind_var id
  | Tpat_alias { pattern; id; _ } ->
    bind_pattern st (bind_var id) block pattern value
  | Tpat_tuple pats ->
    bind_all env (List.map snd pats) (field_value st loc block (as_value ()))
  | Tpat_construct (_, cd, pats, _) ->
    bind_all env pats (constructor_argument st loc block cd (as_value ()))
  | Tpat_variant (_, Some arg, _) ->
    bind_all env [arg] (fun _ -> field_value st loc block (as_value ()) 1)
  | Tpat_record (fields, _) ->
    let labels = Array.of_list (List.map (fun (_, lbl, _) -> lbl) fields) in
    bind_all env
      (List.map (fun (_, _, p) -> p) fields)
      (fun i ->
        record_field_get st loc block ~error_loc value labels.(i)
          (ocaml_value_type ctx))
  | Tpat_array (_, _, pats) ->
    let kind = array_element_kind pat.pat_env pat.pat_type in
    bind_all env pats (fun i ->
        array_get st loc block ~safe:false kind value
          (create_int builder loc block i)
          (ocaml_value_type ctx))
  | Tpat_or (p1, p2, _) -> (
    match pattern_test st env block p1 value with
    | None -> bind_pattern st env block p1 value
    | Some cond ->
      let bound_value p id b =
        match Ident.Map.find id (bind_pattern st Ident.Map.empty b p value) with
        | Local v -> v
        | _ -> unsupported ~loc:error_loc "unsupported or-pattern"
      in
      List.fold_left
        (fun env (id, _, ty, _, _) ->
          let result_type = map_type st pat.pat_env ty in
          Ident.Map.add id
            (Local
               (create_if builder loc block ~cond ~result_type
                  ~then_:(bound_value p1 id) ~else_:(bound_value p2 id)))
            env)
        env
        (Typedtree.pat_bound_idents_full p1))
  | Tpat_lazy pat ->
    bind_pattern_vars st env block pat
      (lazy_force st block ~loc ~error_loc value
         (map_type st pat.pat_env pat.pat_type))
  | _ -> unsupported ~loc:error_loc "unsupported pattern"

(* Fails with Match_failure unless [value] matches [pat]. *)
let check_match st env block (pat : Typedtree.pattern) value =
  match pattern_test st env block pat value with
  | None -> ()
  | Some cond ->
    let builder = st.builder in
    let loc = file_line_col_loc builder pat.pat_loc.loc_start in
    ignore
      (create_if builder loc block ~cond
         ~result_type:(ocaml_unit_type (OpBuilder.get_context builder))
         ~then_:(fun b -> create_unit builder loc b)
         ~else_:(fun b -> raise_match_failure st b ~loc:pat.pat_loc)
        : Value.t)

let bind_checked st env block pat value =
  check_match st env block pat value;
  bind_pattern st env block pat value

(* Expressions *)

(* Primitives on boxed integers, implemented by the runtime functions that
   bytecode uses. *)
let boxed_integer_primitive name =
  let ops =
    [ "add";
      "sub";
      "mul";
      "div";
      "mod";
      "and";
      "or";
      "xor";
      "neg";
      "of_int";
      "to_int";
      "of_int32";
      "to_int32";
      "of_nativeint";
      "to_nativeint";
      "of_float";
      "to_float";
      "bswap" ]
  in
  let shifts =
    ["lsl", "shift_left"; "lsr", "shift_right_unsigned"; "asr", "shift_right"]
  in
  List.find_map
    (fun kind ->
      let prefix = "%" ^ kind ^ "_" in
      if String.starts_with ~prefix name
      then
        let op =
          String.sub name (String.length prefix)
            (String.length name - String.length prefix)
        in
        let op = Option.value ~default:op (List.assoc_opt op shifts) in
        if List.mem op ops || List.exists (fun (_, s) -> s = op) shifts
        then Some (Printf.sprintf "caml_%s_%s" kind op)
        else None
      else None)
    ["int32"; "int64"; "nativeint"]

let simple_runtime_primitives =
  [ "%string_safe_get", "caml_string_get";
    "%bytes_safe_get", "caml_bytes_get";
    "%bytes_safe_set", "caml_bytes_set";
    "%obj_dup", "caml_obj_dup";
    "%atomic_load", "caml_atomic_load";
    "%atomic_set", "caml_atomic_set";
    "%atomic_exchange", "caml_atomic_exchange";
    "%atomic_cas", "caml_atomic_cas";
    "%atomic_compare_exchange", "caml_atomic_compare_exchange";
    "%atomic_fetch_add", "caml_atomic_fetch_add";
    "%atomic_add", "caml_atomic_add";
    "%atomic_sub", "caml_atomic_sub";
    "%atomic_land", "caml_atomic_land";
    "%atomic_lor", "caml_atomic_lor";
    "%atomic_lxor", "caml_atomic_lxor";
    "%atomic_load_field", "caml_atomic_load_field";
    "%atomic_set_field", "caml_atomic_set_field";
    "%atomic_exchange_field", "caml_atomic_exchange_field";
    "%atomic_cas_field", "caml_atomic_cas_field";
    "%atomic_compare_exchange_field", "caml_atomic_compare_exchange_field";
    "%atomic_fetch_add_field", "caml_atomic_fetch_add_field";
    "%atomic_add_field", "caml_atomic_add_field";
    "%atomic_sub_field", "caml_atomic_sub_field";
    "%atomic_land_field", "caml_atomic_land_field";
    "%atomic_lor_field", "caml_atomic_lor_field";
    "%atomic_lxor_field", "caml_atomic_lxor_field";
    "%dls_get", "caml_domain_dls_get";
    "%tls_get", "caml_domain_tls_get" ]

(* Bigarray accesses, through the runtime functions native code calls when the
   kind or layout of the bigarray is not known statically. *)
let bigarray_access_primitives =
  List.concat_map
    (fun float32 ->
      List.concat_map
        (fun unsafe ->
          List.concat_map
            (fun dims ->
              let access prim runtime =
                ( Printf.sprintf "%%caml_ba_%s%s%s_%d" float32 unsafe prim dims,
                  Printf.sprintf "caml_ba_%s%s_%d" float32 runtime dims )
              in
              [access "ref" "get"; access "set" "set"])
            [1; 2; 3])
        [""; "unsafe_"])
    [""; "float32_"]

(* Accesses to several bytes of bigstrings, bytes and strings, which native code
   inlines, through the runtime functions checking their bounds. *)
let multibyte_access_primitives =
  List.concat_map
    (fun (container, runtime) ->
      List.concat_map
        (fun access ->
          let runtime =
            if
              String.equal container "string"
              && String.starts_with ~prefix:"set" access
            then "bytes"
            else runtime
          in
          List.map
            (fun unsafe ->
              ( Printf.sprintf "%%caml_%s_%s%s" container access unsafe,
                Printf.sprintf "caml_%s_%s" runtime access ))
            [""; "u"])
        [ "geti8";
          "get16";
          "geti16";
          "get32";
          "getf32";
          "get64";
          "set8";
          "set16";
          "set32";
          "setf32";
          "set64" ])
    ["bigstring", "ba_uint8"; "bytes", "bytes"; "string", "string"]

(* Compile-time constants of [Pctconst]. *)
let constant_primitives =
  [ "%word_size", 64;
    "%int_size", 63;
    "%max_wosize", (1 lsl 54) - 1;
    "%big_endian", 0;
    "%ostype_unix", Bool.to_int (String.equal Sys.os_type "Unix");
    "%ostype_win32", Bool.to_int (String.equal Sys.os_type "Win32");
    "%ostype_cygwin", Bool.to_int (String.equal Sys.os_type "Cygwin");
    "%backend_type", 0;
    "%arch_amd64", Bool.to_int (String.equal Config.architecture "amd64");
    "%arch_arm64", Bool.to_int (String.equal Config.architecture "arm64");
    "%runtime5", Bool.to_int Config.runtime5 ]

let is_value_repr = function
  | _, Primitive.Same_as_ocaml_repr sort ->
    Jkind_types.Sort.Const.equal sort Jkind_types.Sort.Const.scannable
  | _ -> false

let comparisons =
  [ "%equal", (Ocaml_ops.Cmp_pred.Eq, "caml_equal");
    "%notequal", (Ocaml_ops.Cmp_pred.Ne, "caml_notequal");
    "%lessthan", (Ocaml_ops.Cmp_pred.Lt, "caml_lessthan");
    "%lessequal", (Ocaml_ops.Cmp_pred.Le, "caml_lessequal");
    "%greaterthan", (Ocaml_ops.Cmp_pred.Gt, "caml_greaterthan");
    "%greaterequal", (Ocaml_ops.Cmp_pred.Ge, "caml_greaterequal") ]

let int_binops =
  Ocaml_ops.Bin_op_kind.
    [ "%addint", Add;
      "%subint", Sub;
      "%mulint", Mul;
      "%divint", Div;
      "%modint", Mod;
      "%andint", Land;
      "%orint", Lor;
      "%xorint", Lxor;
      "%lslint", Lsl;
      "%lsrint", Lsr;
      "%asrint", Asr ]

let float_binops =
  Ocaml_ops.Bin_op_kind.
    ["%addfloat", Add; "%subfloat", Sub; "%mulfloat", Mul; "%divfloat", Div]

let primitive_alias (binding : Typedtree.value_binding) =
  match binding.vb_pat.pat_desc, binding.vb_expr.exp_desc with
  | Tpat_var { id; _ }, Texp_ident { desc = { val_kind = Val_prim prim; _ }; _ }
    when prim.Primitive.prim_arity > 0 ->
    Some (id, prim, binding.vb_expr)
  | _ -> None

let rec is_trivial (expr : Typedtree.expression) =
  match expr.exp_desc with
  | Texp_constant _ | Texp_ident _ -> true
  | Texp_construct (_, _, args, _) -> List.for_all is_trivial args
  | _ -> false

(* Native code evaluates the operands of primitives and constructors from right
   to left; the order only shows when two of them have effects. *)
let evaluate_right_to_left ~trivial compile items =
  match List.filter (fun item -> not (trivial item)) items with
  | [] | [_] -> List.map compile items
  | _ -> List.rev_map compile (List.rev items)

let compile_right_to_left compile exprs =
  evaluate_right_to_left ~trivial:is_trivial compile exprs

type tmc_calls =
  { has_calls : bool;
    explicit : bool
  }

(* Native code evaluates last the argument of a constructor that holds a call in
   tail position to a function marked [@tail_mod_cons] (see [Tmc]). Those
   arguments, for the constructors in tail position of such functions. *)
let tmc_arguments (structure : Typedtree.structure) =
  let functions = ref [] in
  let super = Tast_iterator.default_iterator in
  let value_binding self (vb : Typedtree.value_binding) =
    (match vb.vb_pat.pat_desc, vb.vb_expr.exp_desc with
    | Tpat_var { id; _ }, Texp_function { params; body; _ }
      when Builtin_attributes.select_attributes
             ["tail_mod_cons", Return]
             (vb.vb_attributes @ vb.vb_expr.exp_attributes)
           <> [] ->
      let arity =
        match body with
        | Tfunction_body _ -> List.length params
        | Tfunction_cases _ -> List.length params + 1
      in
      functions := (id, (arity, body)) :: !functions
    | _ -> ());
    super.value_binding self vb
  in
  let iterator = { super with value_binding } in
  iterator.structure iterator structure;
  let arguments = ref [] in
  let none = { has_calls = false; explicit = false } in
  let join c1 c2 =
    { has_calls = c1.has_calls || c2.has_calls;
      explicit = c1.explicit || c2.explicit
    }
  in
  let rec search (expr : Typedtree.expression) =
    match expr.exp_desc with
    | Texp_apply
        ({ exp_desc = Texp_ident { path = Pident id; _ }; _ }, args, _, _, _)
      -> (
      let exact_application arity =
        List.compare_length_with args arity = 0
        && List.for_all
             (function
               | _, Typedtree.Arg _ -> true | _, Typedtree.Omitted _ -> false)
             args
      in
      match
        ( List.find_opt (fun (id', _) -> Ident.same id id') !functions,
          Translattribute.get_tailcall_attribute expr )
      with
      | Some (_, (arity, _)), Default_tailcall when exact_application arity ->
        { has_calls = true; explicit = false }
      | Some (_, (arity, _)), Tailcall_expectation true
        when exact_application arity ->
        { has_calls = true; explicit = true }
      | _ -> none)
    | Texp_let (_, _, body)
    | Texp_letmodule (_, _, _, _, body)
    | Texp_letexception (_, body)
    | Texp_open (_, body)
    | Texp_exclave body
    | Texp_sequence (_, _, body) ->
      search body
    | Texp_ifthenelse (_, then_expr, else_expr) ->
      join (search then_expr) (Option.fold ~none ~some:search else_expr)
    | Texp_match (_, _, cases, _) ->
      search_all (List.map (fun (case : _ Typedtree.case) -> case.c_rhs) cases)
    | Texp_try (_, cases) ->
      search_all (List.map (fun (case : _ Typedtree.case) -> case.c_rhs) cases)
    | Texp_construct (_, _, args, _) -> search_block args
    | Texp_tuple (fields, _) -> search_block (List.map snd fields)
    | _ -> none
  and search_all exprs =
    List.fold_left (fun acc expr -> join acc (search expr)) none exprs
  and search_block args =
    let calls = List.map (fun arg -> arg, search arg) args in
    let candidates = List.filter (fun (_, c) -> c.has_calls) calls in
    (match candidates, List.filter (fun (_, c) -> c.explicit) candidates with
    | [(arg, _)], _ | _, [(arg, _)] -> arguments := arg :: !arguments
    | _ -> ());
    List.fold_left (fun acc (_, c) -> join acc c) none calls
  in
  List.iter
    (fun (_, (_, (body : Typedtree.function_body))) ->
      ignore
        (match body with
         | Tfunction_body expr -> search expr
         | Tfunction_cases { fc_cases; _ } ->
           search_all
             (List.map (fun (case : _ Typedtree.case) -> case.c_rhs) fc_cases)
          : tmc_calls))
    !functions;
  !arguments

(* Evaluates the arguments of a constructor in native order. *)
let compile_constructor_arguments st compile args =
  match List.find_opt (fun arg -> List.memq arg st.tmc_arguments) args with
  | None -> compile_right_to_left compile args
  | Some tmc_arg ->
    let others =
      evaluate_right_to_left ~trivial:is_trivial
        (fun arg -> if arg == tmc_arg then None else Some (compile arg))
        args
    in
    let tmc_value = compile tmc_arg in
    List.map (Option.value ~default:tmc_value) others

(* The identifiers that the code visited by [visit] uses, in order of first use,
   and those it binds. *)
let used_idents visit =
  let used = ref [] in
  let bound = ref Ident.Set.empty in
  let bind id = bound := Ident.Set.add id !bound in
  let use id =
    if not (List.exists (Ident.same id) !used) then used := id :: !used
  in
  let use_path path = List.iter use (Path.heads path) in
  let super = Tast_iterator.default_iterator in
  let expr self (e : Typedtree.expression) =
    (match e.exp_desc with
    | Texp_ident { path; _ }
    | Texp_extension_constructor (_, path)
    | Texp_construct (_, { cstr_tag = Extension path; _ }, _, _)
    | Texp_record { representation = Record_inlined (Extension path, _, _); _ }
      ->
      use_path path
    | Texp_function { params; body; _ } -> (
      List.iter (fun (p : Typedtree.function_param) -> bind p.fp_param) params;
      match body with
      | Tfunction_cases { fc_param; _ } -> bind fc_param
      | Tfunction_body _ -> ())
    | Texp_for { for_id; _ } -> bind for_id
    | Texp_letexception (ext, _) -> bind ext.ext_id
    | Texp_letmodule (id, _, _, _, _) -> Option.iter bind id
    | _ -> ());
    super.expr self e
  in
  let pat : type k. _ -> k Typedtree.general_pattern -> unit =
   fun self p ->
    List.iter bind (Typedtree.pat_bound_idents p);
    (match Typedtree.classify_pattern p, p.pat_desc with
    | Value, Tpat_construct (_, { cstr_tag = Extension path; _ }, _, _) ->
      use_path path
    | (Value | Computation), _ -> ());
    super.pat self p
  in
  let module_expr self (m : Typedtree.module_expr) =
    (match m.mod_desc with
    | Tmod_ident (path, _) -> use_path path
    | Tmod_functor (Named (Some id, _, _, _), _) -> bind id
    | _ -> ());
    super.module_expr self m
  in
  let structure_item self (item : Typedtree.structure_item) =
    (match item.str_desc with
    | Tstr_module { mb_id = Some id; _ } -> bind id
    | Tstr_exception { tyexn_constructor = ext; _ } -> bind ext.ext_id
    | Tstr_typext { tyext_constructors; _ } ->
      List.iter
        (fun (ext : Typedtree.extension_constructor) -> bind ext.ext_id)
        tyext_constructors
    | _ -> ());
    super.structure_item self item
  in
  let iterator = { super with expr; pat; module_expr; structure_item } in
  visit iterator;
  List.rev !used, !bound

let function_idents (fn : Typedtree.expression) =
  used_idents (fun iterator -> iterator.expr iterator fn)

(* The local values of [env] that code using and binding [idents] (as computed
   by [used_idents]) captures, in order of first use; [exclude] lists the
   functions being defined. *)
let captured_variables (env : env) ~exclude idents =
  List.fold_left
    (fun captured (used, bound) ->
      List.fold_left
        (fun captured id ->
          let seen =
            Ident.Set.mem id bound
            || List.exists (Ident.same id) exclude
            || List.exists (fun (id', _) -> Ident.same id id') captured
          in
          match seen, Ident.Map.find_opt id env with
          | false, Some (Local value | Structure { value = Local value; _ }) ->
            captured @ [id, value]
          | true, _
          | ( false,
              ( Some
                  ( Global _ | Function _ | Primitive _
                  | Structure
                      { value =
                          Global _ | Function _ | Primitive _ | Structure _;
                        _
                      } )
              | None ) ) ->
            captured)
        captured used)
    [] idents

(* What a function body sees of the enclosing environment: local values belong
   to another function and come through the closure instead. *)
let global_env (env : env) =
  Ident.Map.filter
    (fun _ binding ->
      match binding with
      | Local _ | Structure { value = Local _; _ } -> false
      | Global _ | Function _ | Primitive _
      | Structure
          { value = Global _ | Function _ | Primitive _ | Structure _; _ } ->
        true)
    env

(* A function of a set of closures. [def_body] builds the body in the given
   block, from the parameters, the closures of the set (by index) and the
   captured values. *)
type closure_def =
  { def_name : string;
    def_mangled_name : string;
    def_loc : Ocaml_location.t;
    def_param_types : Type.t list;
    def_result_type : Type.t;
    def_body :
      Operation.Block.t ->
      params:Value.t list ->
      sibling:(int -> Value.t) ->
      captured:Value.t list ->
      Value.t
  }

let known_functions defs ~takes_env =
  List.map
    (fun def ->
      { name = def.def_name;
        mangled_name = def.def_mangled_name;
        param_types = def.def_param_types;
        result_type = def.def_result_type;
        takes_env
      })
    defs

let memoize f =
  let tbl = Hashtbl.create 4 in
  fun i ->
    match Hashtbl.find_opt tbl i with
    | Some v -> v
    | None ->
      let v = f i in
      Hashtbl.add tbl i v;
      v

(* Emits the functions of a set of closures capturing [captured]. Closed sets
   take no environment and get static closures; the others receive their
   closure, laid out as in [Helpers.closure_layout], as last argument. *)
let define_functions st ~captured defs knowns =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let offsets, env_start = Helpers.closure_layout (List.map arity knowns) in
  List.iteri
    (fun k (def, known) ->
      let loc = file_line_col_loc builder def.def_loc.loc_start in
      let env_type =
        if known.takes_env then [Ocaml_ops.closure_type ctx] else []
      in
      let block =
        create_function builder loc st.module_block def.def_name
          def.def_mangled_name
          (def.def_param_types @ env_type)
          def.def_result_type
      in
      let params, env =
        Helpers.split_at (arity known) (Operation.Block.get_arguments block)
      in
      let offset = List.nth offsets k in
      let sibling =
        memoize (fun j ->
            let sibling_known = List.nth knowns j in
            match env with
            | [] ->
              static_closure builder loc st.module_block block sibling_known
            | closure :: _ ->
              let value =
                if j = k
                then closure
                else
                  with_block builder block (fun () ->
                      Ocaml_ops.Closure_offset_op.create_value builder
                        ~offset:(Int64.of_int (List.nth offsets j - offset))
                        ~closure loc)
              in
              Value_tbl.replace known_closures value sibling_known;
              value)
      in
      let captured =
        match env with
        | [] -> []
        | closure :: _ ->
          List.mapi
            (fun i outer ->
              let value =
                with_block builder block (fun () ->
                    Ocaml_ops.Closure_field_op.create_value builder
                      ~index:(Int64.of_int (env_start - offset + i))
                      ~closure ~result_type:(Value.get_type outer) loc)
              in
              Option.iter
                (Value_tbl.replace known_closures value)
                (Value_tbl.find_opt known_closures outer);
              value)
            captured
      in
      create_return builder loc block
        (create_coerce builder loc block
           (def.def_body block ~params ~sibling ~captured)
           def.def_result_type))
    (List.combine defs knowns)

(* Defines a set of closures and allocates it in [block]. *)
let compile_closures st block ~(loc : Ocaml_location.t) ~captured defs =
  let builder = st.builder in
  let takes_env = match captured with [] -> false | _ :: _ -> true in
  let knowns = known_functions defs ~takes_env in
  List.iter (check_closure_arity ~loc) knowns;
  define_functions st ~captured defs knowns;
  let mlir_loc = file_line_col_loc builder loc.loc_start in
  match captured with
  | [] ->
    List.map (static_closure builder mlir_loc st.module_block block) knowns
  | _ :: _ ->
    let ctx = OpBuilder.get_context builder in
    let functions =
      Attribute.parse ctx
        (Printf.sprintf "[%s]"
           (String.concat ", "
              (List.map (fun k -> Printf.sprintf "%S" k.mangled_name) knowns)))
    in
    let op =
      with_block builder block (fun () ->
          Ocaml_ops.Closures_op.create builder ~functions ~env:captured
            ~result_type:(List.map (fun _ -> Ocaml_ops.closure_type ctx) knowns)
            mlir_loc)
    in
    List.mapi
      (fun k known ->
        let closure = Operation.get_result op k in
        Value_tbl.replace known_closures closure known;
        closure)
      knowns

(* A closure of one parameter whose body [body env block param] is compiled in
   [env] extended with the [captured] values. *)
let closure_of_code st block ~loc ~name ~env ~captured ~param_type ~result_type
    body =
  let mangled_name = mangled_name_of_ident (Ident.create_local name) in
  let def_body fn_block ~params ~sibling:_ ~captured:values =
    let env =
      List.fold_left2
        (fun env (id, _) value -> Ident.Map.add id (Local value) env)
        (global_env env) captured values
    in
    body env fn_block (List.hd params)
  in
  List.hd
    (compile_closures st block ~loc ~captured:(List.map snd captured)
       [ { def_name = mangled_name;
           def_mangled_name = mangled_name;
           def_loc = loc;
           def_param_types = [param_type];
           def_result_type = result_type;
           def_body
         } ])

let module_block st block loc components =
  let builder = st.builder in
  match components with
  | [] -> create_empty_block builder loc block
  | _ :: _ -> create_alloc_block builder loc block 0 components

let module_path_value st env block ~(loc : Ocaml_location.t) ~ocaml_env path =
  let mloc = file_line_col_loc st.builder loc.loc_start in
  let value_type = ocaml_value_type (OpBuilder.get_context st.builder) in
  match resolve_path env Module_component path with
  | Some binding ->
    binding_value st mloc block ~error_loc:loc (Path.name path) binding
      value_type
  | None ->
    compile_address st env mloc block ~error_loc:loc path
      (lookup_address ~error_loc:loc Env.find_module_address path ocaml_env)

(* An occurrence of the variable [id] of type [ty], for code that the compiler
   introduces. *)
let synthetic_ident ~loc ~ocaml_env id ty : Typedtree.expression =
  let desc : Types.value_description =
    { val_type = ty;
      val_kind = Val_reg Jkind.Sort.(of_const Const.scannable);
      val_lpoly = Types.Lpoly.determined [];
      val_attributes = [];
      val_zero_alloc = Zero_alloc.default;
      val_modalities = Mode.Modality.undefined;
      val_loc = loc;
      val_uid = Shape.Uid.internal_not_actually_unique
    }
  in
  { exp_desc =
      Texp_ident
        { path = Pident id;
          lid = Ocaml_location.mknoloc (Longident.Lident (Ident.name id));
          desc;
          kind = Id_value;
          unique_use = Typedtree.aliased_many_use;
          mode = Mode.Value.disallow_right Mode.Value.legacy
        };
    exp_loc = loc;
    exp_extra = [];
    exp_type = ty;
    exp_env = ocaml_env;
    exp_attributes = []
  }

let rec split_at_omitted = function
  | Typedtree.Arg value :: values ->
    let before, after = split_at_omitted values in
    value :: before, after
  | Typedtree.Omitted _ :: after -> [], after
  | [] -> [], []

let strip_apply_layout (expr : Typedtree.expression) =
  match expr.exp_desc with Texp_apply_layout (e, _) -> e | _ -> expr

let is_function (expr : Typedtree.expression) =
  match expr.exp_desc with Texp_function _ -> true | _ -> false

(* Structures *)

(* The module block layout: every structure-level value, module and exception
   gets a field. Those of the unit's signature sit in [caml<Unit>] at the
   positions native code uses; the others in a private block. *)
type layout =
  { unit_block : string;
    private_block : string;
    slots : global Ident.Tbl.t;
    mutable private_fields : int;
    exported_fields : int
  }

let component (item : Types.signature_item) =
  match item with
  | Sig_value (id, _, _) -> Some (Value_component, id)
  | Sig_module (id, _, _, _, _) -> Some (Module_component, id)
  | Sig_typext (id, _, _, _) -> Some (Extension_component, id)
  | _ -> None

let runtime_components (sg : Types.signature) =
  List.filter Includemod.is_runtime_component sg
  |> List.mapi (fun pos item ->
      Option.map (fun (kind, id) -> (kind, Ident.name id), pos) (component item))
  |> List.filter_map Fun.id

(* The components of an included module, with their positions in its block. *)
let included_components (sg : Types.signature) =
  List.filter Includemod.is_runtime_component sg
  |> List.mapi (fun pos item -> Option.map (fun c -> pos, c) (component item))
  |> List.filter_map Fun.id

let rec structure_module_expr (mexpr : Typedtree.module_expr) =
  match mexpr.mod_desc with
  | Tmod_structure str -> Some str
  | Tmod_constraint (mexpr, _, _, _) -> structure_module_expr mexpr
  | _ -> None

let item_bound_idents (item : Typedtree.structure_item) =
  match item.str_desc with
  | Tstr_value (_, bindings) ->
    List.map
      (fun id -> Value_component, id)
      (Typedtree.let_bound_idents bindings)
  | Tstr_primitive { val_id; _ } -> [Value_component, val_id]
  | Tstr_module { mb_id = Some id; _ } -> [Module_component, id]
  | Tstr_include { incl_type; _ } ->
    List.map snd (included_components incl_type)
    @ List.filter_map
        (function
          | Types.Sig_value (id, { Types.val_kind = Val_prim _; _ }, _) ->
            Some (Value_component, id)
          | _ -> None)
        incl_type
  | Tstr_exception { tyexn_constructor = ext; _ } ->
    [Extension_component, ext.ext_id]
  | Tstr_typext { tyext_constructors; _ } ->
    List.map
      (fun (ext : Typedtree.extension_constructor) ->
        Extension_component, ext.ext_id)
      tyext_constructors
  | _ -> []

let compute_layout ~unit_block (impl : Typedtree.implementation) =
  let exported = runtime_components impl.signature in
  let layout =
    { unit_block;
      private_block = unit_block ^ "__mlir_private";
      slots = Ident.Tbl.create 64;
      private_fields = 0;
      exported_fields =
        List.length (List.filter Includemod.is_runtime_component impl.signature)
    }
  in
  let last_definitions = Hashtbl.create 64 in
  List.iter
    (fun item ->
      List.iter
        (fun (kind, id) ->
          Hashtbl.replace last_definitions (kind, Ident.name id) id)
        (item_bound_idents item))
    impl.structure.str_items;
  let private_slot () =
    let index = layout.private_fields in
    layout.private_fields <- index + 1;
    { symbol = layout.private_block; index }
  in
  let rec visit ~top (str : Typedtree.structure) =
    List.iter
      (fun (item : Typedtree.structure_item) ->
        List.iter
          (fun (kind, id) ->
            let key = kind, Ident.name id in
            match List.assoc_opt key exported with
            | Some index
              when top && Ident.same id (Hashtbl.find last_definitions key) ->
              Ident.Tbl.add layout.slots id { symbol = unit_block; index }
            | _ -> (
              match item.str_desc with
              | Tstr_primitive _ -> ()
              | Tstr_include { incl_type; _ }
                when not
                       (List.exists
                          (fun (_, (_, rid)) -> Ident.same id rid)
                          (included_components incl_type)) ->
                ()
              | _ -> Ident.Tbl.add layout.slots id (private_slot ())))
          (item_bound_idents item);
        match item.str_desc with
        | Tstr_module { mb_expr = mexpr; _ }
        | Tstr_include { incl_mod = mexpr; _ } ->
          Option.iter (visit ~top:false) (structure_module_expr mexpr)
        | _ -> ())
      str.str_items
  in
  visit ~top:true impl.structure;
  layout

let check_exported_components layout (impl : Typedtree.implementation) =
  List.iter
    (fun ((_, name), index) ->
      let defined =
        Ident.Tbl.fold
          (fun _ slot defined ->
            defined || (slot.symbol = layout.unit_block && slot.index = index))
          layout.slots false
      in
      if not defined
      then
        unsupported
          ~loc:(Ocaml_location.in_file !Ocaml_location.input_name)
          "no definition can be placed in the module block for %s" name)
    (runtime_components impl.signature)

(* Structures listed by [compute_layout] keep their values in module blocks;
   those of functor bodies, functor arguments and [let module] are computed. *)
type placement =
  | Static of layout
  | Dynamic

let module_signature (mexpr : Typedtree.module_expr) =
  match Mtype.scrape mexpr.mod_env mexpr.mod_type with
  | Mty_signature sg -> sg
  | _ -> unsupported ~loc:mexpr.mod_loc "unsupported module type"

let rec compile_expr st env block (expr : Typedtree.expression) =
  try compile_expr_desc st env block expr
  with Unsupported_type ty ->
    unsupported ~loc:expr.exp_loc "unsupported type %a" Printtyp.type_expr ty

and compile_expr_desc st (env : env) block (expr : Typedtree.expression) =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let loc = file_line_col_loc builder expr.exp_loc.loc_start in
  let error_loc = expr.exp_loc in
  let compile = compile_expr st env block in
  let result_type () = map_type st expr.exp_env expr.exp_type in
  match expr.exp_desc with
  | Texp_ident { desc = { val_kind = Val_prim prim; _ }; _ }
    when prim.Primitive.prim_arity = 0 ->
    compile_primitive st env block expr prim []
  | Texp_ident { desc = { val_kind = Val_prim prim; _ }; _ } ->
    primitive_closure st block expr prim
  | Texp_ident { path; _ } -> (
    match resolve_path env Value_component path with
    | Some (Primitive (prim, alias)) ->
      create_coerce builder loc block
        (primitive_closure st block alias prim)
        (result_type ())
    | Some binding ->
      binding_value st loc block ~error_loc (Path.name path) binding
        (result_type ())
    | None ->
      create_coerce builder loc block
        (compile_address st env loc block ~error_loc path
           (lookup_address ~error_loc Env.find_value_address path expr.exp_env))
        (result_type ()))
  | Texp_constant const -> compile_constant st loc block ~error_loc const
  | Texp_let (Nonrecursive, bindings, body) ->
    let body_env =
      List.fold_left
        (fun body_env (binding : Typedtree.value_binding) ->
          match primitive_alias binding, binding.vb_pat.pat_desc with
          | Some (id, prim, alias), _ ->
            Ident.Map.add id (Primitive (prim, alias)) body_env
          | None, Tpat_var { id; _ } when is_function binding.vb_expr ->
            let closures =
              compile_function_closures st env block ~loc:binding.vb_loc
                [id, binding.vb_expr]
            in
            Ident.Map.add id (Local (List.hd closures)) body_env
          | None, _ ->
            bind_checked st body_env block binding.vb_pat
              (compile binding.vb_expr))
        env bindings
    in
    compile_expr st body_env block body
  | Texp_sequence (first, _, second) ->
    ignore (compile first : Value.t);
    compile second
  | Texp_apply (func, args, _, _, _) ->
    compile_apply st env block expr (strip_apply_layout func) args
  | Texp_match (scrutinee, _, cases, partial) -> (
    let value_cases, exn_cases =
      List.partition_map
        (fun (case : Typedtree.computation Typedtree.case) ->
          match Typedtree.split_pattern case.c_lhs with
          | Some pat, None -> Left (pat, case.c_guard, case.c_rhs)
          | None, Some pat -> Right (pat, case.c_guard, case.c_rhs)
          | Some _, Some _ | None, None ->
            unsupported ~loc:case.c_lhs.pat_loc
              "or-patterns mixing values and exceptions are not supported")
        cases
    in
    let result_type = result_type () in
    match exn_cases with
    | [] ->
      compile_cases st env block ~loc:error_loc (compile scrutinee) ~partial
        ~result_type value_cases
    | _ :: _ ->
      (* Only the scrutinee runs under the handler: the outcome is tagged 0 for
         a value and 1 for an exception, then dispatched. *)
      let value_ty = ocaml_value_type ctx in
      let outcome =
        compile_try st env block ~loc:error_loc ~result_type:value_ty
          ~body:(fun b ->
            create_alloc_block builder loc b 0 [compile_expr st env b scrutinee])
          ~wrap_exn:(fun b exn -> create_alloc_block builder loc b 1 [exn])
          exn_cases
      in
      create_if builder loc block
        ~cond:
          (create_cmp builder loc block Ocaml_ops.Cmp_pred.Eq
             (create_get_tag builder loc block outcome)
             (create_int builder loc block 0))
        ~result_type
        ~then_:(fun b ->
          compile_cases st env b ~loc:error_loc
            (create_block_get builder loc b outcome 0 value_ty)
            ~partial ~result_type value_cases)
        ~else_:(fun b ->
          compile_exn_handler st env b ~loc:error_loc ~result_type
            (create_block_get builder loc b outcome 0 value_ty)
            exn_cases))
  | Texp_ifthenelse (cond, then_expr, else_expr) ->
    create_if builder loc block ~cond:(compile cond)
      ~result_type:(result_type ())
      ~then_:(fun b -> compile_expr st env b then_expr)
      ~else_:(fun b ->
        match else_expr with
        | Some else_expr -> compile_expr st env b else_expr
        | None -> create_unit builder loc b)
  | Texp_tuple (fields, _) ->
    create_alloc_block builder loc block 0
      (compile_constructor_arguments st compile (List.map snd fields))
  | Texp_construct (_, cd, args, _) ->
    compile_construct st env block expr cd args
  | Texp_variant (label, arg) -> (
    let hash = create_int builder loc block (Btype.hash_variant label) in
    match arg with
    | None -> create_coerce builder loc block hash (result_type ())
    | Some (arg, _) ->
      let arg = compile arg in
      create_alloc_block builder loc block 0 [hash; arg])
  | Texp_record { fields; representation; extended_expression; _ } ->
    compile_record st env block expr fields representation extended_expression
  | Texp_field (record, _, _, lbl, _, _) ->
    record_field_get st loc block ~error_loc (compile record) lbl
      (result_type ())
  | Texp_setfield (record, _, _, lbl, value) -> (
    let value = compile value in
    let record = compile record in
    match lbl.lbl_repres with
    | Record_boxed _ ->
      create_record_set builder loc block
        (create_coerce builder loc block record (ocaml_record_type ctx))
        lbl.lbl_pos value
    | Record_float ->
      create_float_array_set builder loc block
        (create_coerce builder loc block record (ocaml_float_array_type ctx))
        (create_int builder loc block lbl.lbl_pos)
        (create_coerce builder loc block value (ocaml_float_type ctx))
    | Record_inlined (_, Constructor_uniform_value, _) ->
      create_block_set builder loc block record (field_offset lbl) value
    | _ -> unsupported ~loc:error_loc "unsupported record representation")
  | Texp_array (_, _, elements, _) -> (
    let kind = array_element_kind expr.exp_env expr.exp_type in
    let length = List.length elements in
    match constant_array_literal ctx kind elements, kind with
    | Some value, _ ->
      let value_type = ocaml_value_type ctx in
      let template =
        with_block builder block (fun () ->
            Ocaml_ops.Constant_op.create_value builder ~value
              ~result_type:value_type loc)
      in
      create_coerce builder loc block
        (create_runtime_call st loc block "caml_obj_dup" [template] value_type)
        (result_type ())
    | None, _ when length = 0 ->
      create_coerce builder loc block
        (create_empty_block builder loc block)
        (result_type ())
    | None, Value_array when length > Helpers.max_young_wosize ->
      (* Filling the array as its elements are computed keeps one value live
         across their allocations rather than all those already computed. *)
      let array =
        create_runtime_call st loc block "caml_make_vect"
          [create_int builder loc block length; create_int builder loc block 0]
          (result_type ())
      in
      List.iteri
        (fun i element ->
          let index = create_int builder loc block (length - 1 - i) in
          ignore
            (create_array_set builder loc block array index (compile element)
              : Value.t))
        (List.rev elements);
      array
    | None, _ -> (
      let values = compile_right_to_left compile elements in
      match kind with
      | Float_array ->
        create_alloc_float_array builder loc block
          (List.map
             (fun v -> create_coerce builder loc block v (ocaml_float_type ctx))
             values)
      | Value_array -> create_alloc_array builder loc block values
      | Generic_array ->
        create_runtime_call st loc block "caml_make_array"
          [create_alloc_array builder loc block values]
          (result_type ())))
  | Texp_while { wh_cond; wh_body; _ } ->
    let cond_region, cond_block = single_block_region loc in
    create_yield builder loc cond_block (compile_expr st env cond_block wh_cond);
    let body_region, body_block = single_block_region loc in
    ignore (compile_expr st env body_block wh_body : Value.t);
    with_block builder block (fun () ->
        Ocaml_ops.While_op.create_value builder ~cond_region ~body_region loc)
  | Texp_for { for_id; for_from; for_to; for_dir; for_body; _ } ->
    let lower = compile for_from in
    let upper = compile for_to in
    let direction = match for_dir with Upto -> "upto" | Downto -> "downto" in
    let body_region, body_block =
      single_block_region ~arg_types:[ocaml_int_type ctx] loc
    in
    let loop_env =
      Ident.Map.add for_id
        (Local (Operation.Block.get_argument body_block 0))
        env
    in
    ignore (compile_expr st loop_env body_block for_body : Value.t);
    with_block builder block (fun () ->
        Ocaml_ops.For_op.create_value builder ~direction ~lower ~upper
          ~body_region loc)
  | Texp_letexception (ext, body) ->
    let ctor =
      create_exception_constructor st loc block (Ident.name ext.ext_id)
    in
    compile_expr st (Ident.Map.add ext.ext_id (Local ctor) env) block body
  | Texp_extension_constructor (_, path) ->
    create_coerce builder loc block
      (extension_constructor_value st loc block env ~ocaml_env:expr.exp_env
         ~error_loc path)
      (result_type ())
  | Texp_open ({ open_expr = { mod_desc = Tmod_ident _; _ }; _ }, body)
  | Texp_exclave body ->
    compile body
  | Texp_assert (cond, _) -> (
    match cond.exp_desc with
    | Texp_construct (_, { cstr_name = "false"; _ }, [], _) ->
      raise_assert_failure st block ~loc:error_loc
    | _ ->
      create_if builder loc block ~cond:(compile cond)
        ~result_type:(ocaml_unit_type ctx)
        ~then_:(fun b -> create_unit builder loc b)
        ~else_:(fun b -> raise_assert_failure st b ~loc:error_loc))
  | Texp_let (Recursive, bindings, body) ->
    let env =
      List.fold_left
        (fun env (id, value) -> Ident.Map.add id (Local value) env)
        env
        (compile_recursive_bindings st env block ~loc:error_loc bindings)
    in
    compile_expr st env block body
  | Texp_letmodule (_, _, Mp_absent, _, body) -> compile body
  | Texp_letmodule (id, _, Mp_present, mexpr, body) ->
    let value, fields =
      compile_module st Dynamic ~prefix:None env block mexpr
    in
    let env =
      match id with
      | Some id ->
        Ident.Map.add id (Structure { value = Local value; fields }) env
      | None -> env
    in
    compile_expr st env block body
  | Texp_function _ ->
    List.hd
      (compile_function_closures st env block ~loc:error_loc
         [Ident.create_local "fun", expr])
  | Texp_try (body, cases) ->
    compile_try st env block ~loc:error_loc ~result_type:(result_type ())
      ~body:(fun b -> compile_expr st env b body)
      (List.map
         (fun (case : Typedtree.value Typedtree.case) ->
           case.c_lhs, case.c_guard, case.c_rhs)
         cases)
  | Texp_lazy body -> compile_lazy st env block expr body
  | Texp_send _ | Texp_new _ | Texp_instvar _ | Texp_setinstvar _
  | Texp_override _ | Texp_object _ ->
    unsupported ~loc:error_loc "objects are not supported"
  | _ -> unsupported ~loc:error_loc "unsupported expression"

and compile_constant st loc block ~error_loc (const : Typedtree.constant) =
  let builder = st.builder in
  match const with
  | Const_int n -> create_int builder loc block n
  | Const_char c -> create_int builder loc block (Char.code c)
  | Const_string (s, _, _) -> create_string builder loc block s
  | Const_float f -> create_float builder loc block (float_of_string f)
  | Const_int32 n ->
    boxed_integer_constant st loc block "caml_int32_of_string"
      (Int32.to_string n)
  | Const_int64 n ->
    boxed_integer_constant st loc block "caml_int64_of_string"
      (Int64.to_string n)
  | Const_nativeint n ->
    boxed_integer_constant st loc block "caml_nativeint_of_string"
      (Nativeint.to_string n)
  | _ -> unsupported ~loc:error_loc "unsupported constant"

and compile_construct st env block (expr : Typedtree.expression)
    (cd : Types.constructor_description) args =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let loc = file_line_col_loc builder expr.exp_loc.loc_start in
  let error_loc = expr.exp_loc in
  let result_type = map_type st expr.exp_env expr.exp_type in
  let compile_args () =
    compile_constructor_arguments st (compile_expr st env block) args
  in
  match cd.cstr_tag, cd.cstr_repr, cd.cstr_inlined, args with
  | _, Variant_unboxed, _, [arg] | _, _, Some _, [arg] ->
    create_coerce builder loc block (compile_expr st env block arg) result_type
  | Ordinary { runtime_tag; _ }, _, _, [] when cd.cstr_constant ->
    if Type.equal result_type (ocaml_bool_type ctx)
    then create_bool builder loc block (runtime_tag <> 0)
    else if Type.equal result_type (ocaml_unit_type ctx)
    then create_unit builder loc block
    else
      create_coerce builder loc block
        (create_int builder loc block runtime_tag)
        result_type
  | Ordinary { runtime_tag; _ }, _, _, _ ->
    create_alloc_block builder loc block runtime_tag (compile_args ())
  | Extension path, _, _, [] ->
    create_coerce builder loc block
      (extension_constructor_value st loc block env ~ocaml_env:expr.exp_env
         ~error_loc path)
      result_type
  | Extension path, _, _, _ ->
    let args = compile_args () in
    let ctor =
      extension_constructor_value st loc block env ~ocaml_env:expr.exp_env
        ~error_loc path
    in
    create_alloc_block builder loc block 0 (ctor :: args)
  | Null, _, _, _ -> unsupported ~loc:error_loc "unsupported constructor"

and compile_record st env block (expr : Typedtree.expression) fields
    representation extended_expression =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let loc = file_line_col_loc builder expr.exp_loc.loc_start in
  let error_loc = expr.exp_loc in
  let extended =
    Option.map
      (fun (e, _, _) -> compile_expr st env block e)
      extended_expression
  in
  let field_value (lbl, (def : Typedtree.record_label_definition)) =
    match def, extended with
    | Overridden (_, e), _ -> compile_expr st env block e
    | Kept (ty, _, _), Some record ->
      record_field_get st loc block ~error_loc record lbl
        (map_type st expr.exp_env ty)
    | Kept _, None -> unsupported ~loc:error_loc "unsupported record"
  in
  let values =
    Array.to_list fields
    |> List.sort (fun (l1, _) (l2, _) ->
        Int.compare l1.Types.lbl_pos l2.Types.lbl_pos)
    |> evaluate_right_to_left field_value ~trivial:(function
      | _, Typedtree.Overridden (_, e) -> is_trivial e
      | _, Typedtree.Kept _ -> true)
  in
  match (representation : Types.record_representation), values with
  | Record_boxed _, _ ->
    with_block builder block (fun () ->
        Ocaml_ops.Alloc_record_op.create_value builder ~fields:values loc)
  | Record_float, _ ->
    create_alloc_float_array builder loc block
      (List.map
         (fun v -> create_coerce builder loc block v (ocaml_float_type ctx))
         values)
  | ( Record_inlined (Ordinary { runtime_tag; _ }, Constructor_uniform_value, _),
      _ ) ->
    create_alloc_block builder loc block runtime_tag values
  | Record_inlined (Extension path, Constructor_uniform_value, _), _ ->
    let ctor =
      extension_constructor_value st loc block env ~ocaml_env:expr.exp_env
        ~error_loc path
    in
    create_alloc_block builder loc block 0 (ctor :: values)
  | Record_unboxed, [value] ->
    create_coerce builder loc block value
      (map_type st expr.exp_env expr.exp_type)
  | _ -> unsupported ~loc:error_loc "unsupported record representation"

and compile_primitive st env block (expr : Typedtree.expression) prim
    (args : Typedtree.expression list) =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let loc = file_line_col_loc builder expr.exp_loc.loc_start in
  let error_loc = expr.exp_loc in
  let name = prim.Primitive.prim_name in
  let result_type = map_type st expr.exp_env expr.exp_type in
  let compile_in b e = compile_expr st env b e in
  let arg_is pred i =
    let arg = List.nth args i in
    pred arg.Typedtree.exp_env arg.exp_type
  in
  let runtime symbol values =
    create_runtime_call st loc block symbol values result_type
  in
  match name, args with
  | "%lazy_force", [arg] ->
    lazy_force st block ~loc ~error_loc (compile_in block arg) result_type
  | "%sequand", [lhs; rhs] ->
    create_if builder loc block ~cond:(compile_in block lhs) ~result_type
      ~then_:(fun b -> compile_in b rhs)
      ~else_:(fun b -> create_bool builder loc b false)
  | "%sequor", [lhs; rhs] ->
    create_if builder loc block ~cond:(compile_in block lhs) ~result_type
      ~then_:(fun b -> create_bool builder loc b true)
      ~else_:(fun b -> compile_in b rhs)
  | "%revapply", [arg; func] | "%apply", [func; arg] ->
    compile_full_application st env block expr func [arg]
  | ("%raise" | "%reraise" | "%raise_notrace"), [exn] ->
    let kind =
      match name with
      | "%raise" -> "regular"
      | "%reraise" -> "reraise"
      | _ -> "notrace"
    in
    create_raise st loc block ~kind (compile_in block exn) result_type
  | _ -> (
    let values = compile_right_to_left (compile_in block) args in
    let file = expr.exp_loc.loc_start.pos_fname in
    let line = expr.exp_loc.loc_start.pos_lnum in
    let start = expr.exp_loc.loc_start in
    let column = start.pos_cnum - start.pos_bol in
    let end_column = expr.exp_loc.loc_end.pos_cnum - start.pos_bol in
    match name, values with
    | ( ( "%identity" | "%opaque" | "%obj_magic" | "%bytes_to_string"
        | "%bytes_of_string" ),
        [value] ) ->
      create_coerce builder loc block value result_type
    | ("%ignore" | "%poll"), _ -> create_unit builder loc block
    | "%cpu_relax", _ ->
      with_block builder block (fun () ->
          Ocaml_ops.Cpu_relax_op.create_value builder loc)
    | "%sendself", [obj; lab] ->
      let obj_val =
        create_coerce builder loc block obj (ocaml_value_type ctx)
      in
      let table = field_value st loc block obj_val 0 in
      let table_arr =
        create_coerce builder loc block table (ocaml_array_type ctx)
      in
      let lab = create_coerce builder loc block lab (ocaml_int_type ctx) in
      let meth =
        create_array_get builder loc block table_arr lab
          (Ocaml_ops.closure_type ctx)
      in
      create_apply builder loc block meth [obj_val] result_type
    | "%send", [obj; tag] | "%sendcache", [obj; tag; _; _] ->
      let obj_val =
        create_coerce builder loc block obj (ocaml_value_type ctx)
      in
      let tag_val = create_coerce builder loc block tag (ocaml_int_type ctx) in
      let meth =
        create_runtime_call st loc block "caml_get_public_method"
          [obj_val; tag_val]
          (Ocaml_ops.closure_type ctx)
      in
      create_apply builder loc block meth [obj_val] result_type
    | name, loc_val :: rest
      when String.starts_with ~prefix:"%atomic_" name
           && String.ends_with ~suffix:"_loc" name ->
      let base = String.sub name 1 (String.length name - 5) in
      let symbol = "caml_" ^ base ^ "_field" in
      let loc_val =
        create_coerce builder loc block loc_val (ocaml_value_type ctx)
      in
      let obj = field_value st loc block loc_val 0 in
      let ofs = field_value st loc block loc_val 1 in
      create_runtime_call st loc block symbol (obj :: ofs :: rest) result_type
    | _, [lhs; rhs] when List.mem_assoc name int_binops ->
      create_binop builder loc block (List.assoc name int_binops) lhs rhs
    | _, [lhs; rhs] when List.mem_assoc name float_binops ->
      create_float_binop builder loc block
        (List.assoc name float_binops)
        lhs rhs
    | "%negint", [value] ->
      create_binop builder loc block Sub (create_int builder loc block 0) value
    | "%succint", [value] ->
      create_binop builder loc block Add value (create_int builder loc block 1)
    | "%predint", [value] ->
      create_binop builder loc block Sub value (create_int builder loc block 1)
    | _, [lhs; rhs] when List.mem_assoc name comparisons ->
      let predicate, runtime_symbol = List.assoc name comparisons in
      if
        (arg_is is_immediate_type 0 && arg_is is_immediate_type 1)
        || (arg_is is_float_type 0 && arg_is is_float_type 1)
      then
        create_cmp builder loc block predicate lhs
          (create_coerce builder loc block rhs (Value.get_type lhs))
      else runtime runtime_symbol [lhs; rhs]
    | "%compare", [lhs; rhs] ->
      if
        (arg_is is_immediate_type 0 && arg_is is_immediate_type 1)
        || (arg_is is_float_type 0 && arg_is is_float_type 1)
      then
        let rhs = create_coerce builder loc block rhs (Value.get_type lhs) in
        create_coerce builder loc block
          (create_cmp builder loc block Ocaml_ops.Cmp_pred.Compare lhs rhs)
          result_type
      else
        let symbol =
          if arg_is is_string_type 0
          then "caml_string_compare"
          else "caml_compare"
        in
        runtime symbol [lhs; rhs]
    | "%eq", [lhs; rhs] -> physical_equal st loc block lhs rhs
    | "%noteq", [lhs; rhs] ->
      create_not builder loc block (physical_equal st loc block lhs rhs)
    | "%boolnot", [value] -> create_not builder loc block value
    | "%obj_is_int", [value] ->
      create_is_int builder loc block
        (create_coerce builder loc block value (ocaml_value_type ctx))
    | "%domain_index", _ ->
      with_block builder block (fun () ->
          Ocaml_ops.Domain_index_op.create_value builder loc)
    | "%tag_int", [value] ->
      with_block builder block (fun () ->
          Ocaml_ops.Tag_int_op.create_value builder
            ~value:
              (create_coerce builder loc block value
                 (Ocaml_ops.int64_utype ctx))
            loc)
    | "%obj_size", [value] ->
      array_length st loc block Generic_array
        (create_coerce builder loc block value (ocaml_array_type ctx))
    | "%obj_field", [obj; index] ->
      let array = create_coerce builder loc block obj (ocaml_array_type ctx) in
      let index = create_coerce builder loc block index (ocaml_int_type ctx) in
      create_coerce builder loc block
        (with_block builder block (fun () ->
             Ocaml_ops.Array_get_op.create_value builder ~array ~index
               ~result_type:(ocaml_value_type ctx) loc))
        result_type
    | "%obj_set_field", [obj; index; value] ->
      let array = create_coerce builder loc block obj (ocaml_array_type ctx) in
      let index = create_coerce builder loc block index (ocaml_int_type ctx) in
      let value =
        create_coerce builder loc block value (ocaml_value_type ctx)
      in
      with_block builder block (fun () ->
          Ocaml_ops.Array_set_op.create_value builder ~array ~index ~value loc)
    | "%negfloat", [value] ->
      let value =
        create_coerce builder loc block value (ocaml_float_type ctx)
      in
      create_coerce builder loc block
        (with_block builder block (fun () ->
             Ocaml_ops.Neg_float_op.create_value builder ~value loc))
        result_type
    | "%absfloat", [value] ->
      let value =
        create_coerce builder loc block value (ocaml_float_type ctx)
      in
      create_coerce builder loc block
        (with_block builder block (fun () ->
             Ocaml_ops.Abs_float_op.create_value builder ~value loc))
        result_type
    | "%floatofint", [value] ->
      let value = create_coerce builder loc block value (ocaml_int_type ctx) in
      create_coerce builder loc block
        (with_block builder block (fun () ->
             Ocaml_ops.Int_cast_op.create_value builder ~value
               ~result_type:(ocaml_float_type ctx) loc))
        result_type
    | "%intoffloat", [value] ->
      let value =
        create_coerce builder loc block value (ocaml_float_type ctx)
      in
      create_coerce builder loc block
        (with_block builder block (fun () ->
             Ocaml_ops.Int_cast_op.create_value builder ~value
               ~result_type:(ocaml_int_type ctx) loc))
        result_type
    | "%box_int64", [value] ->
      with_block builder block (fun () ->
          Ocaml_ops.Box_int64_op.create_value builder
            ~value:
              (create_coerce builder loc block value
                 (Ocaml_ops.int64_utype ctx))
            loc)
    | "%unbox_int64", [value] ->
      with_block builder block (fun () ->
          Ocaml_ops.Unbox_int64_op.create_value builder
            ~value:
              (create_coerce builder loc block value (ocaml_value_type ctx))
            loc)
    | "%get_idx", [base; offset]
      when Type.equal (Value.get_type offset) (Ocaml_ops.int64_utype ctx)
           && Type.equal result_type (Ocaml_ops.int64_utype ctx) ->
      with_block builder block (fun () ->
          Ocaml_ops.Get_idx_int64_op.create_value builder
            ~base:(create_coerce builder loc block base (ocaml_value_type ctx))
            ~offset loc)
    | "%set_idx", [base; offset; value]
      when Type.equal (Value.get_type offset) (Ocaml_ops.int64_utype ctx)
           && Type.equal (Value.get_type value) (Ocaml_ops.int64_utype ctx) ->
      with_block builder block (fun () ->
          Ocaml_ops.Set_idx_int64_op.create_value builder
            ~base:(create_coerce builder loc block base (ocaml_value_type ctx))
            ~offset ~value loc)
    | "%raise_with_backtrace", [exn; bt] ->
      ignore (runtime "caml_restore_raw_backtrace" [exn; bt] : Value.t);
      create_raise st loc block ~kind:"reraise" exn result_type
    | ("%field0" | "%field0_immut"), [value] ->
      field_get st loc block value 0 result_type
    | ("%field1" | "%field1_immut"), [value] ->
      field_get st loc block value 1 result_type
    | "%setfield0", [target; value] ->
      if Type.equal (Value.get_type target) (ocaml_record_type ctx)
      then create_record_set builder loc block target 0 value
      else create_block_set builder loc block target 0 value
    | "%makemutable", [value] ->
      with_block builder block (fun () ->
          Ocaml_ops.Alloc_record_op.create_value builder ~fields:[value] loc)
    | ("%incr" | "%decr"), [target] ->
      let op : Ocaml_ops.Bin_op_kind.t =
        if String.equal name "%incr" then Add else Sub
      in
      let current =
        create_record_get builder loc block target 0 (ocaml_int_type ctx)
      in
      create_record_set builder loc block target 0
        (create_binop builder loc block op current
           (create_int builder loc block 1))
    | "%array_length", [array] ->
      array_length st loc block
        (array_element_kind (List.hd args).exp_env (List.hd args).exp_type)
        array
    | ("%array_safe_get" | "%array_unsafe_get"), [array; index] ->
      array_get st loc block
        ~safe:(String.equal name "%array_safe_get")
        (array_element_kind (List.hd args).exp_env (List.hd args).exp_type)
        array index result_type
    | ("%array_safe_set" | "%array_unsafe_set"), [array; index; value] ->
      array_set st loc block
        ~safe:(String.equal name "%array_safe_set")
        (array_element_kind (List.hd args).exp_env (List.hd args).exp_type)
        array index value
    | "%floatarray_length", [array] ->
      array_length st loc block Float_array array
    | ("%floatarray_safe_get" | "%floatarray_unsafe_get"), [array; index] ->
      array_get st loc block
        ~safe:(String.equal name "%floatarray_safe_get")
        Float_array array index result_type
    | ("%floatarray_safe_set" | "%floatarray_unsafe_set"), [array; index; value]
      ->
      array_set st loc block
        ~safe:(String.equal name "%floatarray_safe_set")
        Float_array array index value
    | ("%string_length" | "%bytes_length"), [bytes] ->
      create_coerce builder loc block
        (with_block builder block (fun () ->
             Ocaml_ops.Bytes_len_op.create_value builder ~bytes loc))
        result_type
    | ("%string_unsafe_get" | "%bytes_unsafe_get"), [bytes; index] ->
      let index = create_coerce builder loc block index (ocaml_int_type ctx) in
      create_coerce builder loc block
        (with_block builder block (fun () ->
             Ocaml_ops.Bytes_get_op.create_value builder ~bytes ~index loc))
        result_type
    | "%bytes_unsafe_set", [bytes; index; value] ->
      let index = create_coerce builder loc block index (ocaml_int_type ctx) in
      let value = create_coerce builder loc block value (ocaml_int_type ctx) in
      with_block builder block (fun () ->
          Ocaml_ops.Bytes_set_op.create_value builder ~bytes ~index ~value loc)
    | "%sys_argv", [] -> runtime "caml_sys_argv" [create_unit builder loc block]
    | "%loc_FILE", _ -> create_string builder loc block file
    | "%loc_LINE", _ -> create_int builder loc block line
    | "%loc_MODULE", _ -> create_string builder loc block st.module_name
    | "%loc_LOC", _ ->
      create_string builder loc block
        (Printf.sprintf "File %S, line %d, characters %d-%d" file line column
           end_column)
    | "%loc_POS", _ ->
      create_alloc_block builder loc block 0
        [ create_string builder loc block file;
          create_int builder loc block line;
          create_int builder loc block column;
          create_int builder loc block end_column ]
    | _, _ when List.mem_assoc name constant_primitives ->
      create_coerce builder loc block
        (create_int builder loc block (List.assoc name constant_primitives))
        result_type
    | _, _ when List.mem_assoc name simple_runtime_primitives ->
      runtime (List.assoc name simple_runtime_primitives) values
    | "%bswap16", [x] ->
      let int_ty = ocaml_int_type ctx in
      let xi = create_coerce builder loc block x int_ty in
      let res =
        with_block builder block (fun () ->
            Ocaml_ops.Int_un_op.create_value builder ~op_name:Bswap ~operand:xi
              ~result_type:int_ty loc)
      in
      create_coerce builder loc block res result_type
    | ("%bswap_int32" | "%bswap_int64" | "%bswap_native"), [x] ->
      let ity =
        match name with
        | "%bswap_int32" -> Helpers.int32_type ctx
        | "%bswap_int64" -> Helpers.int64_type ctx
        | _ -> Helpers.nativeint_type ctx
      in
      let xi = create_coerce builder loc block x ity in
      let res =
        with_block builder block (fun () ->
            Ocaml_ops.Int_un_op.create_value builder ~op_name:Bswap ~operand:xi
              ~result_type:ity loc)
      in
      create_coerce builder loc block res result_type
    | _, _ when Option.is_some (boxed_integer_primitive name) -> (
      let ity_of_kind = function
        | "int32" -> Helpers.int32_type ctx
        | "int64" -> Helpers.int64_type ctx
        | "nativeint" -> Helpers.nativeint_type ctx
        | k -> failwith ("Unknown boxed int kind: " ^ k)
      in
      let parse_kind_op prim =
        List.find_map
          (fun kind ->
            let prefix = "%" ^ kind ^ "_" in
            if String.starts_with ~prefix prim
            then
              let op =
                String.sub prim (String.length prefix)
                  (String.length prim - String.length prefix)
              in
              Some (kind, op)
            else None)
          ["int32"; "int64"; "nativeint"]
      in
      let binop_of_str = function
        | "add" -> Some Ocaml_ops.Bin_op_kind.Add
        | "sub" -> Some Ocaml_ops.Bin_op_kind.Sub
        | "mul" -> Some Ocaml_ops.Bin_op_kind.Mul
        | "div" -> Some Ocaml_ops.Bin_op_kind.Div
        | "mod" -> Some Ocaml_ops.Bin_op_kind.Mod
        | "and" -> Some Ocaml_ops.Bin_op_kind.Land
        | "or" -> Some Ocaml_ops.Bin_op_kind.Lor
        | "xor" -> Some Ocaml_ops.Bin_op_kind.Lxor
        | "lsl" -> Some Ocaml_ops.Bin_op_kind.Lsl
        | "lsr" -> Some Ocaml_ops.Bin_op_kind.Lsr
        | "asr" -> Some Ocaml_ops.Bin_op_kind.Asr
        | _ -> None
      in
      let emit_unop op_name src_ty dst_ty a =
        let xi = create_coerce builder loc block a src_ty in
        let res =
          with_block builder block (fun () ->
              Ocaml_ops.Int_un_op.create_value builder ~op_name ~operand:xi
                ~result_type:dst_ty loc)
        in
        create_coerce builder loc block res result_type
      in
      let emit_cast src_ty dst_ty a =
        let xi = create_coerce builder loc block a src_ty in
        let res =
          with_block builder block (fun () ->
              Ocaml_ops.Int_cast_op.create_value builder ~value:xi
                ~result_type:dst_ty loc)
        in
        create_coerce builder loc block res result_type
      in
      match parse_kind_op name, values with
      | Some (kind, op_str), [a; b] when Option.is_some (binop_of_str op_str) ->
        let op_name = Option.get (binop_of_str op_str) in
        let ity = ity_of_kind kind in
        let lhs = create_coerce builder loc block a ity in
        let rhs =
          match op_name with
          | Lsl | Lsr | Asr ->
            create_coerce builder loc block b (ocaml_int_type ctx)
          | _ -> create_coerce builder loc block b ity
        in
        let res =
          with_block builder block (fun () ->
              Ocaml_ops.Bin_op.create_value builder ~op_name ~lhs ~rhs
                ~result_type:ity loc)
        in
        create_coerce builder loc block res result_type
      | Some (kind, "neg"), [a] ->
        let ity = ity_of_kind kind in
        emit_unop Neg ity ity a
      | Some (kind, "bswap"), [a] ->
        let ity = ity_of_kind kind in
        emit_unop Bswap ity ity a
      | Some (kind, "of_int"), [a] ->
        emit_cast (ocaml_int_type ctx) (ity_of_kind kind) a
      | Some (kind, "to_int"), [a] ->
        emit_cast (ity_of_kind kind) (ocaml_int_type ctx) a
      | Some (kind, "of_int32"), [a] ->
        emit_cast (Helpers.int32_type ctx) (ity_of_kind kind) a
      | Some (kind, "to_int32"), [a] ->
        emit_cast (ity_of_kind kind) (Helpers.int32_type ctx) a
      | Some (kind, "of_nativeint"), [a] ->
        emit_cast (Helpers.nativeint_type ctx) (ity_of_kind kind) a
      | Some (kind, "to_nativeint"), [a] ->
        emit_cast (ity_of_kind kind) (Helpers.nativeint_type ctx) a
      | Some (kind, "of_float"), [a] ->
        emit_cast (ocaml_float_type ctx) (ity_of_kind kind) a
      | Some (kind, "to_float"), [a] ->
        emit_cast (ity_of_kind kind) (ocaml_float_type ctx) a
      | _ -> runtime (Option.get (boxed_integer_primitive name)) values)
    | _, _ when List.mem_assoc name bigarray_access_primitives ->
      runtime (List.assoc name bigarray_access_primitives) values
    | _, _ when List.mem_assoc name multibyte_access_primitives ->
      runtime (List.assoc name multibyte_access_primitives) values
    | _, _ when String.starts_with ~prefix:"%caml_" name ->
      runtime (String.sub name 1 (String.length name - 1)) values
    | _, _ when String.starts_with ~prefix:"%" name ->
      unsupported ~loc:error_loc "unsupported primitive %s" name
    | _, _ ->
      let is_unboxed_float = function
        | _, Primitive.Unboxed_float Primitive.Boxed_float64 -> true
        | _ -> false
      in
      let noalloc = not prim.Primitive.prim_alloc in
      let all_reprs =
        prim.Primitive.prim_native_repr_res
        :: prim.Primitive.prim_native_repr_args
      in
      if List.for_all is_unboxed_float all_reprs
      then
        create_runtime_call ~noalloc ~unboxed_float:true st loc block
          (Primitive.native_name prim)
          values result_type
      else if List.for_all is_value_repr all_reprs
      then
        create_runtime_call ~noalloc st loc block
          (Primitive.native_name prim)
          values result_type
      else if prim.Primitive.prim_arity <= 5
      then runtime name values
      else
        unsupported ~loc:error_loc
          "unsupported external %s with unboxed arguments" name)

and field_get st loc block value index result_type =
  let builder = st.builder in
  if
    Type.equal (Value.get_type value)
      (ocaml_record_type (OpBuilder.get_context builder))
  then create_record_get builder loc block value index result_type
  else create_block_get builder loc block value index result_type

(* Native code evaluates the arguments of an application from right to left,
   then the function. *)
and compile_apply st env block (expr : Typedtree.expression)
    (func : Typedtree.expression) args =
  let builder = st.builder in
  let loc = file_line_col_loc builder expr.exp_loc.loc_start in
  let error_loc = expr.exp_loc in
  let applied =
    List.map
      (fun (_, (arg : Typedtree.apply_arg)) ->
        match arg with Arg (e, _) -> Some e | Omitted _ -> None)
      args
  in
  match
    Misc.Stdlib.List.some_if_all_elements_are_some applied, func.exp_desc
  with
  | Some arg_exprs, Texp_ident { desc = { val_kind = Val_prim prim; _ }; _ }
    when prim.prim_arity > 0
         && List.compare_length_with arg_exprs prim.prim_arity >= 0 -> (
    let prim_args, extra_args = Helpers.split_at prim.prim_arity arg_exprs in
    match extra_args with
    | [] -> compile_primitive st env block expr prim prim_args
    | _ :: _ ->
      let extra =
        compile_right_to_left (compile_expr st env block) extra_args
      in
      let _, prim_result =
        split_arrows ~loc:func.exp_loc func.exp_env prim.prim_arity
          func.exp_type
      in
      let closure =
        compile_primitive st env block
          { expr with exp_type = prim_result }
          prim prim_args
      in
      apply_callee st block ~loc ~error_loc
        (Unknown
           (create_coerce builder loc block closure
              (Ocaml_ops.closure_type (OpBuilder.get_context builder))))
        extra
        ~result_type:(map_type st expr.exp_env expr.exp_type))
  | Some arg_exprs, _ ->
    compile_full_application st env block expr func arg_exprs
  | None, _ ->
    let values =
      evaluate_right_to_left
        ~trivial:(function
          | Typedtree.Arg e -> is_trivial e | Typedtree.Omitted _ -> true)
        (function
          | Typedtree.Arg e -> Typedtree.Arg (compile_expr st env block e)
          | Typedtree.Omitted omitted -> Typedtree.Omitted omitted)
        (List.map
           (fun (_, (arg : Typedtree.apply_arg)) ->
             match arg with
             | Arg (e, _) -> Typedtree.Arg e
             | Omitted omitted -> Typedtree.Omitted omitted)
           args)
    in
    let callee = compile_callee st env block func in
    compile_partial_application st block ~loc ~error_loc ~ocaml_env:expr.exp_env
      callee values expr.exp_type

and compile_full_application st env block (expr : Typedtree.expression)
    (func : Typedtree.expression) arg_exprs =
  let loc = file_line_col_loc st.builder expr.exp_loc.loc_start in
  let values = compile_right_to_left (compile_expr st env block) arg_exprs in
  let callee = compile_callee st env block func in
  apply_callee st block ~loc ~error_loc:expr.exp_loc callee values
    ~result_type:(map_type st expr.exp_env expr.exp_type)

and compile_callee st env block (func : Typedtree.expression) =
  let as_closure () =
    let loc = file_line_col_loc st.builder func.exp_loc.loc_start in
    create_coerce st.builder loc block
      (compile_expr st env block func)
      (Ocaml_ops.closure_type (OpBuilder.get_context st.builder))
  in
  match func.exp_desc with
  | Texp_ident { path; desc = { val_kind = Val_reg _ | Val_mut _; _ }; _ } -> (
    match resolve_path env Value_component path with
    | Some (Function known) -> Top_level known
    | _ -> callee_of_value (as_closure ()))
  | _ -> callee_of_value (as_closure ())

and closure_of_callee st block ~loc ~error_loc = function
  | Top_level known ->
    check_closure_arity ~loc:error_loc known;
    static_closure st.builder loc st.module_block block known
  | Known (_, closure) | Unknown closure -> closure

(* Full applications of known functions are direct calls; the remaining
   arguments of an over-application, and partial applications, go through the
   generic application functions. *)
and apply_callee st block ~loc ~error_loc callee args ~result_type =
  let builder = st.builder in
  let closure_type = Ocaml_ops.closure_type (OpBuilder.get_context builder) in
  let direct known env_args =
    let args, extra_args = Helpers.split_at (arity known) args in
    let args =
      List.map2
        (fun ty arg -> create_coerce builder loc block arg ty)
        known.param_types args
    in
    let result =
      create_call builder loc block None known.name known.mangled_name
        (args @ env_args) known.result_type
    in
    match extra_args with
    | [] -> create_coerce builder loc block result result_type
    | _ :: _ ->
      create_apply builder loc block
        (create_coerce builder loc block result closure_type)
        extra_args result_type
  in
  match callee with
  | Top_level known when List.compare_length_with args (arity known) >= 0 ->
    direct known []
  | Known (known, closure) when List.compare_length_with args (arity known) >= 0
    ->
    direct known (if known.takes_env then [closure] else [])
  | Top_level _ | Known _ | Unknown _ ->
    create_apply builder loc block
      (closure_of_callee st block ~loc ~error_loc callee)
      args result_type

(* An application omitting labelled arguments, as [Translcore.transl_apply]
   builds it: the function is applied to the arguments before the first omitted
   one, and a closure takes the omitted argument then applies the rest. *)
and compile_partial_application st block ~loc ~error_loc ~ocaml_env callee
    values ty =
  let before, after = split_at_omitted values in
  let handle =
    match before with
    | [] -> closure_of_callee st block ~loc ~error_loc callee
    | _ :: _ ->
      apply_callee st block ~loc ~error_loc callee before
        ~result_type:(Ocaml_ops.closure_type (OpBuilder.get_context st.builder))
  in
  omitted_argument_closure st block ~loc ~error_loc ~ocaml_env handle after ty

(* The closure taking an omitted argument; [rest] are the arguments after it. *)
and omitted_argument_closure st block ~loc ~error_loc ~ocaml_env handle rest ty
    =
  let closure_type =
    Ocaml_ops.closure_type (OpBuilder.get_context st.builder)
  in
  let arg_type, result_type = arrow_parts ~loc:error_loc ocaml_env ty in
  let captured =
    handle
    :: List.filter_map
         (function
           | Typedtree.Arg value -> Some value | Typedtree.Omitted _ -> None)
         rest
  in
  let mangled_name = mangled_name_of_ident (Ident.create_local "fun") in
  let def_body fn_block ~params ~sibling:_ ~captured:inner =
    let substitute = List.combine captured inner in
    let inner_handle = callee_of_value (List.assq handle substitute) in
    let rec build applied = function
      | [] ->
        apply_callee st fn_block ~loc ~error_loc inner_handle applied
          ~result_type:(map_type st ocaml_env result_type)
      | Typedtree.Arg value :: rest ->
        build (applied @ [List.assq value substitute]) rest
      | Typedtree.Omitted _ :: rest ->
        let handle =
          apply_callee st fn_block ~loc ~error_loc inner_handle applied
            ~result_type:closure_type
        in
        omitted_argument_closure st fn_block ~loc ~error_loc ~ocaml_env handle
          (List.map
             (function
               | Typedtree.Arg value ->
                 Typedtree.Arg (List.assq value substitute)
               | Typedtree.Omitted omitted -> Typedtree.Omitted omitted)
             rest)
          result_type
    in
    build params rest
  in
  List.hd
    (compile_closures st block ~loc:error_loc ~captured
       [ { def_name = mangled_name;
           def_mangled_name = mangled_name;
           def_loc = error_loc;
           def_param_types = [map_type st ocaml_env arg_type];
           def_result_type = map_type st ocaml_env result_type;
           def_body
         } ])

(* A primitive used as a value is eta-expanded into a closure; [ident] is the
   occurrence of the primitive. *)
and primitive_closure st block (ident : Typedtree.expression) prim =
  primitive_closure_of_type st block ~loc:ident.exp_loc ~ocaml_env:ident.exp_env
    ident.exp_type prim

(* The eta-expansion of the primitive [prim] of type [ty]. *)
and primitive_closure_of_type st block ~(loc : Ocaml_location.t) ~ocaml_env ty
    prim =
  let arg_types, result_ocaml_type =
    split_arrows ~loc ocaml_env prim.Primitive.prim_arity ty
  in
  let params = List.map (fun _ -> Ident.create_local "arg") arg_types in
  let mangled_name =
    mangled_name_of_ident (Ident.create_local prim.Primitive.prim_name)
  in
  let def_body fn_block ~params:values ~sibling:_ ~captured:_ =
    let env =
      List.fold_left2
        (fun env id value -> Ident.Map.add id (Local value) env)
        Ident.Map.empty params values
    in
    compile_primitive st env fn_block
      (synthetic_ident ~loc ~ocaml_env
         (Ident.create_local prim.Primitive.prim_name)
         result_ocaml_type)
      prim
      (List.map2 (synthetic_ident ~loc ~ocaml_env) params arg_types)
  in
  List.hd
    (compile_closures st block ~loc ~captured:[]
       [ { def_name = mangled_name;
           def_mangled_name = mangled_name;
           def_loc = loc;
           def_param_types = List.map (map_type st ocaml_env) arg_types;
           def_result_type = map_type st ocaml_env result_ocaml_type;
           def_body
         } ])

(* The value of a binding, closures included. *)
and value_of_binding st block ~loc ~error_loc name binding result_type =
  match binding with
  | Primitive (prim, alias) ->
    create_coerce st.builder loc block
      (primitive_closure st block alias prim)
      result_type
  | Local _ | Global _ | Function _ | Structure _ ->
    binding_value st loc block ~error_loc name binding result_type

(* A set of [let rec] functions, or a single function, as closures. *)
and compile_function_closures st env block ~loc group =
  let ids = List.map fst group in
  let captured =
    captured_variables env ~exclude:ids
      (List.map (fun (_, expr) -> function_idents expr) group)
  in
  let defs =
    List.map
      (fun (id, expr) ->
        function_def st (global_env env) ~name:(mangled_name_of_ident id)
          ~mangled_name:(mangled_name_of_ident id) ~siblings:ids
          ~captured_ids:(List.map fst captured) expr)
      group
  in
  compile_closures st block ~loc ~captured:(List.map snd captured) defs

(* The closure definition of the function [expr]: its body sees [env], the
   functions [siblings] of its set and the variables [captured_ids]. *)
and function_def st env ~name ~mangled_name ~siblings ~captured_ids
    (expr : Typedtree.expression) =
  let params, body =
    match expr.exp_desc with
    | Texp_function { params; body; _ } -> params, body
    | _ -> unsupported ~loc:expr.exp_loc "expected a function"
  in
  let arity, body_loc =
    match (body : Typedtree.function_body) with
    | Tfunction_body e -> List.length params, e.exp_loc
    | Tfunction_cases cases -> List.length params + 1, cases.fc_loc
  in
  let arg_types, result =
    split_arrows ~loc:expr.exp_loc expr.exp_env arity expr.exp_type
  in
  let result_type = map_type st expr.exp_env result in
  let used, _ = function_idents expr in
  let def_body block ~params:values ~sibling ~captured =
    let env =
      List.fold_left2
        (fun env id value -> Ident.Map.add id (Local value) env)
        env captured_ids captured
    in
    let env =
      List.fold_left
        (fun env (j, id) ->
          if List.exists (Ident.same id) used
          then Ident.Map.add id (Local (sibling j)) env
          else env)
        env
        (List.mapi (fun j id -> j, id) siblings)
    in
    let param_values =
      List.filteri (fun i _ -> i < List.length params) values
    in
    let env = List.fold_left2 (bind_param st block) env params param_values in
    match body with
    | Tfunction_body e -> compile_expr st env block e
    | Tfunction_cases cases ->
      compile_function_cases st env block cases
        (List.nth values (List.length params))
        ~result_type
  in
  { def_name = name;
    def_mangled_name = mangled_name;
    def_loc = body_loc;
    def_param_types = List.map (map_type st expr.exp_env) arg_types;
    def_result_type = result_type;
    def_body
  }

and bind_param st block env (param : Typedtree.function_param) value =
  let env = Ident.Map.add param.fp_param (Local value) env in
  match param.fp_kind with
  | Tparam_pat pat -> bind_checked st env block pat value
  | Tparam_optional_default (pat, default, _) ->
    let builder = st.builder in
    let ctx = OpBuilder.get_context builder in
    let loc = file_line_col_loc builder param.fp_loc.loc_start in
    let option = create_coerce builder loc block value (ocaml_value_type ctx) in
    let result_type = map_type st pat.pat_env pat.pat_type in
    let actual =
      create_if builder loc block
        ~cond:(create_is_int builder loc block option)
        ~result_type
        ~then_:(fun b ->
          create_coerce builder loc b
            (compile_expr st env b default)
            result_type)
        ~else_:(fun b -> create_block_get builder loc b option 0 result_type)
    in
    bind_checked st env block pat actual

(* [function] cases, matching the last parameter [value]. *)
and compile_function_cases st env block (cases : Typedtree.function_cases) value
    ~result_type =
  compile_cases st
    (Ident.Map.add cases.fc_param (Local value) env)
    block ~loc:cases.fc_loc value ~partial:cases.fc_partial ~result_type
    (List.map
       (fun (case : Typedtree.value Typedtree.case) ->
         case.c_lhs, case.c_guard, case.c_rhs)
       cases.fc_cases)

(* The arms of a match on [value]: [(pattern, guard, body)]. *)
and compile_cases ?on_no_match st env block ~(loc : Ocaml_location.t) value
    ~partial ~result_type cases =
  let builder = st.builder in
  let mloc = file_line_col_loc builder loc.loc_start in
  let rec chain block = function
    | [] -> (
      match on_no_match with
      | Some f -> f block
      | None -> raise_match_failure st block ~loc)
    | (pat, guard, body) :: rest -> (
      let arm b = compile_expr st (bind_pattern st env b pat value) b body in
      let guard_test b =
        Option.map
          (fun guard ->
            compile_expr st (bind_pattern st env b pat value) b guard)
          guard
      in
      let exhaustive =
        match rest, guard, (partial : Typedtree.partial) with
        | [], None, Total -> true
        | _ -> false
      in
      let cond =
        if exhaustive
        then None
        else
          conj st mloc block
            [(fun b -> pattern_test st env b pat value); guard_test]
      in
      match cond with
      | None -> arm block
      | Some cond ->
        create_if builder mloc block ~cond ~result_type ~then_:arm
          ~else_:(fun b -> chain b rest))
  in
  chain block cases

(* [try body with cases]. Exceptions that no case matches are re-raised. With
   [wrap_exn], the handler only wraps the exception, for the caller to match it
   outside the handler. *)
and compile_try ?wrap_exn st env block ~(loc : Ocaml_location.t) ~result_type
    ~body cases =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let mloc = file_line_col_loc builder loc.loc_start in
  let body_region, body_block = single_block_region mloc in
  create_yield builder mloc body_block
    (create_coerce builder mloc body_block (body body_block) result_type);
  let handler_region, handler_block =
    single_block_region ~arg_types:[ocaml_value_type ctx] mloc
  in
  let exn = Operation.Block.get_argument handler_block 0 in
  let handled =
    match wrap_exn with
    | Some wrap -> wrap handler_block exn
    | None ->
      compile_exn_handler st env handler_block ~loc ~result_type exn cases
  in
  create_yield builder mloc handler_block
    (create_coerce builder mloc handler_block handled result_type);
  with_block builder block (fun () ->
      Ocaml_ops.Try_op.create_value builder ~result_type ~body_region
        ~handler_region mloc)

and compile_exn_handler st env block ~loc ~result_type exn cases =
  compile_cases st env block ~loc exn ~partial:Typedtree.Partial ~result_type
    cases ~on_no_match:(fun b ->
      create_raise st
        (file_line_col_loc st.builder loc.Ocaml_location.loc_start)
        b ~kind:"reraise" exn result_type)

(* Top-level functions take no environment: what they use from the structure
   lives in the module block. *)
and compile_top_level_functions st env rec_flag group =
  let ids = List.map fst group in
  let siblings =
    match (rec_flag : Asttypes.rec_flag) with
    | Recursive -> ids
    | Nonrecursive -> []
  in
  let defs =
    List.map
      (fun (id, expr) ->
        function_def st env ~name:(Ident.name id)
          ~mangled_name:(mangled_name_of_ident id) ~siblings ~captured_ids:[]
          expr)
      group
  in
  let knowns = known_functions defs ~takes_env:false in
  define_functions st ~captured:[] defs knowns;
  knowns

(* [let rec] bindings: functions, and lazy values that may refer to each other
   and to the functions. The lazy blocks are allocated first, then filled with
   their thunks, like native code does through [caml_update_dummy]. *)
and compile_recursive_bindings st env block ~(loc : Ocaml_location.t) bindings =
  let builder = st.builder in
  let mloc = file_line_col_loc builder loc.loc_start in
  let functions, lazies =
    List.partition_map
      (fun (binding : Typedtree.value_binding) ->
        match binding.vb_pat.pat_desc, binding.vb_expr.exp_desc with
        | Tpat_var { id; _ }, _ when is_function binding.vb_expr ->
          Either.Left (id, binding.vb_expr)
        | Tpat_var { id; _ }, Texp_lazy body -> Either.Right (id, body)
        | _ ->
          unsupported ~loc:binding.vb_loc
            "recursive definitions of values other than functions and lazy \
             values are not supported yet")
      bindings
  in
  let lazy_blocks =
    List.map
      (fun (id, _) ->
        ( id,
          create_alloc_block builder mloc block Runtimetags.lazy_tag
            [create_unit builder mloc block] ))
      lazies
  in
  let env =
    List.fold_left
      (fun env (id, value) -> Ident.Map.add id (Local value) env)
      env lazy_blocks
  in
  let closures =
    match functions with
    | [] -> []
    | _ :: _ ->
      List.combine (List.map fst functions)
        (compile_function_closures st env block ~loc functions)
  in
  let env =
    List.fold_left
      (fun env (id, value) -> Ident.Map.add id (Local value) env)
      env closures
  in
  List.iter2
    (fun (_, body) (_, lazy_block) ->
      ignore
        (create_block_set builder mloc block lazy_block 0
           (thunk_closure st env block ~loc body)
          : Value.t))
    lazies lazy_blocks;
  closures @ lazy_blocks

(* The closure of [lazy body]. *)
and thunk_closure st env block ~loc (body : Typedtree.expression) =
  let ctx = OpBuilder.get_context st.builder in
  closure_of_code st block ~loc ~name:"lazy" ~env
    ~captured:(captured_variables env ~exclude:[] [function_idents body])
    ~param_type:(ocaml_unit_type ctx)
    ~result_type:(map_type st body.exp_env body.exp_type)
    (fun env fn_block _ -> compile_expr st env fn_block body)

(* [lazy body], represented as in native code. *)
and compile_lazy st env block (expr : Typedtree.expression) body =
  let builder = st.builder in
  let loc = file_line_col_loc builder expr.exp_loc.loc_start in
  let result_type = map_type st expr.exp_env expr.exp_type in
  match Typeopt.classify_lazy_argument body with
  | `Constant_or_function | `Identifier `Other ->
    create_coerce builder loc block (compile_expr st env block body) result_type
  | `Float_that_cannot_be_shortcut | `Identifier `Forward_value ->
    create_alloc_block builder loc block Runtimetags.forward_tag
      [compile_expr st env block body]
  | `Other ->
    create_alloc_block builder loc block Runtimetags.lazy_tag
      [thunk_closure st env block ~loc:expr.exp_loc body]

(* Applies [coercion] to the module [value], like [Translmod.apply_coercion]. *)
and apply_coercion st env block ~(loc : Ocaml_location.t) value
    (coercion : Typedtree.module_coercion) =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let mloc = file_line_col_loc builder loc.loc_start in
  let value_type = ocaml_value_type ctx in
  match coercion with
  | Tcoerce_none -> value
  | Tcoerce_structure { pos_cc_list; id_pos_list; _ } ->
    let field pos =
      if pos < 0
      then
        create_coerce builder mloc block
          (create_unit builder mloc block)
          value_type
      else create_block_get builder mloc block value pos value_type
    in
    (* Aliases inside the coerced module refer to its components. *)
    let alias_env =
      lazy
        (List.fold_left
           (fun alias_env (id, pos, coercion) ->
             Ident.Map.add id
               (Local (apply_coercion st env block ~loc (field pos) coercion))
               alias_env)
           env id_pos_list)
    in
    let coerce_field (pos, (coercion : Typedtree.module_coercion)) =
      match coercion with
      | Tcoerce_alias _ ->
        apply_coercion st (Lazy.force alias_env) block ~loc (field pos) coercion
      | _ -> apply_coercion st env block ~loc (field pos) coercion
    in
    module_block st block mloc (List.map coerce_field pos_cc_list)
  | Tcoerce_functor (arg_coercion, result_coercion) ->
    let functor_id = Ident.create_local "functor" in
    closure_of_code st block ~loc ~name:"functor" ~env
      ~captured:[functor_id, value]
      ~param_type:value_type ~result_type:value_type
      (fun env fn_block arg ->
        let functor_ =
          binding_value st mloc fn_block ~error_loc:loc "functor"
            (Ident.Map.find functor_id env)
            (Ocaml_ops.closure_type ctx)
        in
        let arg = apply_coercion st env fn_block ~loc arg arg_coercion in
        apply_coercion st env fn_block ~loc
          (create_apply builder mloc fn_block functor_ [arg] value_type)
          result_coercion)
  | Tcoerce_primitive { pc_desc; pc_type; pc_env; pc_loc; _ } ->
    primitive_closure_of_type st block ~loc:pc_loc ~ocaml_env:pc_env pc_type
      pc_desc
  | Tcoerce_alias (ocaml_env, path, coercion) ->
    apply_coercion st env block ~loc
      (module_path_value st env block ~loc ~ocaml_env path)
      coercion

(* The closure of a functor: it takes the argument module and returns the result
   module. *)
and functor_closure st env block ~prefix (mexpr : Typedtree.module_expr) param
    body =
  let value_type = ocaml_value_type (OpBuilder.get_context st.builder) in
  let param_id, prefix =
    match (param : Typedtree.functor_parameter) with
    | Unit -> None, None
    | Named (id, _, _, _) ->
      let name = Option.fold ~none:"_" ~some:Ident.name id in
      id, Option.map (fun prefix -> Printf.sprintf "%s(%s)" prefix name) prefix
  in
  closure_of_code st block ~loc:mexpr.mod_loc ~name:"functor" ~env
    ~captured:
      (captured_variables env ~exclude:[]
         [used_idents (fun iterator -> iterator.module_expr iterator mexpr)])
    ~param_type:value_type ~result_type:value_type
    (fun env fn_block arg ->
      let env =
        match param_id with
        | Some id -> Ident.Map.add id (Local arg) env
        | None -> env
      in
      fst (compile_module st Dynamic ~prefix env fn_block body))

(* The runtime value of a module expression, with what is known of its
   components. [prefix] names the exceptions it defines. *)
and compile_module st placement ~prefix env block
    (mexpr : Typedtree.module_expr) =
  let builder = st.builder in
  let ctx = OpBuilder.get_context builder in
  let loc = file_line_col_loc builder mexpr.mod_loc.loc_start in
  let error_loc = mexpr.mod_loc in
  let value_type = ocaml_value_type ctx in
  match mexpr.mod_desc with
  | Tmod_structure str ->
    let _, fields = compile_structure st placement ~prefix env block str in
    let components =
      List.map
        (fun (key, _) ->
          match List.assoc_opt key fields with
          | Some binding ->
            value_of_binding st block ~loc ~error_loc (snd key) binding
              value_type
          | None -> unsupported ~loc:error_loc "no definition for %s" (snd key))
        (runtime_components (module_signature mexpr))
    in
    module_block st block loc components, fields
  | Tmod_constraint (inner, _, _, coercion) ->
    let value, fields = compile_module st placement ~prefix env block inner in
    apply_coercion st env block ~loc:error_loc value coercion, fields
  | Tmod_ident (path, _) ->
    let fields =
      match resolve_path env Module_component path with
      | Some (Structure { fields; _ }) -> fields
      | _ -> []
    in
    ( module_path_value st env block ~loc:error_loc ~ocaml_env:mexpr.mod_env path,
      fields )
  | Tmod_functor (param, body) ->
    functor_closure st env block ~prefix mexpr param body, []
  | Tmod_apply (funct, arg, coercion) ->
    let arg, _ = compile_module st Dynamic ~prefix:None env block arg in
    let arg = apply_coercion st env block ~loc:error_loc arg coercion in
    apply_functor st env block ~loc funct arg, []
  | Tmod_apply_unit funct ->
    let unit =
      create_coerce builder loc block (create_unit builder loc block) value_type
    in
    apply_functor st env block ~loc funct unit, []
  | Tmod_unpack _ ->
    unsupported ~loc:error_loc "first-class modules are not supported"

and apply_functor st env block ~loc funct arg =
  let ctx = OpBuilder.get_context st.builder in
  let functor_, _ = compile_module st Dynamic ~prefix:None env block funct in
  create_apply st.builder loc block
    (create_coerce st.builder loc block functor_ (Ocaml_ops.closure_type ctx))
    [arg] (ocaml_value_type ctx)

and compile_structure st placement ~prefix env block (str : Typedtree.structure)
    =
  List.fold_left
    (fun (env, fields) (item : Typedtree.structure_item) ->
      try compile_structure_item st placement ~prefix env fields block item
      with Unsupported_type ty ->
        unsupported ~loc:item.str_loc "unsupported type %a" Printtyp.type_expr
          ty)
    (env, []) str.str_items

and compile_structure_item st placement ~prefix env fields block
    (item : Typedtree.structure_item) =
  let builder = st.builder in
  let loc = file_line_col_loc builder item.str_loc.loc_start in
  let error_loc = item.str_loc in
  let value_type = ocaml_value_type (OpBuilder.get_context builder) in
  let define kind id binding (env, fields) =
    Ident.Map.add id binding env, ((kind, Ident.name id), binding) :: fields
  in
  (* Binds [id] to [binding], whose runtime value [value] goes to the module
     block when the structure has one. *)
  let place kind id ~value binding acc =
    match placement with
    | Static layout ->
      let slot = Ident.Tbl.find layout.slots id in
      store_global st loc block slot (value ());
      let binding =
        match binding with
        | Structure structure ->
          Structure { structure with value = Global slot }
        | Function _ | Primitive _ -> binding
        | Local _ | Global _ -> Global slot
      in
      define kind id binding acc
    | Dynamic -> define kind id binding acc
  in
  let place_value kind id value acc =
    place kind id ~value:(fun () -> value) (Local value) acc
  in
  let place_binding kind id binding acc =
    place kind id
      ~value:(fun () ->
        value_of_binding st block ~loc ~error_loc (Ident.name id) binding
          value_type)
      binding acc
  in
  let define_extension acc (ext : Typedtree.extension_constructor) =
    let value =
      match ext.ext_kind with
      | Text_decl _ ->
        create_exception_constructor st loc block
          (match prefix with
          | Some prefix -> prefix ^ "." ^ Ident.name ext.ext_id
          | None -> Ident.name ext.ext_id)
      | Text_rebind (path, _) ->
        extension_constructor_value st loc block (fst acc)
          ~ocaml_env:item.str_env ~error_loc path
    in
    place_value Extension_component ext.ext_id value acc
  in
  match item.str_desc with
  | Tstr_eval (expr, _, _) ->
    ignore (compile_expr st env block expr : Value.t);
    env, fields
  | Tstr_value (rec_flag, bindings) -> (
    let aliases, bindings =
      List.partition_map
        (fun binding ->
          match primitive_alias binding with
          | Some alias -> Either.Left alias
          | None -> Either.Right binding)
        bindings
    in
    let ((env, _) as acc) =
      List.fold_left
        (fun acc (id, prim, alias) ->
          place_binding Value_component id (Primitive (prim, alias)) acc)
        (env, fields) aliases
    in
    let functions, values =
      List.partition_map
        (fun (binding : Typedtree.value_binding) ->
          match binding.vb_pat.pat_desc with
          | Tpat_var { id; _ } when is_function binding.vb_expr ->
            Either.Left (id, binding.vb_expr)
          | _ -> Either.Right binding)
        bindings
    in
    let bind_values acc =
      List.fold_left
        (fun acc (binding : Typedtree.value_binding) ->
          let bound =
            bind_checked st env block binding.vb_pat
              (compile_expr st env block binding.vb_expr)
          in
          List.fold_left
            (fun acc id ->
              match Ident.Map.find id bound with
              | Local value -> place_value Value_component id value acc
              | _ -> unsupported ~loc:error_loc "unsupported binding")
            acc
            (Typedtree.pat_bound_idents binding.vb_pat))
        acc values
    in
    match placement, rec_flag, values with
    | Static _, Nonrecursive, _ | Static _, Recursive, [] ->
      let knowns = compile_top_level_functions st env rec_flag functions in
      List.fold_left2
        (fun acc (id, _) known ->
          place_binding Value_component id (Function known) acc)
        acc functions knowns
      |> bind_values
    | Dynamic, Nonrecursive, _ ->
      List.fold_left
        (fun acc (id, expr) ->
          place_value Value_component id
            (List.hd
               (compile_function_closures st env block ~loc:error_loc
                  [id, expr]))
            acc)
        acc functions
      |> bind_values
    | (Static _ | Dynamic), Recursive, _ ->
      List.fold_left
        (fun acc (id, value) -> place_value Value_component id value acc)
        acc
        (compile_recursive_bindings st env block ~loc:error_loc bindings))
  | Tstr_exception { tyexn_constructor = ext; _ } ->
    define_extension (env, fields) ext
  | Tstr_typext { tyext_constructors; _ } ->
    List.fold_left define_extension (env, fields) tyext_constructors
  | Tstr_module { mb_id = Some id; mb_presence = Mp_absent; _ }
    when match placement with
         | Static layout -> (
           match Ident.Tbl.find_opt layout.slots id with
           | Some slot -> slot.symbol <> layout.unit_block
           | None -> true)
         | Dynamic -> true ->
    env, fields
  | Tstr_module { mb_id; mb_expr; _ } -> (
    let prefix =
      Option.map
        (fun prefix ->
          prefix ^ "." ^ Option.fold ~none:"_" ~some:Ident.name mb_id)
        prefix
    in
    let value, module_fields =
      compile_module st placement ~prefix env block mb_expr
    in
    match mb_id with
    | None -> env, fields
    | Some id ->
      place Module_component id
        ~value:(fun () -> value)
        (Structure { value = Local value; fields = module_fields })
        (env, fields))
  | Tstr_include { incl_mod; incl_type; _ } ->
    let value, module_fields =
      compile_module st placement ~prefix env block incl_mod
    in
    let acc =
      List.fold_left
        (fun acc (pos, (kind, id)) ->
          match List.assoc_opt (kind, Ident.name id) module_fields with
          | Some binding -> place_binding kind id binding acc
          | None ->
            place_value kind id
              (create_block_get builder loc block value pos value_type)
              acc)
        (env, fields)
        (included_components incl_type)
    in
    List.fold_left
      (fun acc sg_item ->
        match placement, sg_item with
        | ( Static layout,
            Types.Sig_value
              (id, { Types.val_kind = Val_prim prim; val_type; _ }, _) )
          when prim.Primitive.prim_arity > 0 && Ident.Tbl.mem layout.slots id ->
          let alias =
            synthetic_ident ~loc:error_loc ~ocaml_env:item.str_env id val_type
          in
          place_binding Value_component id (Primitive (prim, alias)) acc
        | _ -> acc)
      acc incl_type
  | Tstr_primitive { val_id; val_val; _ } -> (
    match placement, val_val.Types.val_kind with
    | Static layout, Val_prim prim
      when prim.Primitive.prim_arity > 0 && Ident.Tbl.mem layout.slots val_id ->
      let alias =
        synthetic_ident ~loc:error_loc ~ocaml_env:item.str_env val_id
          val_val.val_type
      in
      place_binding Value_component val_id
        (Primitive (prim, alias))
        (env, fields)
    | _ -> env, fields)
  | Tstr_type _ | Tstr_modtype _ | Tstr_class_type _ | Tstr_attribute _
  | Tstr_jkind _
  | Tstr_open { open_expr = { mod_desc = Tmod_ident _; _ }; _ } ->
    env, fields
  | Tstr_recmodule _ ->
    unsupported ~loc:error_loc "recursive modules are not supported"
  | Tstr_class _ -> unsupported ~loc:error_loc "classes are not supported"
  | Tstr_open _ -> unsupported ~loc:error_loc "unsupported open"

let compile_from_typed ~module_name ~output_prefix ~ppf_dump
    (impl : Typedtree.implementation) =
  Format.fprintf ppf_dump "Compiling module %s to MLIR\n%!" module_name;
  let ctx = MlirContext.create () in
  (* The context is destroyed when [ctx] is finalised, while the IR built from
     it is still in use: keep [ctx] alive until the object file is written. *)
  Fun.protect ~finally:(fun () ->
      ignore (Sys.opaque_identity ctx : MlirContext.t))
  @@ fun () ->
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
  let region, block = single_block_region loc in
  let ocaml_mod =
    Ocaml_ops.Module_op.create builder ~sym_name:module_name ~body:region loc
  in
  let layout =
    compute_layout
      ~unit_block:(unit_symbol (Compilation_unit.get_current_exn ()))
      impl
  in
  ignore
    (with_block builder block (fun () ->
         Ocaml_ops.Module_block_op.create builder ~symbol:layout.unit_block
           ~fields:(Int64.of_int layout.exported_fields)
           ~private_symbol:layout.private_block
           ~private_fields:(Int64.of_int layout.private_fields)
           loc)
      : Operation.t);
  let entry_region, entry_block = single_block_region loc in
  ignore
    (with_block builder block (fun () ->
         Ocaml_ops.Entry_op.create builder ~body:entry_region loc)
      : Operation.t);
  let st =
    { builder;
      module_block = block;
      created_externs = ref StringSet.empty;
      module_name;
      tmc_arguments = tmc_arguments impl.structure
    }
  in
  reset_function_tables ();
  ignore
    (compile_structure st (Static layout) ~prefix:(Some module_name)
       Ident.Map.empty entry_block impl.structure
      : env * _);
  check_exported_components layout impl;
  let oc = open_out (output_prefix ^ ".mlir") in
  output_string oc (Operation.to_string ~debug_info:true ocaml_mod);
  close_out oc;
  (* Unit-level symbols carry the unit name mangled like native code does. *)
  let linkage_module_name =
    Symbol.linkage_name_for_ocamlobjinfo (Symbol.for_current_unit ())
  in
  let std_mod =
    Lower_to_llvm.lower_module ~module_name:linkage_module_name ocaml_mod
  in
  let std_op = BuiltinOps.ModuleOp.get_operation std_mod in
  let std_oc = open_out (output_prefix ^ "_std.mlir") in
  output_string std_oc (Operation.to_string std_op);
  close_out std_oc;
  Lower_to_llvm.emit_object ~module_name:linkage_module_name ~output_prefix
    std_mod;
  Format.fprintf ppf_dump "Generated object file: %s.o\n%!" output_prefix
