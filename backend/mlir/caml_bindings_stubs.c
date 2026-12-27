#include <caml/alloc.h>
#include <caml/fail.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <llvm-c/BitReader.h>
#include <llvm-c/BitWriter.h>
#include <llvm-c/Core.h>
#include <llvm-c/Error.h>
#include <llvm-c/Linker.h>
#include <llvm-c/Support.h>
#include <llvm-c/TargetMachine.h>
#include <llvm-c/Transforms/PassBuilder.h>

extern value mlirContextRegisterOCamlDialect(value v_ctx_ptr);

CAMLprim value caml_mlirContextRegisterOCamlDialect(value v_ctx_ptr) {
  CAMLparam1(v_ctx_ptr);
  CAMLreturn(mlirContextRegisterOCamlDialect(v_ctx_ptr));
}

/* The MLIR LLVM dialect cannot express the fork's OCaml calling conventions,
   so the lowering emits GHC (10) and HiPE (11) in their place. */
enum { GHC_CC = 10, HIPE_CC = 11, OCAML_CC = 128, OCAML_C_CALL_CC = 129 };

static unsigned remap_cc(unsigned cc) {
  switch (cc) {
  case GHC_CC:
    return OCAML_CC;
  case HIPE_CC:
    return OCAML_C_CALL_CC;
  default:
    return cc;
  }
}

/* The lowering marks its tail calls between OCaml functions [tail]: a
   [musttail] call must match the caller's prototype in the GHC convention,
   not in the OCaml one. Once the convention is OCaml, such a call, which the
   lowering always follows with the return of its result, is guaranteed. */
static void guarantee_tail_call(LLVMValueRef call) {
  LLVMValueRef next = LLVMGetNextInstruction(call);
  if (next == NULL || LLVMGetInstructionOpcode(next) != LLVMRet ||
      LLVMGetNumOperands(next) != 1 || LLVMGetOperand(next, 0) != call)
    caml_failwith("MLIR backend: tail call not followed by its return");
  LLVMSetTailCallKind(call, LLVMTailCallKindMustTail);
}

CAMLprim value caml_mlir_remap_ocaml_calling_conventions(value v_module) {
  CAMLparam1(v_module);
  LLVMModuleRef module = (LLVMModuleRef)Nativeint_val(v_module);
  for (LLVMValueRef fn = LLVMGetFirstFunction(module); fn != NULL;
       fn = LLVMGetNextFunction(fn)) {
    LLVMSetFunctionCallConv(fn, remap_cc(LLVMGetFunctionCallConv(fn)));
    for (LLVMBasicBlockRef bb = LLVMGetFirstBasicBlock(fn); bb != NULL;
         bb = LLVMGetNextBasicBlock(bb)) {
      for (LLVMValueRef insn = LLVMGetFirstInstruction(bb); insn != NULL;
           insn = LLVMGetNextInstruction(insn)) {
        if (LLVMIsACallInst(insn)) {
          unsigned cc = LLVMGetInstructionCallConv(insn);
          LLVMSetInstructionCallConv(insn, remap_cc(cc));
          if (cc == GHC_CC && LLVMGetTailCallKind(insn) == LLVMTailCallKindTail)
            guarantee_tail_call(insn);
        }
      }
    }
  }
  CAMLreturn(Val_unit);
}

/* The runtime finds the frame of a caller from the frame size recorded at each
   return address, so the stack pointer must not move around calls: arguments
   passed on the stack are stored in the frame, never pushed. */
static void reserve_call_frames(void) {
  static int reserved = 0;
  if (!reserved) {
    const char *argv[] = {"ocamlopt", "-no-x86-call-frame-opt"};
    LLVMParseCommandLineOptions(2, argv, NULL);
    reserved = 1;
  }
}

static int contains_gc_pointer(LLVMTypeRef ty) {
  switch (LLVMGetTypeKind(ty)) {
  case LLVMPointerTypeKind:
    return LLVMGetPointerAddressSpace(ty) == 1;
  case LLVMStructTypeKind:
    for (unsigned i = 0; i < LLVMCountStructElementTypes(ty); i++)
      if (contains_gc_pointer(LLVMStructGetTypeAtIndex(ty, i)))
        return 1;
    return 0;
  default:
    return 0;
  }
}

/* RewriteStatepointsForGC relocates GC pointers held in SSA values of pointer
   type only, not inside aggregates. OCaml calls return their results in an
   aggregate, and optimisations may sink the extractvalue that reads a pointer
   out of it past later safepoints, where a moving GC would leave it stale.
   Every such extractvalue is moved back right after its call. */
CAMLprim value caml_mlir_extract_gc_results_early(value v_module) {
  CAMLparam1(v_module);
  LLVMModuleRef module = (LLVMModuleRef)Nativeint_val(v_module);
  LLVMBuilderRef builder =
      LLVMCreateBuilderInContext(LLVMGetModuleContext(module));
  for (LLVMValueRef fn = LLVMGetFirstFunction(module); fn != NULL;
       fn = LLVMGetNextFunction(fn))
    for (LLVMBasicBlockRef bb = LLVMGetFirstBasicBlock(fn); bb != NULL;
         bb = LLVMGetNextBasicBlock(bb))
      for (LLVMValueRef insn = LLVMGetFirstInstruction(bb); insn != NULL;
           insn = LLVMGetNextInstruction(insn)) {
        if (!LLVMIsACallInst(insn) || !contains_gc_pointer(LLVMTypeOf(insn)))
          continue;
        LLVMValueRef next = LLVMGetNextInstruction(insn);
        LLVMUseRef use = LLVMGetFirstUse(insn);
        while (use != NULL) {
          LLVMValueRef user = LLVMGetUser(use);
          use = LLVMGetNextUse(use);
          if (LLVMIsAExtractValueInst(user) && user != next) {
            LLVMPositionBuilderBefore(builder, next);
            LLVMInstructionRemoveFromParent(user);
            LLVMInsertIntoBuilder(builder, user);
          }
        }
      }
  LLVMDisposeBuilder(builder);
  CAMLreturn(Val_unit);
}

CAMLprim value caml_mlir_run_llvm_passes(value v_module, value v_machine,
                                         value v_passes,
                                         value v_inline_threshold) {
  CAMLparam4(v_module, v_machine, v_passes, v_inline_threshold);
  reserve_call_frames();
  LLVMPassBuilderOptionsRef options = LLVMCreatePassBuilderOptions();
  if (Is_block(v_inline_threshold))
    LLVMPassBuilderOptionsSetInlinerThreshold(
        options, Int_val(Field(v_inline_threshold, 0)));
  LLVMErrorRef err = LLVMRunPasses(
      (LLVMModuleRef)Nativeint_val(v_module), String_val(v_passes),
      (LLVMTargetMachineRef)Nativeint_val(v_machine), options);
  LLVMDisposePassBuilderOptions(options);
  if (err != NULL) {
    char *msg = LLVMGetErrorMessage(err);
    value v_msg = caml_copy_string(msg);
    LLVMDisposeErrorMessage(msg);
    caml_failwith_value(v_msg);
  }
  CAMLreturn(Val_unit);
}

CAMLprim value caml_mlir_write_bitcode_to_file(value v_module,
                                               value v_filename) {
  CAMLparam2(v_module, v_filename);
  if (LLVMWriteBitcodeToFile((LLVMModuleRef)Nativeint_val(v_module),
                             String_val(v_filename)) != 0)
    caml_failwith("MLIR backend: failed to write bitcode file");
  CAMLreturn(Val_unit);
}

CAMLprim value caml_mlir_load_bitcode(value v_ctx, value v_filename) {
  CAMLparam2(v_ctx, v_filename);
  LLVMMemoryBufferRef buf = NULL;
  char *err = NULL;
  if (LLVMCreateMemoryBufferWithContentsOfFile(String_val(v_filename), &buf,
                                               &err) != 0) {
    value v_msg = caml_copy_string(err ? err : "failed to read bitcode file");
    if (err)
      LLVMDisposeMessage(err);
    caml_failwith_value(v_msg);
  }
  LLVMModuleRef mod = NULL;
  LLVMBool failed =
      LLVMParseBitcodeInContext2((LLVMContextRef)Nativeint_val(v_ctx), buf,
                                 &mod);
  LLVMDisposeMemoryBuffer(buf);
  if (failed)
    caml_failwith("MLIR backend: failed to parse bitcode file");
  CAMLreturn(caml_copy_nativeint((intptr_t)mod));
}

CAMLprim value caml_mlir_link_modules(value v_dest, value v_src) {
  CAMLparam2(v_dest, v_src);
  if (LLVMLinkModules2((LLVMModuleRef)Nativeint_val(v_dest),
                       (LLVMModuleRef)Nativeint_val(v_src)) != 0)
    caml_failwith("MLIR backend: failed to link LLVM bitcode modules");
  CAMLreturn(Val_unit);
}

CAMLprim value caml_mlir_add_empty_frametable(value v_module, value v_ident) {
  CAMLparam2(v_module, v_ident);
  LLVMModuleRef mod = (LLVMModuleRef)Nativeint_val(v_module);
  LLVMContextRef ctx = LLVMGetModuleContext(mod);
  const char *ident = String_val(v_ident);
  size_t sym_len = strlen("caml") + strlen(ident) + strlen("__frametable") + 1;
  char *sym = malloc(sym_len);
  snprintf(sym, sym_len, "caml%s__frametable", ident);
  if (LLVMGetNamedGlobal(mod, sym) == NULL) {
    LLVMTypeRef i64 = LLVMInt64TypeInContext(ctx);
    LLVMValueRef g = LLVMAddGlobal(mod, i64, sym);
    LLVMSetInitializer(g, LLVMConstInt(i64, 0, 0));
  }
  free(sym);
  CAMLreturn(Val_unit);
}
