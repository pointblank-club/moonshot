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
      llvm.func cc_10 @camlEmpty__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.constant(1 : i64) : i64
        %5 = llvm.load %1 : !llvm.ptr -> i64
        %6 = llvm.load %3 : !llvm.ptr -> i64
        %7 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %8 = llvm.insertvalue %6, %7[0] : !llvm.struct<(i64, i64, i64)>
        %9 = llvm.insertvalue %5, %8[1] : !llvm.struct<(i64, i64, i64)>
        %10 = llvm.insertvalue %4, %9[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %10 : !llvm.struct<(i64, i64, i64)>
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
    ; ModuleID = 'Empty'
    source_filename = "empty.ml"

    @camlEmpty__mlir_block = global [1 x i64] [i64 768]
    @camlEmpty__gc_roots = global [2 x ptr] [ptr @camlEmpty, ptr null]
    @camlEmpty__data_begin = global i64 0
    @camlEmpty__data_end = global i64 0
    @camlEmpty__code_begin = global i64 0
    @camlEmpty__code_end = global i64 0

    @camlEmpty = alias i64, getelementptr inbounds nuw (i8, ptr @camlEmpty__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlEmpty__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = insertvalue { i64, i64, i64 } undef, i64 %6, 0
      %8 = insertvalue { i64, i64, i64 } %7, i64 %5, 1
      %9 = insertvalue { i64, i64, i64 } %8, i64 1, 2
      ret { i64, i64, i64 } %9
    }

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]
