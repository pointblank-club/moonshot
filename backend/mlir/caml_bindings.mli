val register_ocaml_dialect : nativeint -> unit

(** Turns the stand-in calling conventions of the lowering into the fork's OCaml
    conventions (cc 128 and cc 129). *)
val remap_ocaml_calling_conventions :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref -> unit

(** Moves the extraction of GC pointers from call results right after the calls,
    so that rewriting statepoints relocates them. *)
val extract_gc_results_early : Omlir_bindings.Llvmir.l_l_v_m_module_ref -> unit

(** Runs a new-pass-manager pipeline; raises [Failure] on error. *)
val run_llvm_passes :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref ->
  Omlir_bindings.Llvmir_extra.l_l_v_m_target_machine_ref ->
  string ->
  int option ->
  unit

(** Writes the LLVM module as bitcode to the given file; raises [Failure] on
    error. *)
val write_bitcode_to_file :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref -> string -> unit

(** Reads an LLVM bitcode file into [ctx]; raises [Failure] on error. *)
val load_bitcode :
  Omlir_bindings.Llvmir.l_l_v_m_context_ref ->
  string ->
  Omlir_bindings.Llvmir.l_l_v_m_module_ref

(** Links [src] into [dest] (consuming [src]); raises [Failure] on error. *)
val link_modules :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref ->
  Omlir_bindings.Llvmir.l_l_v_m_module_ref ->
  unit

(** Defines an empty [caml<ident>__frametable] global if not already present. *)
val add_empty_frametable :
  Omlir_bindings.Llvmir.l_l_v_m_module_ref -> string -> unit
