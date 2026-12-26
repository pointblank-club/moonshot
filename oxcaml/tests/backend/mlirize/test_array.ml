open Helpers

let%expect_test "int_array_constant" =
  let t =
    test_compile ~name:"int_array_constant"
      ~code:{|
    let arr = [| 1; 2; 3 |]
  |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Int_array_constant {
      ocaml.module_block "camlInt_array_constant"(1), "camlInt_array_constant__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 1 : !ocaml.int loc(#loc1)
        %1 = ocaml.constant 2 : !ocaml.int loc(#loc2)
        %2 = ocaml.constant 3 : !ocaml.int loc(#loc3)
        %3 = ocaml.alloc_array(%0, %1, %2) : (!ocaml.int, !ocaml.int, !ocaml.int) -> !ocaml.array loc(#loc4)
        %4 = ocaml.global "camlInt_array_constant" : !ocaml.value loc(#loc5)
        %5 = ocaml.block_set %4[0] = %3 {initialize} : !ocaml.value, !ocaml.array -> !ocaml.unit loc(#loc5)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("int_array_constant.ml":2:18)
    #loc2 = loc("int_array_constant.ml":2:21)
    #loc3 = loc("int_array_constant.ml":2:24)
    #loc4 = loc("int_array_constant.ml":2:15)
    #loc5 = loc("int_array_constant.ml":2:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlInt_array_constant__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlInt_array_constant : i64 {
        %0 = llvm.mlir.addressof @camlInt_array_constant__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlInt_array_constant__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlInt_array_constant : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func cc_10 @camlInt_array_constant__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example"} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.constant(3 : i64) : i64
        %5 = llvm.mlir.constant(5 : i64) : i64
        %6 = llvm.mlir.constant(7 : i64) : i64
        %7 = llvm.load %1 : !llvm.ptr -> i64
        %8 = llvm.mlir.constant(32 : i64) : i64
        %9 = llvm.sub %7, %8 : i64
        %10 = llvm.load %3 : !llvm.ptr -> i64
        %11 = llvm.inttoptr %10 : i64 to !llvm.ptr
        %12 = llvm.getelementptr %11[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %13 = llvm.load %12 : !llvm.ptr -> i64
        %14 = llvm.icmp "uge" %9, %13 : i64
        llvm.cond_br %14, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        llvm.store %9, %1 : i64, !llvm.ptr
        %15 = llvm.inttoptr %9 : i64 to !llvm.ptr
        %16 = llvm.mlir.constant(3072 : i64) : i64
        llvm.store %16, %15 : i64, !llvm.ptr
        %17 = llvm.mlir.constant(8 : i64) : i64
        %18 = llvm.add %9, %17 : i64
        %19 = llvm.inttoptr %18 : i64 to !llvm.ptr<1>
        llvm.br ^bb3(%19 : !llvm.ptr<1>)
      ^bb2:  // pred: ^bb0
        %20 = llvm.mlir.constant(0 : i32) : i32
        %21 = llvm.mlir.constant(3 : i64) : i64
        %22 = llvm.mlir.addressof @caml_alloc_small : !llvm.ptr
        %23 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %24 = llvm.load %1 : !llvm.ptr -> i64
        %25 = llvm.load %3 : !llvm.ptr -> i64
        %26 = llvm.mlir.constant(0 : i64) : i64
        %27 = llvm.call cc_11 %23(%25, %24, %22, %26, %21, %20) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i32) -> !llvm.struct<(i64, i64, ptr<1>)>
        %28 = llvm.extractvalue %27[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %28, %3 : i64, !llvm.ptr
        %29 = llvm.extractvalue %27[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %29, %1 : i64, !llvm.ptr
        %30 = llvm.extractvalue %27[2] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.br ^bb3(%30 : !llvm.ptr<1>)
      ^bb3(%31: !llvm.ptr<1>):  // 2 preds: ^bb1, ^bb2
        %32 = llvm.getelementptr %31[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %4, %32 : i64, !llvm.ptr<1>
        %33 = llvm.getelementptr %31[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %5, %33 : i64, !llvm.ptr<1>
        %34 = llvm.getelementptr %31[2] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %6, %34 : i64, !llvm.ptr<1>
        %35 = llvm.mlir.addressof @camlInt_array_constant : !llvm.ptr
        %36 = llvm.addrspacecast %35 : !llvm.ptr to !llvm.ptr<1>
        %37 = llvm.getelementptr %36[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %38 = llvm.mlir.addressof @caml_initialize : !llvm.ptr
        %39 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %40 = llvm.load %1 : !llvm.ptr -> i64
        %41 = llvm.load %3 : !llvm.ptr -> i64
        %42 = llvm.mlir.constant(0 : i64) : i64
        %43 = llvm.call cc_11 %39(%41, %40, %38, %42, %37, %31) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %44 = llvm.extractvalue %43[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %44, %3 : i64, !llvm.ptr
        %45 = llvm.extractvalue %43[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %45, %1 : i64, !llvm.ptr
        %46 = llvm.extractvalue %43[2] : !llvm.struct<(i64, i64, i64)>
        %47 = llvm.mlir.constant(1 : i64) : i64
        %48 = llvm.mlir.constant(1 : i64) : i64
        %49 = llvm.load %1 : !llvm.ptr -> i64
        %50 = llvm.load %3 : !llvm.ptr -> i64
        %51 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %52 = llvm.insertvalue %50, %51[0] : !llvm.struct<(i64, i64, i64)>
        %53 = llvm.insertvalue %49, %52[1] : !llvm.struct<(i64, i64, i64)>
        %54 = llvm.insertvalue %48, %53[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %54 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @caml_alloc_small()
      llvm.func @caml_c_call()
      llvm.func @caml_initialize()
      llvm.mlir.global external @camlInt_array_constant__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlInt_array_constant__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlInt_array_constant__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlInt_array_constant__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Int_array_constant'
    source_filename = "int_array_constant.ml"

    @camlInt_array_constant__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlInt_array_constant__gc_roots = global [2 x ptr] [ptr @camlInt_array_constant, ptr null]
    @camlInt_array_constant__data_begin = global i64 0
    @camlInt_array_constant__data_end = global i64 0
    @camlInt_array_constant__code_begin = global i64 0
    @camlInt_array_constant__code_end = global i64 0

    @camlInt_array_constant = alias i64, getelementptr inbounds nuw (i8, ptr @camlInt_array_constant__mlir_block, i64 8)

    define ocamlcc { i64, i64, i64 } @camlInt_array_constant__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = sub i64 %5, 32
      %7 = load i64, ptr %4, align 4
      %8 = inttoptr i64 %7 to ptr
      %9 = getelementptr i8, ptr %8, i32 0
      %10 = load i64, ptr %9, align 4
      %11 = icmp uge i64 %6, %10
      br i1 %11, label %12, label %16

    12:                                               ; preds = %2
      store i64 %6, ptr %3, align 4
      %13 = inttoptr i64 %6 to ptr
      store i64 3072, ptr %13, align 4
      %14 = add i64 %6, 8
      %15 = inttoptr i64 %14 to ptr addrspace(1)
      br label %23

    16:                                               ; preds = %2
      %17 = load i64, ptr %3, align 4
      %18 = load i64, ptr %4, align 4
      %19 = call cc129 { i64, i64, ptr addrspace(1) } @caml_c_call(i64 %18, i64 %17, ptr @caml_alloc_small, i64 0, i64 3, i32 0)
      %20 = extractvalue { i64, i64, ptr addrspace(1) } %19, 0
      store i64 %20, ptr %4, align 4
      %21 = extractvalue { i64, i64, ptr addrspace(1) } %19, 1
      store i64 %21, ptr %3, align 4
      %22 = extractvalue { i64, i64, ptr addrspace(1) } %19, 2
      br label %23

    23:                                               ; preds = %12, %16
      %24 = phi ptr addrspace(1) [ %22, %16 ], [ %15, %12 ]
      %25 = getelementptr i64, ptr addrspace(1) %24, i32 0
      store i64 3, ptr addrspace(1) %25, align 4
      %26 = getelementptr i64, ptr addrspace(1) %24, i32 1
      store i64 5, ptr addrspace(1) %26, align 4
      %27 = getelementptr i64, ptr addrspace(1) %24, i32 2
      store i64 7, ptr addrspace(1) %27, align 4
      %28 = load i64, ptr %3, align 4
      %29 = load i64, ptr %4, align 4
      %30 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %29, i64 %28, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlInt_array_constant to ptr addrspace(1)), ptr addrspace(1) %24)
      %31 = extractvalue { i64, i64, i64 } %30, 0
      store i64 %31, ptr %4, align 4
      %32 = extractvalue { i64, i64, i64 } %30, 1
      store i64 %32, ptr %3, align 4
      %33 = extractvalue { i64, i64, i64 } %30, 2
      %34 = load i64, ptr %3, align 4
      %35 = load i64, ptr %4, align 4
      %36 = insertvalue { i64, i64, i64 } undef, i64 %35, 0
      %37 = insertvalue { i64, i64, i64 } %36, i64 %34, 1
      %38 = insertvalue { i64, i64, i64 } %37, i64 1, 2
      ret { i64, i64, i64 } %38
    }

    declare void @caml_alloc_small()

    declare void @caml_c_call()

    declare void @caml_initialize()

    attributes #0 = { "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "empty_array_constant" =
  let t =
    test_compile ~name:"empty_array_constant" ~code:{|
    let arr = [||]
  |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Empty_array_constant {
      ocaml.module_block "camlEmpty_array_constant"(1), "camlEmpty_array_constant__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.alloc_array() : () -> !ocaml.array loc(#loc1)
        %1 = ocaml.global "camlEmpty_array_constant" : !ocaml.value loc(#loc2)
        %2 = ocaml.block_set %1[0] = %0 {initialize} : !ocaml.value, !ocaml.array -> !ocaml.unit loc(#loc2)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("empty_array_constant.ml":2:15)
    #loc2 = loc("empty_array_constant.ml":2:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlEmpty_array_constant__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlEmpty_array_constant : i64 {
        %0 = llvm.mlir.addressof @camlEmpty_array_constant__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlEmpty_array_constant__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlEmpty_array_constant : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func cc_10 @camlEmpty_array_constant__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example"} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.load %1 : !llvm.ptr -> i64
        %5 = llvm.mlir.constant(8 : i64) : i64
        %6 = llvm.sub %4, %5 : i64
        %7 = llvm.load %3 : !llvm.ptr -> i64
        %8 = llvm.inttoptr %7 : i64 to !llvm.ptr
        %9 = llvm.getelementptr %8[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %10 = llvm.load %9 : !llvm.ptr -> i64
        %11 = llvm.icmp "uge" %6, %10 : i64
        llvm.cond_br %11, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        llvm.store %6, %1 : i64, !llvm.ptr
        %12 = llvm.inttoptr %6 : i64 to !llvm.ptr
        %13 = llvm.mlir.constant(0 : i64) : i64
        llvm.store %13, %12 : i64, !llvm.ptr
        %14 = llvm.mlir.constant(8 : i64) : i64
        %15 = llvm.add %6, %14 : i64
        %16 = llvm.inttoptr %15 : i64 to !llvm.ptr<1>
        llvm.br ^bb3(%16 : !llvm.ptr<1>)
      ^bb2:  // pred: ^bb0
        %17 = llvm.mlir.constant(0 : i32) : i32
        %18 = llvm.mlir.constant(0 : i64) : i64
        %19 = llvm.mlir.addressof @caml_alloc_small : !llvm.ptr
        %20 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %21 = llvm.load %1 : !llvm.ptr -> i64
        %22 = llvm.load %3 : !llvm.ptr -> i64
        %23 = llvm.mlir.constant(0 : i64) : i64
        %24 = llvm.call cc_11 %20(%22, %21, %19, %23, %18, %17) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i32) -> !llvm.struct<(i64, i64, ptr<1>)>
        %25 = llvm.extractvalue %24[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %25, %3 : i64, !llvm.ptr
        %26 = llvm.extractvalue %24[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %26, %1 : i64, !llvm.ptr
        %27 = llvm.extractvalue %24[2] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.br ^bb3(%27 : !llvm.ptr<1>)
      ^bb3(%28: !llvm.ptr<1>):  // 2 preds: ^bb1, ^bb2
        %29 = llvm.mlir.addressof @camlEmpty_array_constant : !llvm.ptr
        %30 = llvm.addrspacecast %29 : !llvm.ptr to !llvm.ptr<1>
        %31 = llvm.getelementptr %30[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %32 = llvm.mlir.addressof @caml_initialize : !llvm.ptr
        %33 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %34 = llvm.load %1 : !llvm.ptr -> i64
        %35 = llvm.load %3 : !llvm.ptr -> i64
        %36 = llvm.mlir.constant(0 : i64) : i64
        %37 = llvm.call cc_11 %33(%35, %34, %32, %36, %31, %28) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %38 = llvm.extractvalue %37[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %38, %3 : i64, !llvm.ptr
        %39 = llvm.extractvalue %37[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %39, %1 : i64, !llvm.ptr
        %40 = llvm.extractvalue %37[2] : !llvm.struct<(i64, i64, i64)>
        %41 = llvm.mlir.constant(1 : i64) : i64
        %42 = llvm.mlir.constant(1 : i64) : i64
        %43 = llvm.load %1 : !llvm.ptr -> i64
        %44 = llvm.load %3 : !llvm.ptr -> i64
        %45 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %46 = llvm.insertvalue %44, %45[0] : !llvm.struct<(i64, i64, i64)>
        %47 = llvm.insertvalue %43, %46[1] : !llvm.struct<(i64, i64, i64)>
        %48 = llvm.insertvalue %42, %47[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %48 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @caml_alloc_small()
      llvm.func @caml_c_call()
      llvm.func @caml_initialize()
      llvm.mlir.global external @camlEmpty_array_constant__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlEmpty_array_constant__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlEmpty_array_constant__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlEmpty_array_constant__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Empty_array_constant'
    source_filename = "empty_array_constant.ml"

    @camlEmpty_array_constant__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlEmpty_array_constant__gc_roots = global [2 x ptr] [ptr @camlEmpty_array_constant, ptr null]
    @camlEmpty_array_constant__data_begin = global i64 0
    @camlEmpty_array_constant__data_end = global i64 0
    @camlEmpty_array_constant__code_begin = global i64 0
    @camlEmpty_array_constant__code_end = global i64 0

    @camlEmpty_array_constant = alias i64, getelementptr inbounds nuw (i8, ptr @camlEmpty_array_constant__mlir_block, i64 8)

    define ocamlcc { i64, i64, i64 } @camlEmpty_array_constant__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = sub i64 %5, 8
      %7 = load i64, ptr %4, align 4
      %8 = inttoptr i64 %7 to ptr
      %9 = getelementptr i8, ptr %8, i32 0
      %10 = load i64, ptr %9, align 4
      %11 = icmp uge i64 %6, %10
      br i1 %11, label %12, label %16

    12:                                               ; preds = %2
      store i64 %6, ptr %3, align 4
      %13 = inttoptr i64 %6 to ptr
      store i64 0, ptr %13, align 4
      %14 = add i64 %6, 8
      %15 = inttoptr i64 %14 to ptr addrspace(1)
      br label %23

    16:                                               ; preds = %2
      %17 = load i64, ptr %3, align 4
      %18 = load i64, ptr %4, align 4
      %19 = call cc129 { i64, i64, ptr addrspace(1) } @caml_c_call(i64 %18, i64 %17, ptr @caml_alloc_small, i64 0, i64 0, i32 0)
      %20 = extractvalue { i64, i64, ptr addrspace(1) } %19, 0
      store i64 %20, ptr %4, align 4
      %21 = extractvalue { i64, i64, ptr addrspace(1) } %19, 1
      store i64 %21, ptr %3, align 4
      %22 = extractvalue { i64, i64, ptr addrspace(1) } %19, 2
      br label %23

    23:                                               ; preds = %12, %16
      %24 = phi ptr addrspace(1) [ %22, %16 ], [ %15, %12 ]
      %25 = load i64, ptr %3, align 4
      %26 = load i64, ptr %4, align 4
      %27 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %26, i64 %25, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlEmpty_array_constant to ptr addrspace(1)), ptr addrspace(1) %24)
      %28 = extractvalue { i64, i64, i64 } %27, 0
      store i64 %28, ptr %4, align 4
      %29 = extractvalue { i64, i64, i64 } %27, 1
      store i64 %29, ptr %3, align 4
      %30 = extractvalue { i64, i64, i64 } %27, 2
      %31 = load i64, ptr %3, align 4
      %32 = load i64, ptr %4, align 4
      %33 = insertvalue { i64, i64, i64 } undef, i64 %32, 0
      %34 = insertvalue { i64, i64, i64 } %33, i64 %31, 1
      %35 = insertvalue { i64, i64, i64 } %34, i64 1, 2
      ret { i64, i64, i64 } %35
    }

    declare void @caml_alloc_small()

    declare void @caml_c_call()

    declare void @caml_initialize()

    attributes #0 = { "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "array_get_set_length" =
  let t =
    test_compile ~name:"array_get_set_length"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    external array_get : 'a array -> int -> 'a = "%array_safe_get"
    external array_set : 'a array -> int -> 'a -> unit = "%array_safe_set"
    external array_length : 'a array -> int = "%array_length"

    let test () =
      let arr = [| 10; 20 |] in
      let len = array_length arr in
      let v = array_get arr 0 in
      array_set arr 1 (v + len)
  |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc2 = loc("array_get_set_length.ml":8:7)
    ocaml.module @Array_get_set_length {
      ocaml.module_block "camlArray_get_set_length"(1), "camlArray_get_set_length__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlArray_get_set_length__test_8_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlArray_get_set_length" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
      } loc(#loc)
      ocaml.function @test("camlArray_get_set_length__test_8") : (!ocaml.unit) -> !ocaml.unit {
      ^bb0(%arg0: !ocaml.unit loc("array_get_set_length.ml":8:7)):
        %0 = ocaml.constant 10 : !ocaml.int loc(#loc3)
        %1 = ocaml.constant 20 : !ocaml.int loc(#loc4)
        %2 = ocaml.alloc_array(%0, %1) : (!ocaml.int, !ocaml.int) -> !ocaml.array loc(#loc5)
        %3 = ocaml.array_length %2 : !ocaml.array -> !ocaml.int loc(#loc6)
        %4 = ocaml.constant 0 : !ocaml.int loc(#loc7)
        %5 = ocaml.array_length %2 : !ocaml.array -> !ocaml.int loc(#loc8)
        %6 = ocaml.constant 0 : !ocaml.int loc(#loc8)
        %7 = ocaml.cmp "ge" %4, %6 : !ocaml.int -> !ocaml.bool loc(#loc8)
        %8 = ocaml.if_then_else %7 : !ocaml.bool -> !ocaml.bool then {
          %17 = ocaml.cmp "lt" %4, %5 : !ocaml.int -> !ocaml.bool loc(#loc8)
          ocaml.yield %17 : !ocaml.bool loc(#loc8)
        } else {
          %17 = ocaml.constant 0 : !ocaml.bool loc(#loc8)
          ocaml.yield %17 : !ocaml.bool loc(#loc8)
        } loc(#loc8)
        %9 = ocaml.if_then_else %8 : !ocaml.bool -> !ocaml.int then {
          %17 = ocaml.array_get %2[%4] : !ocaml.array, !ocaml.int -> !ocaml.int loc(#loc8)
          ocaml.yield %17 : !ocaml.int loc(#loc8)
        } else {
          %17 = ocaml.extern_call @caml_array_get(%2, %4) : (!ocaml.array, !ocaml.int) -> !ocaml.int loc(#loc8)
          ocaml.yield %17 : !ocaml.int loc(#loc8)
        } loc(#loc8)
        %10 = ocaml.constant 1 : !ocaml.int loc(#loc9)
        %11 = ocaml.binop "+" %9, %3 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc10)
        %12 = ocaml.array_length %2 : !ocaml.array -> !ocaml.int loc(#loc11)
        %13 = ocaml.constant 0 : !ocaml.int loc(#loc11)
        %14 = ocaml.cmp "ge" %10, %13 : !ocaml.int -> !ocaml.bool loc(#loc11)
        %15 = ocaml.if_then_else %14 : !ocaml.bool -> !ocaml.bool then {
          %17 = ocaml.cmp "lt" %10, %12 : !ocaml.int -> !ocaml.bool loc(#loc11)
          ocaml.yield %17 : !ocaml.bool loc(#loc11)
        } else {
          %17 = ocaml.constant 0 : !ocaml.bool loc(#loc11)
          ocaml.yield %17 : !ocaml.bool loc(#loc11)
        } loc(#loc11)
        %16 = ocaml.if_then_else %15 : !ocaml.bool -> !ocaml.unit then {
          %17 = ocaml.array_set %2[%10] = %11 : !ocaml.array, !ocaml.int, !ocaml.int -> !ocaml.unit loc(#loc11)
          ocaml.yield %17 : !ocaml.unit loc(#loc11)
        } else {
          %17 = ocaml.extern_call @caml_array_set(%2, %10, %11) : (!ocaml.array, !ocaml.int, !ocaml.int) -> !ocaml.unit loc(#loc11)
          ocaml.yield %17 : !ocaml.unit loc(#loc11)
        } loc(#loc11)
        ocaml.return %16 : !ocaml.unit loc(#loc2)
      } loc(#loc2)
      ocaml.extern @caml_array_get {target = "caml_array_get"} : (!ocaml.array, !ocaml.int) -> !ocaml.int loc(#loc8)
      ocaml.extern @caml_array_set {target = "caml_array_set"} : (!ocaml.array, !ocaml.int, !ocaml.int) -> !ocaml.unit loc(#loc11)
      ocaml.static_closure "camlArray_get_set_length__test_8_closure" = "camlArray_get_set_length__test_8" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("array_get_set_length.ml":7:5)
    #loc3 = loc("array_get_set_length.ml":8:20)
    #loc4 = loc("array_get_set_length.ml":8:24)
    #loc5 = loc("array_get_set_length.ml":8:17)
    #loc6 = loc("array_get_set_length.ml":9:17)
    #loc7 = loc("array_get_set_length.ml":10:29)
    #loc8 = loc("array_get_set_length.ml":10:15)
    #loc9 = loc("array_get_set_length.ml":11:21)
    #loc10 = loc("array_get_set_length.ml":11:23)
    #loc11 = loc("array_get_set_length.ml":11:7)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlArray_get_set_length__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlArray_get_set_length : i64 {
        %0 = llvm.mlir.addressof @camlArray_get_set_length__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlArray_get_set_length__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlArray_get_set_length : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func cc_10 @camlArray_get_set_length__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example"} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlArray_get_set_length__test_8_closure : !llvm.ptr
        %5 = llvm.addrspacecast %4 : !llvm.ptr to !llvm.ptr<1>
        %6 = llvm.mlir.addressof @camlArray_get_set_length : !llvm.ptr
        %7 = llvm.addrspacecast %6 : !llvm.ptr to !llvm.ptr<1>
        %8 = llvm.getelementptr %7[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %9 = llvm.mlir.addressof @caml_initialize : !llvm.ptr
        %10 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %11 = llvm.load %1 : !llvm.ptr -> i64
        %12 = llvm.load %3 : !llvm.ptr -> i64
        %13 = llvm.mlir.constant(0 : i64) : i64
        %14 = llvm.call cc_11 %10(%12, %11, %9, %13, %8, %5) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %15 = llvm.extractvalue %14[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %15, %3 : i64, !llvm.ptr
        %16 = llvm.extractvalue %14[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %16, %1 : i64, !llvm.ptr
        %17 = llvm.extractvalue %14[2] : !llvm.struct<(i64, i64, i64)>
        %18 = llvm.mlir.constant(1 : i64) : i64
        %19 = llvm.mlir.constant(1 : i64) : i64
        %20 = llvm.load %1 : !llvm.ptr -> i64
        %21 = llvm.load %3 : !llvm.ptr -> i64
        %22 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %23 = llvm.insertvalue %21, %22[0] : !llvm.struct<(i64, i64, i64)>
        %24 = llvm.insertvalue %20, %23[1] : !llvm.struct<(i64, i64, i64)>
        %25 = llvm.insertvalue %19, %24[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %25 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @caml_initialize()
      llvm.func @caml_c_call()
      llvm.func cc_10 @camlArray_get_set_length__test_8(%arg0: i64, %arg1: i64, %arg2: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example"} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.constant(21 : i64) : i64
        %5 = llvm.mlir.constant(41 : i64) : i64
        %6 = llvm.load %1 : !llvm.ptr -> i64
        %7 = llvm.mlir.constant(24 : i64) : i64
        %8 = llvm.sub %6, %7 : i64
        %9 = llvm.load %3 : !llvm.ptr -> i64
        %10 = llvm.inttoptr %9 : i64 to !llvm.ptr
        %11 = llvm.getelementptr %10[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %12 = llvm.load %11 : !llvm.ptr -> i64
        %13 = llvm.icmp "uge" %8, %12 : i64
        llvm.cond_br %13, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        llvm.store %8, %1 : i64, !llvm.ptr
        %14 = llvm.inttoptr %8 : i64 to !llvm.ptr
        %15 = llvm.mlir.constant(2048 : i64) : i64
        llvm.store %15, %14 : i64, !llvm.ptr
        %16 = llvm.mlir.constant(8 : i64) : i64
        %17 = llvm.add %8, %16 : i64
        %18 = llvm.inttoptr %17 : i64 to !llvm.ptr<1>
        llvm.br ^bb3(%18 : !llvm.ptr<1>)
      ^bb2:  // pred: ^bb0
        %19 = llvm.mlir.constant(0 : i32) : i32
        %20 = llvm.mlir.constant(2 : i64) : i64
        %21 = llvm.mlir.addressof @caml_alloc_small : !llvm.ptr
        %22 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %23 = llvm.load %1 : !llvm.ptr -> i64
        %24 = llvm.load %3 : !llvm.ptr -> i64
        %25 = llvm.mlir.constant(0 : i64) : i64
        %26 = llvm.call cc_11 %22(%24, %23, %21, %25, %20, %19) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i32) -> !llvm.struct<(i64, i64, ptr<1>)>
        %27 = llvm.extractvalue %26[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %27, %3 : i64, !llvm.ptr
        %28 = llvm.extractvalue %26[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %28, %1 : i64, !llvm.ptr
        %29 = llvm.extractvalue %26[2] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.br ^bb3(%29 : !llvm.ptr<1>)
      ^bb3(%30: !llvm.ptr<1>):  // 2 preds: ^bb1, ^bb2
        %31 = llvm.getelementptr %30[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %4, %31 : i64, !llvm.ptr<1>
        %32 = llvm.getelementptr %30[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %5, %32 : i64, !llvm.ptr<1>
        %33 = llvm.getelementptr %30[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %34 = llvm.load %33 : !llvm.ptr<1> -> i64
        %35 = llvm.mlir.constant(9 : i64) : i64
        %36 = llvm.lshr %34, %35 : i64
        %37 = llvm.mlir.constant(1 : i64) : i64
        %38 = llvm.or %36, %37 : i64
        %39 = llvm.mlir.constant(1 : i64) : i64
        %40 = llvm.getelementptr %30[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %41 = llvm.load %40 : !llvm.ptr<1> -> i64
        %42 = llvm.mlir.constant(9 : i64) : i64
        %43 = llvm.lshr %41, %42 : i64
        %44 = llvm.mlir.constant(1 : i64) : i64
        %45 = llvm.or %43, %44 : i64
        %46 = llvm.mlir.constant(1 : i64) : i64
        %47 = llvm.icmp "sge" %39, %46 : i64
        %48 = llvm.mlir.constant(3 : i64) : i64
        %49 = llvm.mlir.constant(1 : i64) : i64
        %50 = llvm.select %47, %48, %49 : i1, i64
        %51 = llvm.mlir.constant(3 : i64) : i64
        %52 = llvm.icmp "eq" %50, %51 : i64
        llvm.cond_br %52, ^bb4, ^bb5
      ^bb4:  // pred: ^bb3
        %53 = llvm.icmp "slt" %39, %45 : i64
        %54 = llvm.mlir.constant(3 : i64) : i64
        %55 = llvm.mlir.constant(1 : i64) : i64
        %56 = llvm.select %53, %54, %55 : i1, i64
        llvm.br ^bb6(%56 : i64)
      ^bb5:  // pred: ^bb3
        %57 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb6(%57 : i64)
      ^bb6(%58: i64):  // 2 preds: ^bb4, ^bb5
        %59 = llvm.mlir.constant(3 : i64) : i64
        %60 = llvm.icmp "eq" %58, %59 : i64
        llvm.cond_br %60, ^bb7, ^bb8
      ^bb7:  // pred: ^bb6
        %61 = llvm.mlir.constant(1 : i64) : i64
        %62 = llvm.lshr %39, %61 : i64
        %63 = llvm.getelementptr %30[%62] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, i64
        %64 = llvm.load %63 : !llvm.ptr<1> -> i64
        llvm.br ^bb9(%64 : i64)
      ^bb8:  // pred: ^bb6
        %65 = llvm.mlir.addressof @caml_array_get : !llvm.ptr
        %66 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %67 = llvm.load %1 : !llvm.ptr -> i64
        %68 = llvm.load %3 : !llvm.ptr -> i64
        %69 = llvm.mlir.constant(0 : i64) : i64
        %70 = llvm.call cc_11 %66(%68, %67, %65, %69, %30, %39) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, i64) -> !llvm.struct<(i64, i64, i64)>
        %71 = llvm.extractvalue %70[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %71, %3 : i64, !llvm.ptr
        %72 = llvm.extractvalue %70[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %72, %1 : i64, !llvm.ptr
        %73 = llvm.extractvalue %70[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb9(%73 : i64)
      ^bb9(%74: i64):  // 2 preds: ^bb7, ^bb8
        %75 = llvm.mlir.constant(3 : i64) : i64
        %76 = llvm.add %74, %38 : i64
        %77 = llvm.mlir.constant(1 : i64) : i64
        %78 = llvm.sub %76, %77 : i64
        %79 = llvm.getelementptr %30[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %80 = llvm.load %79 : !llvm.ptr<1> -> i64
        %81 = llvm.mlir.constant(9 : i64) : i64
        %82 = llvm.lshr %80, %81 : i64
        %83 = llvm.mlir.constant(1 : i64) : i64
        %84 = llvm.or %82, %83 : i64
        %85 = llvm.mlir.constant(1 : i64) : i64
        %86 = llvm.icmp "sge" %75, %85 : i64
        %87 = llvm.mlir.constant(3 : i64) : i64
        %88 = llvm.mlir.constant(1 : i64) : i64
        %89 = llvm.select %86, %87, %88 : i1, i64
        %90 = llvm.mlir.constant(3 : i64) : i64
        %91 = llvm.icmp "eq" %89, %90 : i64
        llvm.cond_br %91, ^bb10, ^bb11
      ^bb10:  // pred: ^bb9
        %92 = llvm.icmp "slt" %75, %84 : i64
        %93 = llvm.mlir.constant(3 : i64) : i64
        %94 = llvm.mlir.constant(1 : i64) : i64
        %95 = llvm.select %92, %93, %94 : i1, i64
        llvm.br ^bb12(%95 : i64)
      ^bb11:  // pred: ^bb9
        %96 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb12(%96 : i64)
      ^bb12(%97: i64):  // 2 preds: ^bb10, ^bb11
        %98 = llvm.mlir.constant(3 : i64) : i64
        %99 = llvm.icmp "eq" %97, %98 : i64
        llvm.cond_br %99, ^bb13, ^bb14
      ^bb13:  // pred: ^bb12
        %100 = llvm.mlir.constant(1 : i64) : i64
        %101 = llvm.lshr %75, %100 : i64
        %102 = llvm.getelementptr %30[%101] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, i64
        llvm.store %78, %102 : i64, !llvm.ptr<1>
        %103 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb15(%103 : i64)
      ^bb14:  // pred: ^bb12
        %104 = llvm.mlir.addressof @caml_array_set : !llvm.ptr
        %105 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %106 = llvm.load %1 : !llvm.ptr -> i64
        %107 = llvm.load %3 : !llvm.ptr -> i64
        %108 = llvm.mlir.constant(0 : i64) : i64
        %109 = llvm.call cc_11 %105(%107, %106, %104, %108, %30, %75, %78) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, i64, i64) -> !llvm.struct<(i64, i64, i64)>
        %110 = llvm.extractvalue %109[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %110, %3 : i64, !llvm.ptr
        %111 = llvm.extractvalue %109[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %111, %1 : i64, !llvm.ptr
        %112 = llvm.extractvalue %109[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb15(%112 : i64)
      ^bb15(%113: i64):  // 2 preds: ^bb13, ^bb14
        %114 = llvm.load %1 : !llvm.ptr -> i64
        %115 = llvm.load %3 : !llvm.ptr -> i64
        %116 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %117 = llvm.insertvalue %115, %116[0] : !llvm.struct<(i64, i64, i64)>
        %118 = llvm.insertvalue %114, %117[1] : !llvm.struct<(i64, i64, i64)>
        %119 = llvm.insertvalue %113, %118[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %119 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @caml_alloc_small()
      llvm.func @caml_array_get()
      llvm.func @caml_array_set()
      llvm.mlir.global external @camlArray_get_set_length__test_8_closure_block() {addr_space = 0 : i32} : !llvm.struct<(i64, ptr, i64)> {
        %0 = llvm.mlir.addressof @camlArray_get_set_length__test_8 : !llvm.ptr
        %1 = llvm.mlir.constant(108086391056891909 : i64) : i64
        %2 = llvm.mlir.constant(3063 : i64) : i64
        %3 = llvm.mlir.undef : !llvm.struct<(i64, ptr, i64)>
        %4 = llvm.insertvalue %2, %3[0] : !llvm.struct<(i64, ptr, i64)>
        %5 = llvm.insertvalue %0, %4[1] : !llvm.struct<(i64, ptr, i64)>
        %6 = llvm.insertvalue %1, %5[2] : !llvm.struct<(i64, ptr, i64)>
        llvm.return %6 : !llvm.struct<(i64, ptr, i64)>
      }
      llvm.mlir.alias external @camlArray_get_set_length__test_8_closure : i64 {
        %0 = llvm.mlir.addressof @camlArray_get_set_length__test_8_closure_block : !llvm.ptr
        %1 = llvm.getelementptr %0[1] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlArray_get_set_length__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlArray_get_set_length__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlArray_get_set_length__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlArray_get_set_length__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Array_get_set_length'
    source_filename = "array_get_set_length.ml"

    @camlArray_get_set_length__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlArray_get_set_length__gc_roots = global [2 x ptr] [ptr @camlArray_get_set_length, ptr null]
    @camlArray_get_set_length__test_8_closure_block = global { i64, ptr, i64 } { i64 3063, ptr @camlArray_get_set_length__test_8, i64 108086391056891909 }
    @camlArray_get_set_length__data_begin = global i64 0
    @camlArray_get_set_length__data_end = global i64 0
    @camlArray_get_set_length__code_begin = global i64 0
    @camlArray_get_set_length__code_end = global i64 0

    @camlArray_get_set_length = alias i64, getelementptr inbounds nuw (i8, ptr @camlArray_get_set_length__mlir_block, i64 8)
    @camlArray_get_set_length__test_8_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlArray_get_set_length__test_8_closure_block, i64 8)

    define ocamlcc { i64, i64, i64 } @camlArray_get_set_length__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %6, i64 %5, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlArray_get_set_length to ptr addrspace(1)), ptr addrspace(1) addrspacecast (ptr @camlArray_get_set_length__test_8_closure to ptr addrspace(1)))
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

    define ocamlcc { i64, i64, i64 } @camlArray_get_set_length__test_8(i64 %0, i64 %1, i64 %2) #0 gc "statepoint-example" {
      %4 = alloca i64, i64 1, align 8
      %5 = alloca i64, i64 1, align 8
      store i64 %0, ptr %5, align 4
      store i64 %1, ptr %4, align 4
      %6 = load i64, ptr %4, align 4
      %7 = sub i64 %6, 24
      %8 = load i64, ptr %5, align 4
      %9 = inttoptr i64 %8 to ptr
      %10 = getelementptr i8, ptr %9, i32 0
      %11 = load i64, ptr %10, align 4
      %12 = icmp uge i64 %7, %11
      br i1 %12, label %13, label %17

    13:                                               ; preds = %3
      store i64 %7, ptr %4, align 4
      %14 = inttoptr i64 %7 to ptr
      store i64 2048, ptr %14, align 4
      %15 = add i64 %7, 8
      %16 = inttoptr i64 %15 to ptr addrspace(1)
      br label %24

    17:                                               ; preds = %3
      %18 = load i64, ptr %4, align 4
      %19 = load i64, ptr %5, align 4
      %20 = call cc129 { i64, i64, ptr addrspace(1) } @caml_c_call(i64 %19, i64 %18, ptr @caml_alloc_small, i64 0, i64 2, i32 0)
      %21 = extractvalue { i64, i64, ptr addrspace(1) } %20, 0
      store i64 %21, ptr %5, align 4
      %22 = extractvalue { i64, i64, ptr addrspace(1) } %20, 1
      store i64 %22, ptr %4, align 4
      %23 = extractvalue { i64, i64, ptr addrspace(1) } %20, 2
      br label %24

    24:                                               ; preds = %13, %17
      %25 = phi ptr addrspace(1) [ %23, %17 ], [ %16, %13 ]
      %26 = getelementptr i64, ptr addrspace(1) %25, i32 0
      store i64 21, ptr addrspace(1) %26, align 4
      %27 = getelementptr i64, ptr addrspace(1) %25, i32 1
      store i64 41, ptr addrspace(1) %27, align 4
      %28 = getelementptr i64, ptr addrspace(1) %25, i32 -1
      %29 = load i64, ptr addrspace(1) %28, align 4
      %30 = lshr i64 %29, 9
      %31 = or i64 %30, 1
      %32 = getelementptr i64, ptr addrspace(1) %25, i32 -1
      %33 = load i64, ptr addrspace(1) %32, align 4
      %34 = lshr i64 %33, 9
      %35 = or i64 %34, 1
      br i1 true, label %36, label %39

    36:                                               ; preds = %24
      %37 = icmp slt i64 1, %35
      %38 = select i1 %37, i64 3, i64 1
      br label %40

    39:                                               ; preds = %24
      br label %40

    40:                                               ; preds = %36, %39
      %41 = phi i64 [ 1, %39 ], [ %38, %36 ]
      %42 = icmp eq i64 %41, 3
      br i1 %42, label %43, label %46

    43:                                               ; preds = %40
      %44 = getelementptr i64, ptr addrspace(1) %25, i64 0
      %45 = load i64, ptr addrspace(1) %44, align 4
      br label %53

    46:                                               ; preds = %40
      %47 = load i64, ptr %4, align 4
      %48 = load i64, ptr %5, align 4
      %49 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %48, i64 %47, ptr @caml_array_get, i64 0, ptr addrspace(1) %25, i64 1)
      %50 = extractvalue { i64, i64, i64 } %49, 0
      store i64 %50, ptr %5, align 4
      %51 = extractvalue { i64, i64, i64 } %49, 1
      store i64 %51, ptr %4, align 4
      %52 = extractvalue { i64, i64, i64 } %49, 2
      br label %53

    53:                                               ; preds = %43, %46
      %54 = phi i64 [ %52, %46 ], [ %45, %43 ]
      %55 = add i64 %54, %31
      %56 = sub i64 %55, 1
      %57 = getelementptr i64, ptr addrspace(1) %25, i32 -1
      %58 = load i64, ptr addrspace(1) %57, align 4
      %59 = lshr i64 %58, 9
      %60 = or i64 %59, 1
      br i1 true, label %61, label %64

    61:                                               ; preds = %53
      %62 = icmp slt i64 3, %60
      %63 = select i1 %62, i64 3, i64 1
      br label %65

    64:                                               ; preds = %53
      br label %65

    65:                                               ; preds = %61, %64
      %66 = phi i64 [ 1, %64 ], [ %63, %61 ]
      %67 = icmp eq i64 %66, 3
      br i1 %67, label %68, label %70

    68:                                               ; preds = %65
      %69 = getelementptr i64, ptr addrspace(1) %25, i64 1
      store i64 %56, ptr addrspace(1) %69, align 4
      br label %77

    70:                                               ; preds = %65
      %71 = load i64, ptr %4, align 4
      %72 = load i64, ptr %5, align 4
      %73 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %72, i64 %71, ptr @caml_array_set, i64 0, ptr addrspace(1) %25, i64 3, i64 %56)
      %74 = extractvalue { i64, i64, i64 } %73, 0
      store i64 %74, ptr %5, align 4
      %75 = extractvalue { i64, i64, i64 } %73, 1
      store i64 %75, ptr %4, align 4
      %76 = extractvalue { i64, i64, i64 } %73, 2
      br label %77

    77:                                               ; preds = %68, %70
      %78 = phi i64 [ %76, %70 ], [ 1, %68 ]
      %79 = load i64, ptr %4, align 4
      %80 = load i64, ptr %5, align 4
      %81 = insertvalue { i64, i64, i64 } undef, i64 %80, 0
      %82 = insertvalue { i64, i64, i64 } %81, i64 %79, 1
      %83 = insertvalue { i64, i64, i64 } %82, i64 %78, 2
      ret { i64, i64, i64 } %83
    }

    declare void @caml_alloc_small()

    declare void @caml_array_get()

    declare void @caml_array_set()

    attributes #0 = { "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "array_execution_and_print" =
  let t =
    test_compile_and_run ~name:"array_execution_and_print"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    external array_get : 'a array -> int -> 'a = "%array_safe_get"
    external array_set : 'a array -> int -> 'a -> unit = "%array_safe_set"
    external array_length : 'a array -> int = "%array_length"
    external print_int : int -> unit = "print_int"

    let () =
      let arr = [| 100; 200; 300 |] in
      let len = array_length arr in
      print_int len;
      let elem0 = array_get arr 0 in
      print_int elem0;
      array_set arr 1 (elem0 + len);
      let elem1 = array_get arr 1 in
      print_int elem1
  |}
  in
  verify_stdout t;
  [%expect {|
    3
    100
    103
    |}]

let%expect_test "float_array_constant" =
  let t =
    test_compile ~name:"float_array_constant"
      ~code:{|
    let arr = [| 1.5; 2.5; 3.5 |]
  |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Float_array_constant {
      ocaml.module_block "camlFloat_array_constant"(1), "camlFloat_array_constant__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 1.500000e+00 : f64 : !ocaml.float loc(#loc1)
        %1 = ocaml.constant 2.500000e+00 : f64 : !ocaml.float loc(#loc2)
        %2 = ocaml.constant 3.500000e+00 : f64 : !ocaml.float loc(#loc3)
        %3 = ocaml.alloc_float_array(%0, %1, %2) : (!ocaml.float, !ocaml.float, !ocaml.float) -> !ocaml.float_array loc(#loc4)
        %4 = ocaml.global "camlFloat_array_constant" : !ocaml.value loc(#loc5)
        %5 = ocaml.block_set %4[0] = %3 {initialize} : !ocaml.value, !ocaml.float_array -> !ocaml.unit loc(#loc5)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("float_array_constant.ml":2:18)
    #loc2 = loc("float_array_constant.ml":2:23)
    #loc3 = loc("float_array_constant.ml":2:28)
    #loc4 = loc("float_array_constant.ml":2:15)
    #loc5 = loc("float_array_constant.ml":2:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlFloat_array_constant__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlFloat_array_constant : i64 {
        %0 = llvm.mlir.addressof @camlFloat_array_constant__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlFloat_array_constant__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlFloat_array_constant : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func cc_10 @camlFloat_array_constant__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example"} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlFloat_array_constant.1 : !llvm.ptr
        %5 = llvm.getelementptr %4[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.addrspacecast %5 : !llvm.ptr to !llvm.ptr<1>
        %7 = llvm.mlir.addressof @camlFloat_array_constant.2 : !llvm.ptr
        %8 = llvm.getelementptr %7[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %9 = llvm.addrspacecast %8 : !llvm.ptr to !llvm.ptr<1>
        %10 = llvm.mlir.addressof @camlFloat_array_constant.3 : !llvm.ptr
        %11 = llvm.getelementptr %10[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %12 = llvm.addrspacecast %11 : !llvm.ptr to !llvm.ptr<1>
        %13 = llvm.load %6 : !llvm.ptr<1> -> f64
        %14 = llvm.load %9 : !llvm.ptr<1> -> f64
        %15 = llvm.load %12 : !llvm.ptr<1> -> f64
        %16 = llvm.load %1 : !llvm.ptr -> i64
        %17 = llvm.mlir.constant(32 : i64) : i64
        %18 = llvm.sub %16, %17 : i64
        %19 = llvm.load %3 : !llvm.ptr -> i64
        %20 = llvm.inttoptr %19 : i64 to !llvm.ptr
        %21 = llvm.getelementptr %20[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %22 = llvm.load %21 : !llvm.ptr -> i64
        %23 = llvm.icmp "uge" %18, %22 : i64
        llvm.cond_br %23, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        llvm.store %18, %1 : i64, !llvm.ptr
        %24 = llvm.inttoptr %18 : i64 to !llvm.ptr
        %25 = llvm.mlir.constant(3326 : i64) : i64
        llvm.store %25, %24 : i64, !llvm.ptr
        %26 = llvm.mlir.constant(8 : i64) : i64
        %27 = llvm.add %18, %26 : i64
        %28 = llvm.inttoptr %27 : i64 to !llvm.ptr<1>
        llvm.br ^bb3(%28 : !llvm.ptr<1>)
      ^bb2:  // pred: ^bb0
        %29 = llvm.mlir.constant(254 : i32) : i32
        %30 = llvm.mlir.constant(3 : i64) : i64
        %31 = llvm.mlir.addressof @caml_alloc_small : !llvm.ptr
        %32 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %33 = llvm.load %1 : !llvm.ptr -> i64
        %34 = llvm.load %3 : !llvm.ptr -> i64
        %35 = llvm.mlir.constant(0 : i64) : i64
        %36 = llvm.call cc_11 %32(%34, %33, %31, %35, %30, %29) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i32) -> !llvm.struct<(i64, i64, ptr<1>)>
        %37 = llvm.extractvalue %36[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %37, %3 : i64, !llvm.ptr
        %38 = llvm.extractvalue %36[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %38, %1 : i64, !llvm.ptr
        %39 = llvm.extractvalue %36[2] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.br ^bb3(%39 : !llvm.ptr<1>)
      ^bb3(%40: !llvm.ptr<1>):  // 2 preds: ^bb1, ^bb2
        %41 = llvm.getelementptr %40[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %13, %41 : f64, !llvm.ptr<1>
        %42 = llvm.getelementptr %40[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %14, %42 : f64, !llvm.ptr<1>
        %43 = llvm.getelementptr %40[2] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %15, %43 : f64, !llvm.ptr<1>
        %44 = llvm.mlir.addressof @camlFloat_array_constant : !llvm.ptr
        %45 = llvm.addrspacecast %44 : !llvm.ptr to !llvm.ptr<1>
        %46 = llvm.getelementptr %45[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %47 = llvm.mlir.addressof @caml_initialize : !llvm.ptr
        %48 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %49 = llvm.load %1 : !llvm.ptr -> i64
        %50 = llvm.load %3 : !llvm.ptr -> i64
        %51 = llvm.mlir.constant(0 : i64) : i64
        %52 = llvm.call cc_11 %48(%50, %49, %47, %51, %46, %40) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %53 = llvm.extractvalue %52[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %53, %3 : i64, !llvm.ptr
        %54 = llvm.extractvalue %52[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %54, %1 : i64, !llvm.ptr
        %55 = llvm.extractvalue %52[2] : !llvm.struct<(i64, i64, i64)>
        %56 = llvm.mlir.constant(1 : i64) : i64
        %57 = llvm.mlir.constant(1 : i64) : i64
        %58 = llvm.load %1 : !llvm.ptr -> i64
        %59 = llvm.load %3 : !llvm.ptr -> i64
        %60 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %61 = llvm.insertvalue %59, %60[0] : !llvm.struct<(i64, i64, i64)>
        %62 = llvm.insertvalue %58, %61[1] : !llvm.struct<(i64, i64, i64)>
        %63 = llvm.insertvalue %57, %62[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %63 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlFloat_array_constant.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_array_constant.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\04@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_array_constant.3("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\0C@") {addr_space = 0 : i32}
      llvm.func @caml_alloc_small()
      llvm.func @caml_c_call()
      llvm.func @caml_initialize()
      llvm.mlir.global external @camlFloat_array_constant__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_array_constant__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_array_constant__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_array_constant__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Float_array_constant'
    source_filename = "float_array_constant.ml"

    @camlFloat_array_constant__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlFloat_array_constant__gc_roots = global [2 x ptr] [ptr @camlFloat_array_constant, ptr null]
    @camlFloat_array_constant.1 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?"
    @camlFloat_array_constant.2 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\04@"
    @camlFloat_array_constant.3 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\0C@"
    @camlFloat_array_constant__data_begin = global i64 0
    @camlFloat_array_constant__data_end = global i64 0
    @camlFloat_array_constant__code_begin = global i64 0
    @camlFloat_array_constant__code_end = global i64 0

    @camlFloat_array_constant = alias i64, getelementptr inbounds nuw (i8, ptr @camlFloat_array_constant__mlir_block, i64 8)

    define ocamlcc { i64, i64, i64 } @camlFloat_array_constant__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_array_constant.1, i64 8) to ptr addrspace(1)), align 8
      %6 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_array_constant.2, i64 8) to ptr addrspace(1)), align 8
      %7 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_array_constant.3, i64 8) to ptr addrspace(1)), align 8
      %8 = load i64, ptr %3, align 4
      %9 = sub i64 %8, 32
      %10 = load i64, ptr %4, align 4
      %11 = inttoptr i64 %10 to ptr
      %12 = getelementptr i8, ptr %11, i32 0
      %13 = load i64, ptr %12, align 4
      %14 = icmp uge i64 %9, %13
      br i1 %14, label %15, label %19

    15:                                               ; preds = %2
      store i64 %9, ptr %3, align 4
      %16 = inttoptr i64 %9 to ptr
      store i64 3326, ptr %16, align 4
      %17 = add i64 %9, 8
      %18 = inttoptr i64 %17 to ptr addrspace(1)
      br label %26

    19:                                               ; preds = %2
      %20 = load i64, ptr %3, align 4
      %21 = load i64, ptr %4, align 4
      %22 = call cc129 { i64, i64, ptr addrspace(1) } @caml_c_call(i64 %21, i64 %20, ptr @caml_alloc_small, i64 0, i64 3, i32 254)
      %23 = extractvalue { i64, i64, ptr addrspace(1) } %22, 0
      store i64 %23, ptr %4, align 4
      %24 = extractvalue { i64, i64, ptr addrspace(1) } %22, 1
      store i64 %24, ptr %3, align 4
      %25 = extractvalue { i64, i64, ptr addrspace(1) } %22, 2
      br label %26

    26:                                               ; preds = %15, %19
      %27 = phi ptr addrspace(1) [ %25, %19 ], [ %18, %15 ]
      %28 = getelementptr i64, ptr addrspace(1) %27, i32 0
      store double %5, ptr addrspace(1) %28, align 8
      %29 = getelementptr i64, ptr addrspace(1) %27, i32 1
      store double %6, ptr addrspace(1) %29, align 8
      %30 = getelementptr i64, ptr addrspace(1) %27, i32 2
      store double %7, ptr addrspace(1) %30, align 8
      %31 = load i64, ptr %3, align 4
      %32 = load i64, ptr %4, align 4
      %33 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %32, i64 %31, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlFloat_array_constant to ptr addrspace(1)), ptr addrspace(1) %27)
      %34 = extractvalue { i64, i64, i64 } %33, 0
      store i64 %34, ptr %4, align 4
      %35 = extractvalue { i64, i64, i64 } %33, 1
      store i64 %35, ptr %3, align 4
      %36 = extractvalue { i64, i64, i64 } %33, 2
      %37 = load i64, ptr %3, align 4
      %38 = load i64, ptr %4, align 4
      %39 = insertvalue { i64, i64, i64 } undef, i64 %38, 0
      %40 = insertvalue { i64, i64, i64 } %39, i64 %37, 1
      %41 = insertvalue { i64, i64, i64 } %40, i64 1, 2
      ret { i64, i64, i64 } %41
    }

    declare void @caml_alloc_small()

    declare void @caml_c_call()

    declare void @caml_initialize()

    attributes #0 = { "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "float_array_get_set_length" =
  let t =
    test_compile ~name:"float_array_get_set_length"
      ~code:
        {|
    external ( +. ) : float -> float -> float = "%addfloat"
    external floatarray_get : float array -> int -> float = "%floatarray_safe_get"
    external floatarray_set : float array -> int -> float -> unit = "%floatarray_safe_set"
    external floatarray_length : float array -> int = "%floatarray_length"
    external array_get : 'a array -> int -> 'a = "%array_safe_get"

    let test () =
      let arr = [| 1.5; 2.5 |] in
      let len = floatarray_length arr in
      let v0 = floatarray_get arr 0 in
      let v1 = array_get arr 1 in
      floatarray_set arr 1 (v0 +. v1);
      len
  |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc2 = loc("float_array_get_set_length.ml":9:7)
    ocaml.module @Float_array_get_set_length {
      ocaml.module_block "camlFloat_array_get_set_length"(1), "camlFloat_array_get_set_length__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlFloat_array_get_set_length__test_9_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlFloat_array_get_set_length" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
      } loc(#loc)
      ocaml.function @test("camlFloat_array_get_set_length__test_9") : (!ocaml.unit) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.unit loc("float_array_get_set_length.ml":9:7)):
        %0 = ocaml.constant 1.500000e+00 : f64 : !ocaml.float loc(#loc3)
        %1 = ocaml.constant 2.500000e+00 : f64 : !ocaml.float loc(#loc4)
        %2 = ocaml.alloc_float_array(%0, %1) : (!ocaml.float, !ocaml.float) -> !ocaml.float_array loc(#loc5)
        %3 = ocaml.float_array_length %2 : !ocaml.float_array -> !ocaml.int loc(#loc6)
        %4 = ocaml.constant 0 : !ocaml.int loc(#loc7)
        %5 = ocaml.float_array_length %2 : !ocaml.float_array -> !ocaml.int loc(#loc8)
        %6 = ocaml.constant 0 : !ocaml.int loc(#loc8)
        %7 = ocaml.cmp "ge" %4, %6 : !ocaml.int -> !ocaml.bool loc(#loc8)
        %8 = ocaml.if_then_else %7 : !ocaml.bool -> !ocaml.bool then {
          %23 = ocaml.cmp "lt" %4, %5 : !ocaml.int -> !ocaml.bool loc(#loc8)
          ocaml.yield %23 : !ocaml.bool loc(#loc8)
        } else {
          %23 = ocaml.constant 0 : !ocaml.bool loc(#loc8)
          ocaml.yield %23 : !ocaml.bool loc(#loc8)
        } loc(#loc8)
        %9 = ocaml.if_then_else %8 : !ocaml.bool -> !ocaml.float then {
          %23 = ocaml.float_array_get %2[%4] : !ocaml.float_array, !ocaml.int -> !ocaml.float loc(#loc8)
          ocaml.yield %23 : !ocaml.float loc(#loc8)
        } else {
          %23 = ocaml.extern_call @caml_array_get(%2, %4) : (!ocaml.float_array, !ocaml.int) -> !ocaml.float loc(#loc8)
          ocaml.yield %23 : !ocaml.float loc(#loc8)
        } loc(#loc8)
        %10 = ocaml.constant 1 : !ocaml.int loc(#loc9)
        %11 = ocaml.float_array_length %2 : !ocaml.float_array -> !ocaml.int loc(#loc10)
        %12 = ocaml.constant 0 : !ocaml.int loc(#loc10)
        %13 = ocaml.cmp "ge" %10, %12 : !ocaml.int -> !ocaml.bool loc(#loc10)
        %14 = ocaml.if_then_else %13 : !ocaml.bool -> !ocaml.bool then {
          %23 = ocaml.cmp "lt" %10, %11 : !ocaml.int -> !ocaml.bool loc(#loc10)
          ocaml.yield %23 : !ocaml.bool loc(#loc10)
        } else {
          %23 = ocaml.constant 0 : !ocaml.bool loc(#loc10)
          ocaml.yield %23 : !ocaml.bool loc(#loc10)
        } loc(#loc10)
        %15 = ocaml.if_then_else %14 : !ocaml.bool -> !ocaml.float then {
          %23 = ocaml.float_array_get %2[%10] : !ocaml.float_array, !ocaml.int -> !ocaml.float loc(#loc10)
          ocaml.yield %23 : !ocaml.float loc(#loc10)
        } else {
          %23 = ocaml.extern_call @caml_array_get(%2, %10) : (!ocaml.float_array, !ocaml.int) -> !ocaml.float loc(#loc10)
          ocaml.yield %23 : !ocaml.float loc(#loc10)
        } loc(#loc10)
        %16 = ocaml.constant 1 : !ocaml.int loc(#loc11)
        %17 = ocaml.binop "+" %9, %15 : !ocaml.float, !ocaml.float -> !ocaml.float loc(#loc12)
        %18 = ocaml.float_array_length %2 : !ocaml.float_array -> !ocaml.int loc(#loc13)
        %19 = ocaml.constant 0 : !ocaml.int loc(#loc13)
        %20 = ocaml.cmp "ge" %16, %19 : !ocaml.int -> !ocaml.bool loc(#loc13)
        %21 = ocaml.if_then_else %20 : !ocaml.bool -> !ocaml.bool then {
          %23 = ocaml.cmp "lt" %16, %18 : !ocaml.int -> !ocaml.bool loc(#loc13)
          ocaml.yield %23 : !ocaml.bool loc(#loc13)
        } else {
          %23 = ocaml.constant 0 : !ocaml.bool loc(#loc13)
          ocaml.yield %23 : !ocaml.bool loc(#loc13)
        } loc(#loc13)
        %22 = ocaml.if_then_else %21 : !ocaml.bool -> !ocaml.unit then {
          %23 = ocaml.float_array_set %2[%16] = %17 : !ocaml.float_array, !ocaml.int, !ocaml.float -> !ocaml.unit loc(#loc13)
          ocaml.yield %23 : !ocaml.unit loc(#loc13)
        } else {
          %23 = ocaml.extern_call @caml_array_set(%2, %16, %17) : (!ocaml.float_array, !ocaml.int, !ocaml.float) -> !ocaml.unit loc(#loc13)
          ocaml.yield %23 : !ocaml.unit loc(#loc13)
        } loc(#loc13)
        ocaml.return %3 : !ocaml.int loc(#loc2)
      } loc(#loc2)
      ocaml.extern @caml_array_get {target = "caml_array_get"} : (!ocaml.float_array, !ocaml.int) -> !ocaml.float loc(#loc8)
      ocaml.extern @caml_array_set {target = "caml_array_set"} : (!ocaml.float_array, !ocaml.int, !ocaml.float) -> !ocaml.unit loc(#loc13)
      ocaml.static_closure "camlFloat_array_get_set_length__test_9_closure" = "camlFloat_array_get_set_length__test_9" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("float_array_get_set_length.ml":8:5)
    #loc3 = loc("float_array_get_set_length.ml":9:20)
    #loc4 = loc("float_array_get_set_length.ml":9:25)
    #loc5 = loc("float_array_get_set_length.ml":9:17)
    #loc6 = loc("float_array_get_set_length.ml":10:17)
    #loc7 = loc("float_array_get_set_length.ml":11:35)
    #loc8 = loc("float_array_get_set_length.ml":11:16)
    #loc9 = loc("float_array_get_set_length.ml":12:30)
    #loc10 = loc("float_array_get_set_length.ml":12:16)
    #loc11 = loc("float_array_get_set_length.ml":13:26)
    #loc12 = loc("float_array_get_set_length.ml":13:28)
    #loc13 = loc("float_array_get_set_length.ml":13:7)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlFloat_array_get_set_length__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlFloat_array_get_set_length : i64 {
        %0 = llvm.mlir.addressof @camlFloat_array_get_set_length__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlFloat_array_get_set_length__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlFloat_array_get_set_length : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func cc_10 @camlFloat_array_get_set_length__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example"} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlFloat_array_get_set_length__test_9_closure : !llvm.ptr
        %5 = llvm.addrspacecast %4 : !llvm.ptr to !llvm.ptr<1>
        %6 = llvm.mlir.addressof @camlFloat_array_get_set_length : !llvm.ptr
        %7 = llvm.addrspacecast %6 : !llvm.ptr to !llvm.ptr<1>
        %8 = llvm.getelementptr %7[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %9 = llvm.mlir.addressof @caml_initialize : !llvm.ptr
        %10 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %11 = llvm.load %1 : !llvm.ptr -> i64
        %12 = llvm.load %3 : !llvm.ptr -> i64
        %13 = llvm.mlir.constant(0 : i64) : i64
        %14 = llvm.call cc_11 %10(%12, %11, %9, %13, %8, %5) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %15 = llvm.extractvalue %14[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %15, %3 : i64, !llvm.ptr
        %16 = llvm.extractvalue %14[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %16, %1 : i64, !llvm.ptr
        %17 = llvm.extractvalue %14[2] : !llvm.struct<(i64, i64, i64)>
        %18 = llvm.mlir.constant(1 : i64) : i64
        %19 = llvm.mlir.constant(1 : i64) : i64
        %20 = llvm.load %1 : !llvm.ptr -> i64
        %21 = llvm.load %3 : !llvm.ptr -> i64
        %22 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %23 = llvm.insertvalue %21, %22[0] : !llvm.struct<(i64, i64, i64)>
        %24 = llvm.insertvalue %20, %23[1] : !llvm.struct<(i64, i64, i64)>
        %25 = llvm.insertvalue %19, %24[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %25 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @caml_initialize()
      llvm.func @caml_c_call()
      llvm.func cc_10 @camlFloat_array_get_set_length__test_9(%arg0: i64, %arg1: i64, %arg2: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example"} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlFloat_array_get_set_length.1 : !llvm.ptr
        %5 = llvm.getelementptr %4[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.addrspacecast %5 : !llvm.ptr to !llvm.ptr<1>
        %7 = llvm.mlir.addressof @camlFloat_array_get_set_length.2 : !llvm.ptr
        %8 = llvm.getelementptr %7[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %9 = llvm.addrspacecast %8 : !llvm.ptr to !llvm.ptr<1>
        %10 = llvm.load %6 : !llvm.ptr<1> -> f64
        %11 = llvm.load %9 : !llvm.ptr<1> -> f64
        %12 = llvm.load %1 : !llvm.ptr -> i64
        %13 = llvm.mlir.constant(24 : i64) : i64
        %14 = llvm.sub %12, %13 : i64
        %15 = llvm.load %3 : !llvm.ptr -> i64
        %16 = llvm.inttoptr %15 : i64 to !llvm.ptr
        %17 = llvm.getelementptr %16[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %18 = llvm.load %17 : !llvm.ptr -> i64
        %19 = llvm.icmp "uge" %14, %18 : i64
        llvm.cond_br %19, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        llvm.store %14, %1 : i64, !llvm.ptr
        %20 = llvm.inttoptr %14 : i64 to !llvm.ptr
        %21 = llvm.mlir.constant(2302 : i64) : i64
        llvm.store %21, %20 : i64, !llvm.ptr
        %22 = llvm.mlir.constant(8 : i64) : i64
        %23 = llvm.add %14, %22 : i64
        %24 = llvm.inttoptr %23 : i64 to !llvm.ptr<1>
        llvm.br ^bb3(%24 : !llvm.ptr<1>)
      ^bb2:  // pred: ^bb0
        %25 = llvm.mlir.constant(254 : i32) : i32
        %26 = llvm.mlir.constant(2 : i64) : i64
        %27 = llvm.mlir.addressof @caml_alloc_small : !llvm.ptr
        %28 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %29 = llvm.load %1 : !llvm.ptr -> i64
        %30 = llvm.load %3 : !llvm.ptr -> i64
        %31 = llvm.mlir.constant(0 : i64) : i64
        %32 = llvm.call cc_11 %28(%30, %29, %27, %31, %26, %25) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i32) -> !llvm.struct<(i64, i64, ptr<1>)>
        %33 = llvm.extractvalue %32[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %33, %3 : i64, !llvm.ptr
        %34 = llvm.extractvalue %32[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %34, %1 : i64, !llvm.ptr
        %35 = llvm.extractvalue %32[2] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.br ^bb3(%35 : !llvm.ptr<1>)
      ^bb3(%36: !llvm.ptr<1>):  // 2 preds: ^bb1, ^bb2
        %37 = llvm.getelementptr %36[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %10, %37 : f64, !llvm.ptr<1>
        %38 = llvm.getelementptr %36[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %11, %38 : f64, !llvm.ptr<1>
        %39 = llvm.getelementptr %36[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %40 = llvm.load %39 : !llvm.ptr<1> -> i64
        %41 = llvm.mlir.constant(9 : i64) : i64
        %42 = llvm.lshr %40, %41 : i64
        %43 = llvm.mlir.constant(1 : i64) : i64
        %44 = llvm.or %42, %43 : i64
        %45 = llvm.mlir.constant(1 : i64) : i64
        %46 = llvm.getelementptr %36[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %47 = llvm.load %46 : !llvm.ptr<1> -> i64
        %48 = llvm.mlir.constant(9 : i64) : i64
        %49 = llvm.lshr %47, %48 : i64
        %50 = llvm.mlir.constant(1 : i64) : i64
        %51 = llvm.or %49, %50 : i64
        %52 = llvm.mlir.constant(1 : i64) : i64
        %53 = llvm.icmp "sge" %45, %52 : i64
        %54 = llvm.mlir.constant(3 : i64) : i64
        %55 = llvm.mlir.constant(1 : i64) : i64
        %56 = llvm.select %53, %54, %55 : i1, i64
        %57 = llvm.mlir.constant(3 : i64) : i64
        %58 = llvm.icmp "eq" %56, %57 : i64
        llvm.cond_br %58, ^bb4, ^bb5
      ^bb4:  // pred: ^bb3
        %59 = llvm.icmp "slt" %45, %51 : i64
        %60 = llvm.mlir.constant(3 : i64) : i64
        %61 = llvm.mlir.constant(1 : i64) : i64
        %62 = llvm.select %59, %60, %61 : i1, i64
        llvm.br ^bb6(%62 : i64)
      ^bb5:  // pred: ^bb3
        %63 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb6(%63 : i64)
      ^bb6(%64: i64):  // 2 preds: ^bb4, ^bb5
        %65 = llvm.mlir.constant(3 : i64) : i64
        %66 = llvm.icmp "eq" %64, %65 : i64
        llvm.cond_br %66, ^bb7, ^bb11
      ^bb7:  // pred: ^bb6
        %67 = llvm.mlir.constant(1 : i64) : i64
        %68 = llvm.lshr %45, %67 : i64
        %69 = llvm.getelementptr %36[%68] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f64
        %70 = llvm.load %69 : !llvm.ptr<1> -> f64
        %71 = llvm.load %1 : !llvm.ptr -> i64
        %72 = llvm.mlir.constant(16 : i64) : i64
        %73 = llvm.sub %71, %72 : i64
        %74 = llvm.load %3 : !llvm.ptr -> i64
        %75 = llvm.inttoptr %74 : i64 to !llvm.ptr
        %76 = llvm.getelementptr %75[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %77 = llvm.load %76 : !llvm.ptr -> i64
        %78 = llvm.icmp "uge" %73, %77 : i64
        llvm.cond_br %78, ^bb8, ^bb9
      ^bb8:  // pred: ^bb7
        llvm.store %73, %1 : i64, !llvm.ptr
        %79 = llvm.inttoptr %73 : i64 to !llvm.ptr
        %80 = llvm.mlir.constant(1277 : i64) : i64
        llvm.store %80, %79 : i64, !llvm.ptr
        %81 = llvm.mlir.constant(8 : i64) : i64
        %82 = llvm.add %73, %81 : i64
        %83 = llvm.inttoptr %82 : i64 to !llvm.ptr<1>
        llvm.br ^bb10(%83 : !llvm.ptr<1>)
      ^bb9:  // pred: ^bb7
        %84 = llvm.mlir.constant(253 : i32) : i32
        %85 = llvm.mlir.constant(1 : i64) : i64
        %86 = llvm.mlir.addressof @caml_alloc_small : !llvm.ptr
        %87 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %88 = llvm.load %1 : !llvm.ptr -> i64
        %89 = llvm.load %3 : !llvm.ptr -> i64
        %90 = llvm.mlir.constant(0 : i64) : i64
        %91 = llvm.call cc_11 %87(%89, %88, %86, %90, %85, %84) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i32) -> !llvm.struct<(i64, i64, ptr<1>)>
        %92 = llvm.extractvalue %91[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %92, %3 : i64, !llvm.ptr
        %93 = llvm.extractvalue %91[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %93, %1 : i64, !llvm.ptr
        %94 = llvm.extractvalue %91[2] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.br ^bb10(%94 : !llvm.ptr<1>)
      ^bb10(%95: !llvm.ptr<1>):  // 2 preds: ^bb8, ^bb9
        %96 = llvm.getelementptr %95[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %70, %96 : f64, !llvm.ptr<1>
        llvm.br ^bb12(%95 : !llvm.ptr<1>)
      ^bb11:  // pred: ^bb6
        %97 = llvm.mlir.addressof @caml_array_get : !llvm.ptr
        %98 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %99 = llvm.load %1 : !llvm.ptr -> i64
        %100 = llvm.load %3 : !llvm.ptr -> i64
        %101 = llvm.mlir.constant(0 : i64) : i64
        %102 = llvm.call cc_11 %98(%100, %99, %97, %101, %36, %45) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, i64) -> !llvm.struct<(i64, i64, ptr<1>)>
        %103 = llvm.extractvalue %102[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %103, %3 : i64, !llvm.ptr
        %104 = llvm.extractvalue %102[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %104, %1 : i64, !llvm.ptr
        %105 = llvm.extractvalue %102[2] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.br ^bb12(%105 : !llvm.ptr<1>)
      ^bb12(%106: !llvm.ptr<1>):  // 2 preds: ^bb10, ^bb11
        %107 = llvm.mlir.constant(3 : i64) : i64
        %108 = llvm.getelementptr %36[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %109 = llvm.load %108 : !llvm.ptr<1> -> i64
        %110 = llvm.mlir.constant(9 : i64) : i64
        %111 = llvm.lshr %109, %110 : i64
        %112 = llvm.mlir.constant(1 : i64) : i64
        %113 = llvm.or %111, %112 : i64
        %114 = llvm.mlir.constant(1 : i64) : i64
        %115 = llvm.icmp "sge" %107, %114 : i64
        %116 = llvm.mlir.constant(3 : i64) : i64
        %117 = llvm.mlir.constant(1 : i64) : i64
        %118 = llvm.select %115, %116, %117 : i1, i64
        %119 = llvm.mlir.constant(3 : i64) : i64
        %120 = llvm.icmp "eq" %118, %119 : i64
        llvm.cond_br %120, ^bb13, ^bb14
      ^bb13:  // pred: ^bb12
        %121 = llvm.icmp "slt" %107, %113 : i64
        %122 = llvm.mlir.constant(3 : i64) : i64
        %123 = llvm.mlir.constant(1 : i64) : i64
        %124 = llvm.select %121, %122, %123 : i1, i64
        llvm.br ^bb15(%124 : i64)
      ^bb14:  // pred: ^bb12
        %125 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb15(%125 : i64)
      ^bb15(%126: i64):  // 2 preds: ^bb13, ^bb14
        %127 = llvm.mlir.constant(3 : i64) : i64
        %128 = llvm.icmp "eq" %126, %127 : i64
        llvm.cond_br %128, ^bb16, ^bb20
      ^bb16:  // pred: ^bb15
        %129 = llvm.mlir.constant(1 : i64) : i64
        %130 = llvm.lshr %107, %129 : i64
        %131 = llvm.getelementptr %36[%130] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f64
        %132 = llvm.load %131 : !llvm.ptr<1> -> f64
        %133 = llvm.load %1 : !llvm.ptr -> i64
        %134 = llvm.mlir.constant(16 : i64) : i64
        %135 = llvm.sub %133, %134 : i64
        %136 = llvm.load %3 : !llvm.ptr -> i64
        %137 = llvm.inttoptr %136 : i64 to !llvm.ptr
        %138 = llvm.getelementptr %137[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %139 = llvm.load %138 : !llvm.ptr -> i64
        %140 = llvm.icmp "uge" %135, %139 : i64
        llvm.cond_br %140, ^bb17, ^bb18
      ^bb17:  // pred: ^bb16
        llvm.store %135, %1 : i64, !llvm.ptr
        %141 = llvm.inttoptr %135 : i64 to !llvm.ptr
        %142 = llvm.mlir.constant(1277 : i64) : i64
        llvm.store %142, %141 : i64, !llvm.ptr
        %143 = llvm.mlir.constant(8 : i64) : i64
        %144 = llvm.add %135, %143 : i64
        %145 = llvm.inttoptr %144 : i64 to !llvm.ptr<1>
        llvm.br ^bb19(%145 : !llvm.ptr<1>)
      ^bb18:  // pred: ^bb16
        %146 = llvm.mlir.constant(253 : i32) : i32
        %147 = llvm.mlir.constant(1 : i64) : i64
        %148 = llvm.mlir.addressof @caml_alloc_small : !llvm.ptr
        %149 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %150 = llvm.load %1 : !llvm.ptr -> i64
        %151 = llvm.load %3 : !llvm.ptr -> i64
        %152 = llvm.mlir.constant(0 : i64) : i64
        %153 = llvm.call cc_11 %149(%151, %150, %148, %152, %147, %146) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i32) -> !llvm.struct<(i64, i64, ptr<1>)>
        %154 = llvm.extractvalue %153[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %154, %3 : i64, !llvm.ptr
        %155 = llvm.extractvalue %153[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %155, %1 : i64, !llvm.ptr
        %156 = llvm.extractvalue %153[2] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.br ^bb19(%156 : !llvm.ptr<1>)
      ^bb19(%157: !llvm.ptr<1>):  // 2 preds: ^bb17, ^bb18
        %158 = llvm.getelementptr %157[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %132, %158 : f64, !llvm.ptr<1>
        llvm.br ^bb21(%157 : !llvm.ptr<1>)
      ^bb20:  // pred: ^bb15
        %159 = llvm.mlir.addressof @caml_array_get : !llvm.ptr
        %160 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %161 = llvm.load %1 : !llvm.ptr -> i64
        %162 = llvm.load %3 : !llvm.ptr -> i64
        %163 = llvm.mlir.constant(0 : i64) : i64
        %164 = llvm.call cc_11 %160(%162, %161, %159, %163, %36, %107) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, i64) -> !llvm.struct<(i64, i64, ptr<1>)>
        %165 = llvm.extractvalue %164[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %165, %3 : i64, !llvm.ptr
        %166 = llvm.extractvalue %164[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %166, %1 : i64, !llvm.ptr
        %167 = llvm.extractvalue %164[2] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.br ^bb21(%167 : !llvm.ptr<1>)
      ^bb21(%168: !llvm.ptr<1>):  // 2 preds: ^bb19, ^bb20
        %169 = llvm.mlir.constant(3 : i64) : i64
        %170 = llvm.load %106 : !llvm.ptr<1> -> f64
        %171 = llvm.load %168 : !llvm.ptr<1> -> f64
        %172 = llvm.fadd %170, %171 : f64
        %173 = llvm.load %1 : !llvm.ptr -> i64
        %174 = llvm.mlir.constant(16 : i64) : i64
        %175 = llvm.sub %173, %174 : i64
        %176 = llvm.load %3 : !llvm.ptr -> i64
        %177 = llvm.inttoptr %176 : i64 to !llvm.ptr
        %178 = llvm.getelementptr %177[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %179 = llvm.load %178 : !llvm.ptr -> i64
        %180 = llvm.icmp "uge" %175, %179 : i64
        llvm.cond_br %180, ^bb22, ^bb23
      ^bb22:  // pred: ^bb21
        llvm.store %175, %1 : i64, !llvm.ptr
        %181 = llvm.inttoptr %175 : i64 to !llvm.ptr
        %182 = llvm.mlir.constant(1277 : i64) : i64
        llvm.store %182, %181 : i64, !llvm.ptr
        %183 = llvm.mlir.constant(8 : i64) : i64
        %184 = llvm.add %175, %183 : i64
        %185 = llvm.inttoptr %184 : i64 to !llvm.ptr<1>
        llvm.br ^bb24(%185 : !llvm.ptr<1>)
      ^bb23:  // pred: ^bb21
        %186 = llvm.mlir.constant(253 : i32) : i32
        %187 = llvm.mlir.constant(1 : i64) : i64
        %188 = llvm.mlir.addressof @caml_alloc_small : !llvm.ptr
        %189 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %190 = llvm.load %1 : !llvm.ptr -> i64
        %191 = llvm.load %3 : !llvm.ptr -> i64
        %192 = llvm.mlir.constant(0 : i64) : i64
        %193 = llvm.call cc_11 %189(%191, %190, %188, %192, %187, %186) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i32) -> !llvm.struct<(i64, i64, ptr<1>)>
        %194 = llvm.extractvalue %193[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %194, %3 : i64, !llvm.ptr
        %195 = llvm.extractvalue %193[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %195, %1 : i64, !llvm.ptr
        %196 = llvm.extractvalue %193[2] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.br ^bb24(%196 : !llvm.ptr<1>)
      ^bb24(%197: !llvm.ptr<1>):  // 2 preds: ^bb22, ^bb23
        %198 = llvm.getelementptr %197[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %172, %198 : f64, !llvm.ptr<1>
        %199 = llvm.getelementptr %36[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %200 = llvm.load %199 : !llvm.ptr<1> -> i64
        %201 = llvm.mlir.constant(9 : i64) : i64
        %202 = llvm.lshr %200, %201 : i64
        %203 = llvm.mlir.constant(1 : i64) : i64
        %204 = llvm.or %202, %203 : i64
        %205 = llvm.mlir.constant(1 : i64) : i64
        %206 = llvm.icmp "sge" %169, %205 : i64
        %207 = llvm.mlir.constant(3 : i64) : i64
        %208 = llvm.mlir.constant(1 : i64) : i64
        %209 = llvm.select %206, %207, %208 : i1, i64
        %210 = llvm.mlir.constant(3 : i64) : i64
        %211 = llvm.icmp "eq" %209, %210 : i64
        llvm.cond_br %211, ^bb25, ^bb26
      ^bb25:  // pred: ^bb24
        %212 = llvm.icmp "slt" %169, %204 : i64
        %213 = llvm.mlir.constant(3 : i64) : i64
        %214 = llvm.mlir.constant(1 : i64) : i64
        %215 = llvm.select %212, %213, %214 : i1, i64
        llvm.br ^bb27(%215 : i64)
      ^bb26:  // pred: ^bb24
        %216 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb27(%216 : i64)
      ^bb27(%217: i64):  // 2 preds: ^bb25, ^bb26
        %218 = llvm.mlir.constant(3 : i64) : i64
        %219 = llvm.icmp "eq" %217, %218 : i64
        llvm.cond_br %219, ^bb28, ^bb29
      ^bb28:  // pred: ^bb27
        %220 = llvm.mlir.constant(1 : i64) : i64
        %221 = llvm.lshr %169, %220 : i64
        %222 = llvm.getelementptr %36[%221] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f64
        %223 = llvm.load %197 : !llvm.ptr<1> -> f64
        llvm.store %223, %222 : f64, !llvm.ptr<1>
        %224 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb30(%224 : i64)
      ^bb29:  // pred: ^bb27
        %225 = llvm.mlir.addressof @caml_array_set : !llvm.ptr
        %226 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %227 = llvm.load %1 : !llvm.ptr -> i64
        %228 = llvm.load %3 : !llvm.ptr -> i64
        %229 = llvm.mlir.constant(0 : i64) : i64
        %230 = llvm.call cc_11 %226(%228, %227, %225, %229, %36, %169, %197) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, i64, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %231 = llvm.extractvalue %230[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %231, %3 : i64, !llvm.ptr
        %232 = llvm.extractvalue %230[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %232, %1 : i64, !llvm.ptr
        %233 = llvm.extractvalue %230[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb30(%233 : i64)
      ^bb30(%234: i64):  // 2 preds: ^bb28, ^bb29
        %235 = llvm.load %1 : !llvm.ptr -> i64
        %236 = llvm.load %3 : !llvm.ptr -> i64
        %237 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %238 = llvm.insertvalue %236, %237[0] : !llvm.struct<(i64, i64, i64)>
        %239 = llvm.insertvalue %235, %238[1] : !llvm.struct<(i64, i64, i64)>
        %240 = llvm.insertvalue %44, %239[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %240 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlFloat_array_get_set_length.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_array_get_set_length.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\04@") {addr_space = 0 : i32}
      llvm.func @caml_alloc_small()
      llvm.func @caml_array_get()
      llvm.func @caml_array_set()
      llvm.mlir.global external @camlFloat_array_get_set_length__test_9_closure_block() {addr_space = 0 : i32} : !llvm.struct<(i64, ptr, i64)> {
        %0 = llvm.mlir.addressof @camlFloat_array_get_set_length__test_9 : !llvm.ptr
        %1 = llvm.mlir.constant(108086391056891909 : i64) : i64
        %2 = llvm.mlir.constant(3063 : i64) : i64
        %3 = llvm.mlir.undef : !llvm.struct<(i64, ptr, i64)>
        %4 = llvm.insertvalue %2, %3[0] : !llvm.struct<(i64, ptr, i64)>
        %5 = llvm.insertvalue %0, %4[1] : !llvm.struct<(i64, ptr, i64)>
        %6 = llvm.insertvalue %1, %5[2] : !llvm.struct<(i64, ptr, i64)>
        llvm.return %6 : !llvm.struct<(i64, ptr, i64)>
      }
      llvm.mlir.alias external @camlFloat_array_get_set_length__test_9_closure : i64 {
        %0 = llvm.mlir.addressof @camlFloat_array_get_set_length__test_9_closure_block : !llvm.ptr
        %1 = llvm.getelementptr %0[1] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlFloat_array_get_set_length__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_array_get_set_length__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_array_get_set_length__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_array_get_set_length__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Float_array_get_set_length'
    source_filename = "float_array_get_set_length.ml"

    @camlFloat_array_get_set_length__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlFloat_array_get_set_length__gc_roots = global [2 x ptr] [ptr @camlFloat_array_get_set_length, ptr null]
    @camlFloat_array_get_set_length.1 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?"
    @camlFloat_array_get_set_length.2 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\04@"
    @camlFloat_array_get_set_length__test_9_closure_block = global { i64, ptr, i64 } { i64 3063, ptr @camlFloat_array_get_set_length__test_9, i64 108086391056891909 }
    @camlFloat_array_get_set_length__data_begin = global i64 0
    @camlFloat_array_get_set_length__data_end = global i64 0
    @camlFloat_array_get_set_length__code_begin = global i64 0
    @camlFloat_array_get_set_length__code_end = global i64 0

    @camlFloat_array_get_set_length = alias i64, getelementptr inbounds nuw (i8, ptr @camlFloat_array_get_set_length__mlir_block, i64 8)
    @camlFloat_array_get_set_length__test_9_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlFloat_array_get_set_length__test_9_closure_block, i64 8)

    define ocamlcc { i64, i64, i64 } @camlFloat_array_get_set_length__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %6, i64 %5, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlFloat_array_get_set_length to ptr addrspace(1)), ptr addrspace(1) addrspacecast (ptr @camlFloat_array_get_set_length__test_9_closure to ptr addrspace(1)))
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

    define ocamlcc { i64, i64, i64 } @camlFloat_array_get_set_length__test_9(i64 %0, i64 %1, i64 %2) #0 gc "statepoint-example" {
      %4 = alloca i64, i64 1, align 8
      %5 = alloca i64, i64 1, align 8
      store i64 %0, ptr %5, align 4
      store i64 %1, ptr %4, align 4
      %6 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_array_get_set_length.1, i64 8) to ptr addrspace(1)), align 8
      %7 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_array_get_set_length.2, i64 8) to ptr addrspace(1)), align 8
      %8 = load i64, ptr %4, align 4
      %9 = sub i64 %8, 24
      %10 = load i64, ptr %5, align 4
      %11 = inttoptr i64 %10 to ptr
      %12 = getelementptr i8, ptr %11, i32 0
      %13 = load i64, ptr %12, align 4
      %14 = icmp uge i64 %9, %13
      br i1 %14, label %15, label %19

    15:                                               ; preds = %3
      store i64 %9, ptr %4, align 4
      %16 = inttoptr i64 %9 to ptr
      store i64 2302, ptr %16, align 4
      %17 = add i64 %9, 8
      %18 = inttoptr i64 %17 to ptr addrspace(1)
      br label %26

    19:                                               ; preds = %3
      %20 = load i64, ptr %4, align 4
      %21 = load i64, ptr %5, align 4
      %22 = call cc129 { i64, i64, ptr addrspace(1) } @caml_c_call(i64 %21, i64 %20, ptr @caml_alloc_small, i64 0, i64 2, i32 254)
      %23 = extractvalue { i64, i64, ptr addrspace(1) } %22, 0
      store i64 %23, ptr %5, align 4
      %24 = extractvalue { i64, i64, ptr addrspace(1) } %22, 1
      store i64 %24, ptr %4, align 4
      %25 = extractvalue { i64, i64, ptr addrspace(1) } %22, 2
      br label %26

    26:                                               ; preds = %15, %19
      %27 = phi ptr addrspace(1) [ %25, %19 ], [ %18, %15 ]
      %28 = getelementptr i64, ptr addrspace(1) %27, i32 0
      store double %6, ptr addrspace(1) %28, align 8
      %29 = getelementptr i64, ptr addrspace(1) %27, i32 1
      store double %7, ptr addrspace(1) %29, align 8
      %30 = getelementptr i64, ptr addrspace(1) %27, i32 -1
      %31 = load i64, ptr addrspace(1) %30, align 4
      %32 = lshr i64 %31, 9
      %33 = or i64 %32, 1
      %34 = getelementptr i64, ptr addrspace(1) %27, i32 -1
      %35 = load i64, ptr addrspace(1) %34, align 4
      %36 = lshr i64 %35, 9
      %37 = or i64 %36, 1
      br i1 true, label %38, label %41

    38:                                               ; preds = %26
      %39 = icmp slt i64 1, %37
      %40 = select i1 %39, i64 3, i64 1
      br label %42

    41:                                               ; preds = %26
      br label %42

    42:                                               ; preds = %38, %41
      %43 = phi i64 [ 1, %41 ], [ %40, %38 ]
      %44 = icmp eq i64 %43, 3
      br i1 %44, label %45, label %69

    45:                                               ; preds = %42
      %46 = getelementptr double, ptr addrspace(1) %27, i64 0
      %47 = load double, ptr addrspace(1) %46, align 8
      %48 = load i64, ptr %4, align 4
      %49 = sub i64 %48, 16
      %50 = load i64, ptr %5, align 4
      %51 = inttoptr i64 %50 to ptr
      %52 = getelementptr i8, ptr %51, i32 0
      %53 = load i64, ptr %52, align 4
      %54 = icmp uge i64 %49, %53
      br i1 %54, label %55, label %59

    55:                                               ; preds = %45
      store i64 %49, ptr %4, align 4
      %56 = inttoptr i64 %49 to ptr
      store i64 1277, ptr %56, align 4
      %57 = add i64 %49, 8
      %58 = inttoptr i64 %57 to ptr addrspace(1)
      br label %66

    59:                                               ; preds = %45
      %60 = load i64, ptr %4, align 4
      %61 = load i64, ptr %5, align 4
      %62 = call cc129 { i64, i64, ptr addrspace(1) } @caml_c_call(i64 %61, i64 %60, ptr @caml_alloc_small, i64 0, i64 1, i32 253)
      %63 = extractvalue { i64, i64, ptr addrspace(1) } %62, 0
      store i64 %63, ptr %5, align 4
      %64 = extractvalue { i64, i64, ptr addrspace(1) } %62, 1
      store i64 %64, ptr %4, align 4
      %65 = extractvalue { i64, i64, ptr addrspace(1) } %62, 2
      br label %66

    66:                                               ; preds = %55, %59
      %67 = phi ptr addrspace(1) [ %65, %59 ], [ %58, %55 ]
      %68 = getelementptr i64, ptr addrspace(1) %67, i32 0
      store double %47, ptr addrspace(1) %68, align 8
      br label %76

    69:                                               ; preds = %42
      %70 = load i64, ptr %4, align 4
      %71 = load i64, ptr %5, align 4
      %72 = call cc129 { i64, i64, ptr addrspace(1) } @caml_c_call(i64 %71, i64 %70, ptr @caml_array_get, i64 0, ptr addrspace(1) %27, i64 1)
      %73 = extractvalue { i64, i64, ptr addrspace(1) } %72, 0
      store i64 %73, ptr %5, align 4
      %74 = extractvalue { i64, i64, ptr addrspace(1) } %72, 1
      store i64 %74, ptr %4, align 4
      %75 = extractvalue { i64, i64, ptr addrspace(1) } %72, 2
      br label %76

    76:                                               ; preds = %66, %69
      %77 = phi ptr addrspace(1) [ %75, %69 ], [ %67, %66 ]
      %78 = getelementptr i64, ptr addrspace(1) %27, i32 -1
      %79 = load i64, ptr addrspace(1) %78, align 4
      %80 = lshr i64 %79, 9
      %81 = or i64 %80, 1
      br i1 true, label %82, label %85

    82:                                               ; preds = %76
      %83 = icmp slt i64 3, %81
      %84 = select i1 %83, i64 3, i64 1
      br label %86

    85:                                               ; preds = %76
      br label %86

    86:                                               ; preds = %82, %85
      %87 = phi i64 [ 1, %85 ], [ %84, %82 ]
      %88 = icmp eq i64 %87, 3
      br i1 %88, label %89, label %113

    89:                                               ; preds = %86
      %90 = getelementptr double, ptr addrspace(1) %27, i64 1
      %91 = load double, ptr addrspace(1) %90, align 8
      %92 = load i64, ptr %4, align 4
      %93 = sub i64 %92, 16
      %94 = load i64, ptr %5, align 4
      %95 = inttoptr i64 %94 to ptr
      %96 = getelementptr i8, ptr %95, i32 0
      %97 = load i64, ptr %96, align 4
      %98 = icmp uge i64 %93, %97
      br i1 %98, label %99, label %103

    99:                                               ; preds = %89
      store i64 %93, ptr %4, align 4
      %100 = inttoptr i64 %93 to ptr
      store i64 1277, ptr %100, align 4
      %101 = add i64 %93, 8
      %102 = inttoptr i64 %101 to ptr addrspace(1)
      br label %110

    103:                                              ; preds = %89
      %104 = load i64, ptr %4, align 4
      %105 = load i64, ptr %5, align 4
      %106 = call cc129 { i64, i64, ptr addrspace(1) } @caml_c_call(i64 %105, i64 %104, ptr @caml_alloc_small, i64 0, i64 1, i32 253)
      %107 = extractvalue { i64, i64, ptr addrspace(1) } %106, 0
      store i64 %107, ptr %5, align 4
      %108 = extractvalue { i64, i64, ptr addrspace(1) } %106, 1
      store i64 %108, ptr %4, align 4
      %109 = extractvalue { i64, i64, ptr addrspace(1) } %106, 2
      br label %110

    110:                                              ; preds = %99, %103
      %111 = phi ptr addrspace(1) [ %109, %103 ], [ %102, %99 ]
      %112 = getelementptr i64, ptr addrspace(1) %111, i32 0
      store double %91, ptr addrspace(1) %112, align 8
      br label %120

    113:                                              ; preds = %86
      %114 = load i64, ptr %4, align 4
      %115 = load i64, ptr %5, align 4
      %116 = call cc129 { i64, i64, ptr addrspace(1) } @caml_c_call(i64 %115, i64 %114, ptr @caml_array_get, i64 0, ptr addrspace(1) %27, i64 3)
      %117 = extractvalue { i64, i64, ptr addrspace(1) } %116, 0
      store i64 %117, ptr %5, align 4
      %118 = extractvalue { i64, i64, ptr addrspace(1) } %116, 1
      store i64 %118, ptr %4, align 4
      %119 = extractvalue { i64, i64, ptr addrspace(1) } %116, 2
      br label %120

    120:                                              ; preds = %110, %113
      %121 = phi ptr addrspace(1) [ %119, %113 ], [ %111, %110 ]
      %122 = load double, ptr addrspace(1) %77, align 8
      %123 = load double, ptr addrspace(1) %121, align 8
      %124 = fadd double %122, %123
      %125 = load i64, ptr %4, align 4
      %126 = sub i64 %125, 16
      %127 = load i64, ptr %5, align 4
      %128 = inttoptr i64 %127 to ptr
      %129 = getelementptr i8, ptr %128, i32 0
      %130 = load i64, ptr %129, align 4
      %131 = icmp uge i64 %126, %130
      br i1 %131, label %132, label %136

    132:                                              ; preds = %120
      store i64 %126, ptr %4, align 4
      %133 = inttoptr i64 %126 to ptr
      store i64 1277, ptr %133, align 4
      %134 = add i64 %126, 8
      %135 = inttoptr i64 %134 to ptr addrspace(1)
      br label %143

    136:                                              ; preds = %120
      %137 = load i64, ptr %4, align 4
      %138 = load i64, ptr %5, align 4
      %139 = call cc129 { i64, i64, ptr addrspace(1) } @caml_c_call(i64 %138, i64 %137, ptr @caml_alloc_small, i64 0, i64 1, i32 253)
      %140 = extractvalue { i64, i64, ptr addrspace(1) } %139, 0
      store i64 %140, ptr %5, align 4
      %141 = extractvalue { i64, i64, ptr addrspace(1) } %139, 1
      store i64 %141, ptr %4, align 4
      %142 = extractvalue { i64, i64, ptr addrspace(1) } %139, 2
      br label %143

    143:                                              ; preds = %132, %136
      %144 = phi ptr addrspace(1) [ %142, %136 ], [ %135, %132 ]
      %145 = getelementptr i64, ptr addrspace(1) %144, i32 0
      store double %124, ptr addrspace(1) %145, align 8
      %146 = getelementptr i64, ptr addrspace(1) %27, i32 -1
      %147 = load i64, ptr addrspace(1) %146, align 4
      %148 = lshr i64 %147, 9
      %149 = or i64 %148, 1
      br i1 true, label %150, label %153

    150:                                              ; preds = %143
      %151 = icmp slt i64 3, %149
      %152 = select i1 %151, i64 3, i64 1
      br label %154

    153:                                              ; preds = %143
      br label %154

    154:                                              ; preds = %150, %153
      %155 = phi i64 [ 1, %153 ], [ %152, %150 ]
      %156 = icmp eq i64 %155, 3
      br i1 %156, label %157, label %160

    157:                                              ; preds = %154
      %158 = getelementptr double, ptr addrspace(1) %27, i64 1
      %159 = load double, ptr addrspace(1) %144, align 8
      store double %159, ptr addrspace(1) %158, align 8
      br label %167

    160:                                              ; preds = %154
      %161 = load i64, ptr %4, align 4
      %162 = load i64, ptr %5, align 4
      %163 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %162, i64 %161, ptr @caml_array_set, i64 0, ptr addrspace(1) %27, i64 3, ptr addrspace(1) %144)
      %164 = extractvalue { i64, i64, i64 } %163, 0
      store i64 %164, ptr %5, align 4
      %165 = extractvalue { i64, i64, i64 } %163, 1
      store i64 %165, ptr %4, align 4
      %166 = extractvalue { i64, i64, i64 } %163, 2
      br label %167

    167:                                              ; preds = %157, %160
      %168 = phi i64 [ %166, %160 ], [ 1, %157 ]
      %169 = load i64, ptr %4, align 4
      %170 = load i64, ptr %5, align 4
      %171 = insertvalue { i64, i64, i64 } undef, i64 %170, 0
      %172 = insertvalue { i64, i64, i64 } %171, i64 %169, 1
      %173 = insertvalue { i64, i64, i64 } %172, i64 %33, 2
      ret { i64, i64, i64 } %173
    }

    declare void @caml_alloc_small()

    declare void @caml_array_get()

    declare void @caml_array_set()

    attributes #0 = { "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "float_array_execution_and_print" =
  let t =
    test_compile_and_run ~name:"float_array_execution_and_print"
      ~code:
        {|
    external ( +. ) : float -> float -> float = "%addfloat"
    external floatarray_get : float array -> int -> float = "%floatarray_safe_get"
    external floatarray_set : float array -> int -> float -> unit = "%floatarray_safe_set"
    external floatarray_length : float array -> int = "%floatarray_length"
    external print_int : int -> unit = "print_int"
    external print_float : float -> unit = "print_float"

    let () =
      let arr = [| 1.5; 2.5; 3.5 |] in
      let len = floatarray_length arr in
      print_int len;
      let elem0 = floatarray_get arr 0 in
      print_float elem0;
      floatarray_set arr 1 (elem0 +. 10.0);
      let elem1 = floatarray_get arr 1 in
      print_float elem1
  |}
  in
  verify_stdout t;
  [%expect {|
    3
    1.5
    11.5
    |}]

let%expect_test "bigarray accesses" =
  let t =
    test_compile_and_run_stdlib ~name:"bigarray_access"
      ~code:
        {|
    open Bigarray
    let rev a =
      let n = Array1.dim a in
      for i = 0 to (n - 1) / 2 do
        let t = Array1.get a i in
        Array1.set a i (Array1.get a (n - 1 - i));
        Array1.unsafe_set a (n - 1 - i) t
      done
    let () =
      let ints = Array1.init int c_layout 5 (fun i -> i * 10) in
      let int32s = Array1.init int32 c_layout 4 Int32.of_int in
      rev ints;
      rev int32s;
      for i = 0 to 4 do print_int (Array1.unsafe_get ints i) done;
      print_newline ();
      for i = 0 to 3 do print_int (Int32.to_int int32s.{i}) done;
      print_newline ();
      let f = Array1.init int fortran_layout 3 (fun i -> i) in
      print_int (f.{1} + f.{3});
      print_newline ();
      let m = Array2.create float64 c_layout 2 3 in
      Array2.fill m 0.5;
      m.{1, 2} <- 2.5;
      print_float (m.{0, 0} +. m.{1, 2});
      print_newline ()
    |}
  in
  verify_stdout t;
  [%expect {|
    403020100
    3210
    4
    3.
    |}]

let%expect_test "multibyte accesses to bigstrings, bytes and strings" =
  let t =
    test_compile_and_run_stdlib ~name:"array_multibyte_access"
      ~code:
        {|
    open Bigarray
    type bigstring = (char, int8_unsigned_elt, c_layout) Array1.t
    external set16 : bigstring -> int -> int -> unit = "%caml_bigstring_set16"
    external get16 : bigstring -> int -> int = "%caml_bigstring_get16"
    external get32u : bigstring -> int -> int32 = "%caml_bigstring_get32u"
    external set64u : bigstring -> int -> int64 -> unit
      = "%caml_bigstring_set64u"
    external bytes_get16u : bytes -> int -> int = "%caml_bytes_get16u"
    let () =
      let b = Array1.create char c_layout 16 in
      Array1.fill b '\000';
      set16 b 0 0x1234;
      set64u b 8 0x0102030405060708L;
      Printf.printf "%x %lx\n" (get16 b 0) (get32u b 8);
      let s = Bytes.of_string "\001\002\003\004" in
      Bytes.set_int16_le s 2 0x0506;
      Printf.printf "%x %lx\n" (bytes_get16u s 0)
        (String.get_int32_le (Bytes.to_string s) 0)
    |}
  in
  verify_stdout t;
  [%expect {|
    1234 5060708
    201 5060201
    |}]
