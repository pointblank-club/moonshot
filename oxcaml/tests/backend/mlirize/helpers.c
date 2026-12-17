#include <caml/mlvalues.h>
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

/* Stand-ins for the runtime's write barriers: without the runtime there is no
   minor heap to remember stores into. */
void caml_initialize(value *fp, value v) { *fp = v; }

void caml_modify(value *fp, value v) { *fp = v; }

/* The runtime's checked array accesses, only reached out of bounds. */
value caml_array_get(value array, value index) {
  fprintf(stderr, "index out of bounds\n");
  exit(2);
}

value caml_array_set(value array, value index, value v) {
  fprintf(stderr, "index out of bounds\n");
  exit(2);
}
