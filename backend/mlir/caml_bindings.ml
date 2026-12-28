external register_ocaml_dialect : nativeint -> unit
  = "caml_mlirContextRegisterOCamlDialect"

external remap_ocaml_calling_conventions :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref -> unit
  = "caml_mlir_remap_ocaml_calling_conventions"

external extract_gc_results_early :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref -> unit
  = "caml_mlir_extract_gc_results_early"

external run_llvm_passes :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref ->
  Omlir_bindings.Llvmir_extra.l_l_v_m_target_machine_ref ->
  string ->
  int option ->
  unit = "caml_mlir_run_llvm_passes"

external write_bitcode_to_file :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref -> string -> unit
  = "caml_mlir_write_bitcode_to_file"

external load_bitcode :
  Omlir_bindings.Llvmir.l_l_v_m_context_ref ->
  string ->
  Omlir_bindings.Llvmir.l_l_v_m_module_ref = "caml_mlir_load_bitcode"

external link_modules :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref ->
  Omlir_bindings.Llvmir.l_l_v_m_module_ref ->
  unit = "caml_mlir_link_modules"

external add_empty_frametable :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref -> string -> unit
  = "caml_mlir_add_empty_frametable"
