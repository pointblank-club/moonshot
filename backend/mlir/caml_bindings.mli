val register_ocaml_dialect : nativeint -> unit

(** Turns the stand-in calling conventions of the lowering into the fork's OCaml
    conventions (cc 128 and cc 129). *)
val remap_ocaml_calling_conventions :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref -> unit

(** Runs a new-pass-manager pipeline; raises [Failure] on error. *)
val run_llvm_passes :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref ->
  Omlir_bindings.Llvmir_extra.l_l_v_m_target_machine_ref ->
  string ->
  unit
