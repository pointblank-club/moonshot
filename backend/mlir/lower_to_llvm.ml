open Omlir
open Helpers

let pattern_table :
    ( string,
      lower_ctx ->
      Location.t ->
      Operation.t ->
      Value.t Value_map.t ->
      Value.t Value_map.t )
    Hashtbl.t =
  let tbl = Hashtbl.create 32 in
  List.iter
    (List.iter (fun (module P : PATTERN) ->
         Hashtbl.replace tbl P.op_name P.lower))
    [ Lower_constants.patterns;
      Lower_arith.patterns;
      Lower_blocks.patterns;
      Lower_data.patterns;
      Lower_calls.patterns;
      Lower_closures.patterns;
      Lower_control_flow.patterns ];
  tbl

let apply_pattern ctx env op =
  let name = Operation.get_name op in
  match Hashtbl.find_opt pattern_table name with
  | Some fn -> fn ctx (Operation.get_location op) op env
  | None -> failwith ("Unhandled op in pure-OCaml lowering: " ^ name)

let lower_block ctx env block =
  Operation.Block.fold_ops (fun acc op -> apply_pattern ctx acc op) env block

let lower_region ctx env region =
  Operation.Region.fold_blocks
    (fun acc block -> lower_block ctx acc block)
    env region

let lower_module ~module_name ocaml_mod =
  let mlir_ctx = Operation.get_context ocaml_mod in
  let builder = OpBuilder.create mlir_ctx in
  let loc = OpBuilder.get_unknown_loc builder in
  let std_mod = BuiltinOps.ModuleOp.create_empty loc in
  let mod_op = BuiltinOps.ModuleOp.get_operation std_mod in
  let mod_block =
    Operation.get_first_region mod_op |> Operation.Region.get_first_block
  in
  OpBuilder.set_insertion_point_to_end builder mod_block;
  let state = create_state ~module_name ~mod_block in
  collect_module_metadata state ocaml_mod;
  let ctx = { state; builder; lower_region } in
  ignore (apply_pattern ctx Value_map.empty ocaml_mod : Value.t Value_map.t);
  std_mod, state.calling_conventions
