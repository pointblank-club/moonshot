open Helpers

let%expect_test "empty module" =
  let t = test_compile ~name:"empty" ~code:{||} in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Empty {
      ocaml.module_block "camlEmpty"(0), "camlEmpty__mlir_private"(0) loc(#loc)
      ocaml.entry {
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlEmpty__mlir_block(dense<768> : tensor<1xi64>) {addr_space = 0 : i32} : !llvm.array<1 x i64>
      llvm.mlir.alias external @camlEmpty : i64 {
        %0 = llvm.mlir.addressof @camlEmpty__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlEmpty__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlEmpty : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func @camlEmpty__entry() -> i64 {
        %0 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %0 : i64
      }
      llvm.mlir.global external @camlEmpty__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlEmpty__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlEmpty__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlEmpty__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'empty.ml'
    source_filename = "empty.ml"

    @camlEmpty__mlir_block = global [1 x i64] [i64 768]
    @camlEmpty__gc_roots = global [2 x ptr] [ptr @camlEmpty, ptr null]
    @camlEmpty__data_begin = global i64 0
    @camlEmpty__data_end = global i64 0
    @camlEmpty__code_begin = global i64 0
    @camlEmpty__code_end = global i64 0

    @camlEmpty = alias i64, getelementptr inbounds nuw (i8, ptr @camlEmpty__mlir_block, i64 8)

    define i64 @camlEmpty__entry() {
      ret i64 1
    }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]
