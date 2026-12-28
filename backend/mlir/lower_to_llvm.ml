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
      Lower_control_flow.patterns;
      Lower_exceptions.patterns ];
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

let quote_mlir_string s =
  let buf = Buffer.create (String.length s + 2) in
  Buffer.add_char buf '"';
  String.iter
    (function
      | ('"' | '\\') as c ->
        Buffer.add_char buf '\\';
        Buffer.add_char buf c
      | '\t' -> Buffer.add_string buf "\\t"
      | c -> Buffer.add_char buf c)
    s;
  Buffer.add_char buf '"';
  Buffer.contents buf

let set_module_asm std_mod lines =
  if lines <> []
  then
    let op = BuiltinOps.ModuleOp.get_operation std_mod in
    let attr =
      Attribute.parse (Operation.get_context op)
        ("[" ^ String.concat ", " (List.map quote_mlir_string lines) ^ "]")
    in
    let name = StringRef.of_string "llvm.module_asm" in
    Bindings.Ir.mlirOperationSetAttributeByName op.raw name.raw attr.raw

(* Symbols are written like native code writes them in assembly (see
   [Asm_symbol.escape]): characters other than letters, digits, [_] and [.]
   become [$xx]. *)
let escape_symbol name =
  let b = Buffer.create (String.length name) in
  String.iter
    (function
      | ('A' .. 'Z' | 'a' .. 'z' | '0' .. '9' | '_' | '.') as c ->
        Buffer.add_char b c
      | c -> Printf.bprintf b "$%02x" (Char.code c))
    name;
  Buffer.contents b

let escape_symbols std_mod =
  let mod_op = BuiltinOps.ModuleOp.get_operation std_mod in
  let ctx = Operation.get_context mod_op in
  let sym_name = StringRef.of_string "sym_name" in
  Operation.Region.get_first_block (Operation.get_first_region mod_op)
  |> Operation.Block.iter_ops (fun op ->
      match Operation.get_attr op "sym_name" with
      | Some attr when Attribute.is_string attr ->
        let name = Attribute.get_string_value attr in
        let escaped = escape_symbol name in
        if not (String.equal name escaped)
        then (
          let old_ref = StringRef.of_string name in
          let new_ref = StringRef.of_string escaped in
          ignore
            (Bindings.Ir.mlirSymbolTableReplaceAllSymbolUses old_ref.raw
               new_ref.raw mod_op.raw
              : Bindings.Support.mlir_logical_result);
          Bindings.Ir.mlirOperationSetAttributeByName op.raw sym_name.raw
            (Attribute.get_string ctx escaped).raw;
          (* The C strings must outlive the calls. *)
          ignore (Sys.opaque_identity (old_ref, new_ref, sym_name)))
      | _ -> ())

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
  set_module_asm std_mod (List.rev state.module_asm |> List.concat_map snd);
  escape_symbols std_mod;
  std_mod

let lto_enabled () =
  match !Oxcaml_flags.opt_level with
  | Set (O3 | O4) -> true
  | Default | Set (Oclassic | O2) -> false

let llvm_opt_settings () =
  let open Omlir_bindings.Llvmir_extra in
  match !Oxcaml_flags.opt_level with
  | Set Oclassic -> "default<O1>", LLVMCodeGenLevelLess, None
  | Default | Set O2 -> "default<O2>", LLVMCodeGenLevelDefault, None
  | Set (O3 | O4) -> "default<O3>", LLVMCodeGenLevelAggressive, Some 450

(* Same pipeline as the OxCaml LLVM backend: optimise first, then make every
   safepoint explicit so that the fork's AsmPrinter emits the frametable
   ([caml<Module>__frametable], named after the module identifier). *)
let optimise_and_rewrite_statepoints llvm_mod tm pass_pipeline ~inline_threshold
    =
  Caml_bindings.run_llvm_passes llvm_mod tm pass_pipeline inline_threshold;
  Caml_bindings.extract_gc_results_early llvm_mod;
  Caml_bindings.run_llvm_passes llvm_mod tm "rewrite-statepoints-for-gc" None

let emit_object ~module_name ~output_prefix std_mod =
  let open Target.Llvmir in
  Llvm.initialize_native_target ();
  let llvm_ctx = Llvm.Context.create () in
  let llvm_mod = Llvm.Module.create_from_mlir_module std_mod llvm_ctx in
  Caml_bindings.remap_ocaml_calling_conventions llvm_mod.raw;
  Llvm.Module.add_ident_metadata llvm_mod llvm_ctx "OCaml MLIR dialect unknown";
  Llvm.Module.set_identifier_and_source_file_name llvm_mod
    ~ident:(escape_symbol module_name)
    ~source_filename:(Filename.basename output_prefix ^ ".ml");
  let triple = Llvm.get_default_target_triple () in
  Llvm.Module.set_target llvm_mod triple;
  let pass_pipeline, codegen_opt_level, inline_threshold =
    llvm_opt_settings ()
  in
  let tm =
    Llvm.create_target_machine
      (Llvm.get_target_from_triple triple)
      triple "generic" "" codegen_opt_level LLVMRelocPIC LLVMCodeModelDefault
  in
  Llvm.Module.set_data_layout_from_target_machine llvm_mod tm;
  Llvm.Module.print_to_file llvm_mod (output_prefix ^ ".ll");
  Caml_bindings.write_bitcode_to_file llvm_mod.raw (output_prefix ^ ".bc");
  if not (lto_enabled ())
  then (
    optimise_and_rewrite_statepoints llvm_mod.raw tm pass_pipeline
      ~inline_threshold;
    Llvm.target_machine_emit_to_file tm llvm_mod.raw (output_prefix ^ ".o")
      LLVMObjectFile)

let link_bitcode bc_files output_obj =
  match bc_files with
  | [] -> ()
  | first :: rest ->
    let open Target.Llvmir in
    let ident_of_path path =
      Filename.basename path |> Filename.remove_extension
      |> String.capitalize_ascii |> escape_symbol
    in
    Llvm.initialize_native_target ();
    let llvm_ctx = Llvm.Context.create () in
    let merged = Caml_bindings.load_bitcode llvm_ctx.raw first in
    let first_ident = ident_of_path first in
    Llvm.Module.set_identifier_and_source_file_name
      { Llvm.Module.raw = merged }
      ~ident:first_ident ~source_filename:(Filename.basename first);
    let secondary_idents =
      List.map
        (fun path ->
          let src = Caml_bindings.load_bitcode llvm_ctx.raw path in
          Caml_bindings.link_modules merged src;
          ident_of_path path)
        rest
    in
    let triple = Llvm.get_default_target_triple () in
    let pass_pipeline, codegen_opt_level, inline_threshold =
      llvm_opt_settings ()
    in
    let tm =
      Llvm.create_target_machine
        (Llvm.get_target_from_triple triple)
        triple "generic" "" codegen_opt_level LLVMRelocPIC LLVMCodeModelDefault
    in
    optimise_and_rewrite_statepoints merged tm pass_pipeline ~inline_threshold;
    List.iter
      (fun ident -> Caml_bindings.add_empty_frametable merged ident)
      secondary_idents;
    Llvm.target_machine_emit_to_file tm merged output_obj LLVMObjectFile
