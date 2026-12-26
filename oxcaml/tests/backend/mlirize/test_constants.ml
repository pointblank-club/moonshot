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
      llvm.func cc_10 @camlConstants__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.constant(85 : i64) : i64
        %5 = llvm.mlir.addressof @camlConstants : !llvm.ptr
        %6 = llvm.addrspacecast %5 : !llvm.ptr to !llvm.ptr<1>
        %7 = llvm.getelementptr %6[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %4, %7 : i64, !llvm.ptr<1>
        %8 = llvm.mlir.constant(1 : i64) : i64
        %9 = llvm.mlir.addressof @camlConstants.1 : !llvm.ptr
        %10 = llvm.getelementptr %9[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %11 = llvm.addrspacecast %10 : !llvm.ptr to !llvm.ptr<1>
        %12 = llvm.mlir.addressof @camlConstants : !llvm.ptr
        %13 = llvm.addrspacecast %12 : !llvm.ptr to !llvm.ptr<1>
        %14 = llvm.getelementptr %13[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %15 = llvm.mlir.addressof @caml_initialize : !llvm.ptr
        %16 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %17 = llvm.load %1 : !llvm.ptr -> i64
        %18 = llvm.load %3 : !llvm.ptr -> i64
        %19 = llvm.mlir.constant(0 : i64) : i64
        %20 = llvm.call cc_11 %16(%18, %17, %15, %19, %14, %11) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %21 = llvm.extractvalue %20[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %21, %3 : i64, !llvm.ptr
        %22 = llvm.extractvalue %20[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %22, %1 : i64, !llvm.ptr
        %23 = llvm.extractvalue %20[2] : !llvm.struct<(i64, i64, i64)>
        %24 = llvm.mlir.constant(1 : i64) : i64
        %25 = llvm.mlir.constant(1 : i64) : i64
        %26 = llvm.load %1 : !llvm.ptr -> i64
        %27 = llvm.load %3 : !llvm.ptr -> i64
        %28 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %29 = llvm.insertvalue %27, %28[0] : !llvm.struct<(i64, i64, i64)>
        %30 = llvm.insertvalue %26, %29[1] : !llvm.struct<(i64, i64, i64)>
        %31 = llvm.insertvalue %25, %30[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %31 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlConstants.1("\FC\07\00\00\00\00\00\00hello\00\00\02") {addr_space = 0 : i32}
      llvm.func @caml_initialize()
      llvm.func @caml_c_call()
      llvm.mlir.global external @camlConstants__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlConstants__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlConstants__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlConstants__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Constants'
    source_filename = "constants.ml"

    @camlConstants__mlir_block = global [3 x i64] [i64 2816, i64 1, i64 1]
    @camlConstants__gc_roots = global [2 x ptr] [ptr @camlConstants, ptr null]
    @camlConstants.1 = constant [16 x i8] c"\FC\07\00\00\00\00\00\00hello\00\00\02"
    @camlConstants__data_begin = global i64 0
    @camlConstants__data_end = global i64 0
    @camlConstants__code_begin = global i64 0
    @camlConstants__code_end = global i64 0

    @camlConstants = alias i64, getelementptr inbounds nuw (i8, ptr @camlConstants__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlConstants__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      store i64 85, ptr addrspace(1) addrspacecast (ptr @camlConstants to ptr addrspace(1)), align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %6, i64 %5, ptr @caml_initialize, i64 0, ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlConstants to ptr addrspace(1)), i64 8), ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlConstants.1, i64 8) to ptr addrspace(1)))
      %8 = extractvalue { i64, i64, i64 } %7, 0
      store i64 %8, ptr %4, align 4
      %9 = extractvalue { i64, i64, i64 } %7, 1
      store i64 %9, ptr %3, align 4
      %10 = extractvalue { i64, i64, i64 } %7, 2
      %11 = load i64, ptr %3, align 4
      %12 = load i64, ptr %4, align 4
      %13 = insertvalue { i64, i64, i64 } undef, i64 %12, 0
      %14 = insertvalue { i64, i64, i64 } %13, i64 %11, 1
      %15 = insertvalue { i64, i64, i64 } %14, i64 1, 2
      ret { i64, i64, i64 } %15
    }

    declare void @caml_initialize()

    declare void @caml_c_call()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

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
      llvm.func cc_10 @camlUnit_constant__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.constant(1 : i64) : i64
        %5 = llvm.mlir.addressof @camlUnit_constant : !llvm.ptr
        %6 = llvm.addrspacecast %5 : !llvm.ptr to !llvm.ptr<1>
        %7 = llvm.getelementptr %6[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %4, %7 : i64, !llvm.ptr<1>
        %8 = llvm.mlir.constant(1 : i64) : i64
        %9 = llvm.mlir.constant(1 : i64) : i64
        %10 = llvm.load %1 : !llvm.ptr -> i64
        %11 = llvm.load %3 : !llvm.ptr -> i64
        %12 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %13 = llvm.insertvalue %11, %12[0] : !llvm.struct<(i64, i64, i64)>
        %14 = llvm.insertvalue %10, %13[1] : !llvm.struct<(i64, i64, i64)>
        %15 = llvm.insertvalue %9, %14[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %15 : !llvm.struct<(i64, i64, i64)>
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
    ; ModuleID = 'Unit_constant'
    source_filename = "unit_constant.ml"

    @camlUnit_constant__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlUnit_constant__gc_roots = global [2 x ptr] [ptr @camlUnit_constant, ptr null]
    @camlUnit_constant__data_begin = global i64 0
    @camlUnit_constant__data_end = global i64 0
    @camlUnit_constant__code_begin = global i64 0
    @camlUnit_constant__code_end = global i64 0

    @camlUnit_constant = alias i64, getelementptr inbounds nuw (i8, ptr @camlUnit_constant__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlUnit_constant__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      store i64 1, ptr addrspace(1) addrspacecast (ptr @camlUnit_constant to ptr addrspace(1)), align 4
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
