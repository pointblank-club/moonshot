#include <caml/memory.h>
#include <caml/mlvalues.h>

extern value mlirContextRegisterOCamlDialect(value v_ctx_ptr);

CAMLprim value caml_mlirContextRegisterOCamlDialect(value v_ctx_ptr) {
  CAMLparam1(v_ctx_ptr);
  CAMLreturn(mlirContextRegisterOCamlDialect(v_ctx_ptr));
}
