#include <caml/mlvalues.h>
#include <stdio.h>
#include <stdlib.h>

CAMLprim value print_int(value v) {
  printf("%ld\n", (long)Int_val(v));
  fflush(stdout);
  return Val_unit;
}

CAMLprim value print_str(value s) {
  printf("%s\n", String_val(s));
  fflush(stdout);
  return Val_unit;
}

CAMLprim value print_float(value v) {
  printf("%g\n", Double_val(v));
  fflush(stdout);
  return Val_unit;
}
