#include <assert.h>
#include <caml/custom.h>
#include <caml/mlvalues.h>
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>

CAMLprim value print_int(value v) {
  printf("%ld\n", (long)Int_val(v));
  return Val_unit;
}

CAMLprim value print_str(value s) {
  printf("%s\n", String_val(s));
  return Val_unit;
}

CAMLprim value print_float(value v) {
  printf("%g\n", Double_val(v));
  return Val_unit;
}

/* The run harness links these stand-ins for the runtime's custom operations. */
const struct custom_operations caml_int32_ops = {.identifier = "_i"};
const struct custom_operations caml_int64_ops = {.identifier = "_j"};
const struct custom_operations caml_nativeint_ops = {.identifier = "_n"};

CAMLprim value print_char_code(value v) {
  assert(Is_long(v));
  printf("%ld\n", (long)Int_val(v));
  return Val_unit;
}

CAMLprim value print_int32(value v) {
  assert(Is_block(v) && Tag_val(v) == Custom_tag && Wosize_val(v) == 2);
  assert(Custom_ops_val(v) == &caml_int32_ops);
  printf("%" PRId32 "\n", Int32_val(v));
  return Val_unit;
}

CAMLprim value print_int64(value v) {
  assert(Is_block(v) && Tag_val(v) == Custom_tag && Wosize_val(v) == 2);
  assert(Custom_ops_val(v) == &caml_int64_ops);
  printf("%" PRId64 "\n", Int64_val(v));
  return Val_unit;
}

CAMLprim value print_nativeint(value v) {
  assert(Is_block(v) && Tag_val(v) == Custom_tag && Wosize_val(v) == 2);
  assert(Custom_ops_val(v) == &caml_nativeint_ops);
  printf("%" PRIdPTR "\n", (intptr_t)Nativeint_val(v));
  return Val_unit;
}

value caml_alloc(mlsize_t wosize, tag_t tag) {
  uintnat *block = (uintnat *)malloc((wosize + 1) * sizeof(uintnat));
  *block = ((uintnat)wosize << 10) | tag;
  return (value)(block + 1);
}

/* Minimal stand-in for the runtime's caml_copy_double: the backend reboxes
   float results through it, and the run harness does not link the runtime. */
value caml_copy_double(double d) {
  char *block = malloc(16);
  *((uintnat *)block) = ((uintnat)1 << 10) | 0x300 | 253;
  double *data = (double *)(block + 8);
  *data = d;
  return (value)data;
}

/* Stub for caml_c_call as the runtime is not linked. */
#ifdef __x86_64__
__asm__(".globl caml_c_call\n"
        "caml_c_call:\n"
        "    pushq %rbp\n"
        "    movq %rsp, %rbp\n"
        "    callq *%rax\n"
        "    popq %rbp\n"
        "    retq\n");
#endif

/* Mock domain state and thread-local caml_state pointer for tests */
static caml_domain_state mock_domain_state;
__thread caml_domain_state *caml_state = &mock_domain_state;
