open Helpers

let%expect_test "constants" =
  let t =
    test_compile ~name:"constants"
      ~code:{|
    let x = 42
    let s = "hello"
    |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Constants {
      ocaml.module_block "camlConstants"(2), "camlConstants__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 42 : !ocaml.int loc(#loc1)
        %1 = ocaml.global "camlConstants" : !ocaml.value loc(#loc2)
        %2 = ocaml.block_set %1[0] = %0 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc2)
        %3 = ocaml.constant "hello" : !ocaml.string loc(#loc3)
        %4 = ocaml.global "camlConstants" : !ocaml.value loc(#loc4)
        %5 = ocaml.block_set %4[1] = %3 {initialize} : !ocaml.value, !ocaml.string -> !ocaml.unit loc(#loc4)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("constants.ml":2:13)
    #loc2 = loc("constants.ml":2:5)
    #loc3 = loc("constants.ml":3:13)
    #loc4 = loc("constants.ml":3:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlConstants__mlir_block(dense<[2816, 1, 1]> : tensor<3xi64>) {addr_space = 0 : i32} : !llvm.array<3 x i64>
      llvm.mlir.alias external @camlConstants : i64 {
        %0 = llvm.mlir.addressof @camlConstants__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlConstants__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlConstants : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func @camlConstants__entry() -> i64 {
        %0 = llvm.mlir.constant(85 : i64) : i64
        %1 = llvm.mlir.addressof @camlConstants : !llvm.ptr
        %2 = llvm.getelementptr %1[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %0, %2 : i64, !llvm.ptr
        %3 = llvm.mlir.constant(1 : i64) : i64
        %4 = llvm.mlir.addressof @camlConstants.1 : !llvm.ptr
        %5 = llvm.getelementptr %4[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.mlir.addressof @camlConstants : !llvm.ptr
        %7 = llvm.getelementptr %6[1] : (!llvm.ptr) -> !llvm.ptr, i64
        %8 = llvm.ptrtoint %5 : !llvm.ptr to i64
        llvm.call @caml_initialize(%7, %8) : (!llvm.ptr, i64) -> ()
        %9 = llvm.mlir.constant(1 : i64) : i64
        %10 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %10 : i64
      }
      llvm.mlir.global external constant @camlConstants.1("\FC\07\00\00\00\00\00\00hello\00\00\02") {addr_space = 0 : i32}
      llvm.func @caml_initialize(!llvm.ptr, i64)
      llvm.mlir.global external @camlConstants__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlConstants__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlConstants__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlConstants__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'constants.ml'
    source_filename = "constants.ml"

    @camlConstants__mlir_block = global [3 x i64] [i64 2816, i64 1, i64 1]
    @camlConstants__gc_roots = global [2 x ptr] [ptr @camlConstants, ptr null]
    @camlConstants.1 = constant [16 x i8] c"\FC\07\00\00\00\00\00\00hello\00\00\02"
    @camlConstants__data_begin = global i64 0
    @camlConstants__data_end = global i64 0
    @camlConstants__code_begin = global i64 0
    @camlConstants__code_end = global i64 0

    @camlConstants = alias i64, getelementptr inbounds nuw (i8, ptr @camlConstants__mlir_block, i64 8)

    define i64 @camlConstants__entry() {
      store i64 85, ptr @camlConstants, align 4
      call void @caml_initialize(ptr getelementptr (i8, ptr @camlConstants, i64 8), i64 ptrtoint (ptr getelementptr inbounds nuw (i8, ptr @camlConstants.1, i64 8) to i64))
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "unit_constant" =
  let t = test_compile ~name:"unit_constant" ~code:{|
    let u = ()
    |} in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Unit_constant {
      ocaml.module_block "camlUnit_constant"(1), "camlUnit_constant__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant unit : !ocaml.unit loc(#loc1)
        %1 = ocaml.global "camlUnit_constant" : !ocaml.value loc(#loc2)
        %2 = ocaml.block_set %1[0] = %0 {initialize} : !ocaml.value, !ocaml.unit -> !ocaml.unit loc(#loc2)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("unit_constant.ml":2:13)
    #loc2 = loc("unit_constant.ml":2:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlUnit_constant__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlUnit_constant : i64 {
        %0 = llvm.mlir.addressof @camlUnit_constant__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlUnit_constant__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlUnit_constant : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func @camlUnit_constant__entry() -> i64 {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.mlir.addressof @camlUnit_constant : !llvm.ptr
        %2 = llvm.getelementptr %1[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %0, %2 : i64, !llvm.ptr
        %3 = llvm.mlir.constant(1 : i64) : i64
        %4 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %4 : i64
      }
      llvm.mlir.global external @camlUnit_constant__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlUnit_constant__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlUnit_constant__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlUnit_constant__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'unit_constant.ml'
    source_filename = "unit_constant.ml"

    @camlUnit_constant__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlUnit_constant__gc_roots = global [2 x ptr] [ptr @camlUnit_constant, ptr null]
    @camlUnit_constant__data_begin = global i64 0
    @camlUnit_constant__data_end = global i64 0
    @camlUnit_constant__code_begin = global i64 0
    @camlUnit_constant__code_end = global i64 0

    @camlUnit_constant = alias i64, getelementptr inbounds nuw (i8, ptr @camlUnit_constant__mlir_block, i64 8)

    define i64 @camlUnit_constant__entry() {
      store i64 1, ptr @camlUnit_constant, align 4
      ret i64 1
    }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]
