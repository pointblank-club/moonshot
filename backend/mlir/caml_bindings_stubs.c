#include <caml/alloc.h>
#include <caml/fail.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>
#include <llvm-c/Core.h>
#include <llvm-c/Error.h>
#include <llvm-c/Support.h>
#include <llvm-c/TargetMachine.h>
#include <llvm-c/Transforms/PassBuilder.h>

extern value mlirContextRegisterOCamlDialect(value v_ctx_ptr);

CAMLprim value caml_mlirContextRegisterOCamlDialect(value v_ctx_ptr) {
  CAMLparam1(v_ctx_ptr);
  CAMLreturn(mlirContextRegisterOCamlDialect(v_ctx_ptr));
}

/* The MLIR LLVM dialect cannot express the fork's OCaml calling conventions,
   so the lowering emits GHC (10) and HiPE (11) in their place. Its tail calls
   are only marked [tail], as a [musttail] call must match the caller's
   prototype in every other convention: they are guaranteed here. */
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
            LLVMSetTailCallKind(insn, LLVMTailCallKindMustTail);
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

CAMLprim value caml_mlir_run_llvm_passes(value v_module, value v_machine,
                                         value v_passes) {
  CAMLparam3(v_module, v_machine, v_passes);
  reserve_call_frames();
  LLVMPassBuilderOptionsRef options = LLVMCreatePassBuilderOptions();
  LLVMErrorRef err =
      LLVMRunPasses((LLVMModuleRef)Nativeint_val(v_module),
                    String_val(v_passes),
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
