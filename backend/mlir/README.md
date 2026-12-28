# MLIR Backend

## Building

This project requires MLIR and LLVM built from https://github.com/pointblank-club/llvm-project/tree/ocaml-cc.

Build llvm-project as per the llvm [Getting Started](https://llvm.org/docs/GettingStarted.html#getting-the-source-code-and-building-llvm) guide.

Building the moonshot compiler requires the following steps:

```bash
git clone https://github.com/pointblank-club/moonshot
git submodule update --init --recursive

# opam switch
opam switch create . 5.4.1

autoconf

# If using a custom LLVM/MLIR build:
# ./configure --prefix=/path/to/install/dir --with-llvm-prefix=/path/to/llvm/build

make install
```

For building just the compiler,
```bash
make boot-compiler
```

## Testing

To run mlir specific tests, run
```bash
make runtest-mlirize
```

To promote tests, run
```bash
make runtest-mlirize PROMOTE=1
```

Use bear for clangd support in `backend/mlir/lowering`.

## Testing a Single Stdlib Module with `-O3` (LTO)

To test a stdlib module (e.g. `stdlib/array.ml`) compiled with the MLIR
backend without replacing `stdlib.cmxa`, copy it under a distinct module name
so it does not conflict with `Stdlib__Array` at link time:

```bash
cp stdlib/array.ml /tmp/mlir_array.ml
cp stdlib/array.mli /tmp/mlir_array.mli

# Compile the interface
_build/_bootinstall/bin/ocamlopt \
  -nostdlib -I _build/runtime_stdlib_install/lib/ocaml_runtime_stdlib \
  -I /tmp -nopervasives -open Stdlib -no-alias-deps -w -49 \
  -c /tmp/mlir_array.mli

# Compile the implementation to LLVM bitcode (.bc)
_build/_bootinstall/bin/ocamlopt \
  -mlir-backend -O3 \
  -nostdlib -I _build/runtime_stdlib_install/lib/ocaml_runtime_stdlib \
  -I /tmp -nopervasives -open Stdlib -no-alias-deps -w -49 \
  -c /tmp/mlir_array.ml

# Link a test program referencing mlir_array instead of Array
_build/_bootinstall/bin/ocamlopt \
  -I /tmp -O3 -mlir-backend \
  /tmp/mlir_array.cmx /tmp/test_mlir_array.ml -o /tmp/test_mlir_array.exe
```

Note: avoid leaving a compiled `/tmp/stdlib__Array.cmx` around in your working
directory, or `ocamlopt` will pick it up and report inconsistent assumptions
against `stdlib.cmxa`.
