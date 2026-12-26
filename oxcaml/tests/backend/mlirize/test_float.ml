open Helpers

let%expect_test "float" =
  let t =
    test_compile ~name:"float" ~code:{|
    let x = 1.5
    let y = 2.0
    |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Float {
      ocaml.module_block "camlFloat"(2), "camlFloat__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 1.500000e+00 : f64 : !ocaml.float loc(#loc1)
        %1 = ocaml.global "camlFloat" : !ocaml.value loc(#loc2)
        %2 = ocaml.block_set %1[0] = %0 {initialize} : !ocaml.value, !ocaml.float -> !ocaml.unit loc(#loc2)
        %3 = ocaml.constant 2.000000e+00 : f64 : !ocaml.float loc(#loc3)
        %4 = ocaml.global "camlFloat" : !ocaml.value loc(#loc4)
        %5 = ocaml.block_set %4[1] = %3 {initialize} : !ocaml.value, !ocaml.float -> !ocaml.unit loc(#loc4)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("float.ml":2:13)
    #loc2 = loc("float.ml":2:5)
    #loc3 = loc("float.ml":3:13)
    #loc4 = loc("float.ml":3:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlFloat__mlir_block(dense<[2816, 1, 1]> : tensor<3xi64>) {addr_space = 0 : i32} : !llvm.array<3 x i64>
      llvm.mlir.alias external @camlFloat : i64 {
        %0 = llvm.mlir.addressof @camlFloat__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlFloat__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlFloat : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func cc_10 @camlFloat__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlFloat.1 : !llvm.ptr
        %5 = llvm.getelementptr %4[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.addrspacecast %5 : !llvm.ptr to !llvm.ptr<1>
        %7 = llvm.mlir.addressof @camlFloat : !llvm.ptr
        %8 = llvm.addrspacecast %7 : !llvm.ptr to !llvm.ptr<1>
        %9 = llvm.getelementptr %8[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %10 = llvm.mlir.addressof @caml_initialize : !llvm.ptr
        %11 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %12 = llvm.load %1 : !llvm.ptr -> i64
        %13 = llvm.load %3 : !llvm.ptr -> i64
        %14 = llvm.mlir.constant(0 : i64) : i64
        %15 = llvm.call cc_11 %11(%13, %12, %10, %14, %9, %6) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %16 = llvm.extractvalue %15[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %16, %3 : i64, !llvm.ptr
        %17 = llvm.extractvalue %15[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %17, %1 : i64, !llvm.ptr
        %18 = llvm.extractvalue %15[2] : !llvm.struct<(i64, i64, i64)>
        %19 = llvm.mlir.constant(1 : i64) : i64
        %20 = llvm.mlir.addressof @camlFloat.2 : !llvm.ptr
        %21 = llvm.getelementptr %20[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %22 = llvm.addrspacecast %21 : !llvm.ptr to !llvm.ptr<1>
        %23 = llvm.mlir.addressof @camlFloat : !llvm.ptr
        %24 = llvm.addrspacecast %23 : !llvm.ptr to !llvm.ptr<1>
        %25 = llvm.getelementptr %24[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %26 = llvm.mlir.addressof @caml_initialize : !llvm.ptr
        %27 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %28 = llvm.load %1 : !llvm.ptr -> i64
        %29 = llvm.load %3 : !llvm.ptr -> i64
        %30 = llvm.mlir.constant(0 : i64) : i64
        %31 = llvm.call cc_11 %27(%29, %28, %26, %30, %25, %22) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %32 = llvm.extractvalue %31[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %32, %3 : i64, !llvm.ptr
        %33 = llvm.extractvalue %31[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %33, %1 : i64, !llvm.ptr
        %34 = llvm.extractvalue %31[2] : !llvm.struct<(i64, i64, i64)>
        %35 = llvm.mlir.constant(1 : i64) : i64
        %36 = llvm.mlir.constant(1 : i64) : i64
        %37 = llvm.load %1 : !llvm.ptr -> i64
        %38 = llvm.load %3 : !llvm.ptr -> i64
        %39 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %40 = llvm.insertvalue %38, %39[0] : !llvm.struct<(i64, i64, i64)>
        %41 = llvm.insertvalue %37, %40[1] : !llvm.struct<(i64, i64, i64)>
        %42 = llvm.insertvalue %36, %41[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %42 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlFloat.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.func @caml_initialize()
      llvm.func @caml_c_call()
      llvm.mlir.global external constant @camlFloat.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@") {addr_space = 0 : i32}
      llvm.mlir.global external @camlFloat__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Float'
    source_filename = "float.ml"

    @camlFloat__mlir_block = global [3 x i64] [i64 2816, i64 1, i64 1]
    @camlFloat__gc_roots = global [2 x ptr] [ptr @camlFloat, ptr null]
    @camlFloat.1 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?"
    @camlFloat.2 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@"
    @camlFloat__data_begin = global i64 0
    @camlFloat__data_end = global i64 0
    @camlFloat__code_begin = global i64 0
    @camlFloat__code_end = global i64 0

    @camlFloat = alias i64, getelementptr inbounds nuw (i8, ptr @camlFloat__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlFloat__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %6, i64 %5, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlFloat to ptr addrspace(1)), ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat.1, i64 8) to ptr addrspace(1)))
      %8 = extractvalue { i64, i64, i64 } %7, 0
      store i64 %8, ptr %4, align 4
      %9 = extractvalue { i64, i64, i64 } %7, 1
      store i64 %9, ptr %3, align 4
      %10 = extractvalue { i64, i64, i64 } %7, 2
      %11 = load i64, ptr %3, align 4
      %12 = load i64, ptr %4, align 4
      %13 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %12, i64 %11, ptr @caml_initialize, i64 0, ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlFloat to ptr addrspace(1)), i64 8), ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat.2, i64 8) to ptr addrspace(1)))
      %14 = extractvalue { i64, i64, i64 } %13, 0
      store i64 %14, ptr %4, align 4
      %15 = extractvalue { i64, i64, i64 } %13, 1
      store i64 %15, ptr %3, align 4
      %16 = extractvalue { i64, i64, i64 } %13, 2
      %17 = load i64, ptr %3, align 4
      %18 = load i64, ptr %4, align 4
      %19 = insertvalue { i64, i64, i64 } undef, i64 %18, 0
      %20 = insertvalue { i64, i64, i64 } %19, i64 %17, 1
      %21 = insertvalue { i64, i64, i64 } %20, i64 1, 2
      ret { i64, i64, i64 } %21
    }

    declare void @caml_initialize()

    declare void @caml_c_call()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "float_arith" =
  let t =
    test_compile ~name:"float_arith"
      ~code:
        {|
    external ( +. ) : float -> float -> float = "%addfloat"
    external ( *. ) : float -> float -> float = "%mulfloat"
    let res = 1.5 +. 2.0 *. 3.0
    |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Float_arith {
      ocaml.module_block "camlFloat_arith"(1), "camlFloat_arith__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 1.500000e+00 : f64 : !ocaml.float loc(#loc1)
        %1 = ocaml.constant 2.000000e+00 : f64 : !ocaml.float loc(#loc2)
        %2 = ocaml.constant 3.000000e+00 : f64 : !ocaml.float loc(#loc3)
        %3 = ocaml.binop "*" %1, %2 : !ocaml.float, !ocaml.float -> !ocaml.float loc(#loc2)
        %4 = ocaml.binop "+" %0, %3 : !ocaml.float, !ocaml.float -> !ocaml.float loc(#loc1)
        %5 = ocaml.global "camlFloat_arith" : !ocaml.value loc(#loc4)
        %6 = ocaml.block_set %5[0] = %4 {initialize} : !ocaml.value, !ocaml.float -> !ocaml.unit loc(#loc4)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("float_arith.ml":4:15)
    #loc2 = loc("float_arith.ml":4:22)
    #loc3 = loc("float_arith.ml":4:29)
    #loc4 = loc("float_arith.ml":4:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlFloat_arith__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlFloat_arith : i64 {
        %0 = llvm.mlir.addressof @camlFloat_arith__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlFloat_arith__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlFloat_arith : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func cc_10 @camlFloat_arith__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlFloat_arith.1 : !llvm.ptr
        %5 = llvm.getelementptr %4[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.addrspacecast %5 : !llvm.ptr to !llvm.ptr<1>
        %7 = llvm.mlir.addressof @camlFloat_arith.2 : !llvm.ptr
        %8 = llvm.getelementptr %7[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %9 = llvm.addrspacecast %8 : !llvm.ptr to !llvm.ptr<1>
        %10 = llvm.mlir.addressof @camlFloat_arith.3 : !llvm.ptr
        %11 = llvm.getelementptr %10[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %12 = llvm.addrspacecast %11 : !llvm.ptr to !llvm.ptr<1>
        %13 = llvm.load %9 : !llvm.ptr<1> -> f64
        %14 = llvm.load %12 : !llvm.ptr<1> -> f64
        %15 = llvm.fmul %13, %14 : f64
        %16 = llvm.mlir.constant(16 : i64) : i64
        %17 = llvm.load %1 : !llvm.ptr -> i64
        %18 = llvm.sub %17, %16 : i64
        %19 = llvm.load %3 : !llvm.ptr -> i64
        %20 = llvm.inttoptr %19 : i64 to !llvm.ptr
        %21 = llvm.getelementptr %20[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %22 = llvm.load %21 : !llvm.ptr -> i64
        %23 = llvm.icmp "uge" %18, %22 : i64
        llvm.store %18, %1 : i64, !llvm.ptr
        llvm.cond_br %23, ^bb2, ^bb1
      ^bb1:  // pred: ^bb0
        %24 = llvm.mlir.constant(0 : i64) : i64
        %25 = llvm.mlir.constant(1 : i32) : i32
        %26 = llvm.mlir.constant(3 : i32) : i32
        %27 = llvm.mlir.constant(1 : i64) : i64
        %28 = llvm.load %3 : !llvm.ptr -> i64
        %29 = llvm.mlir.addressof @caml_alloc_small_dispatch : !llvm.ptr
        %30 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %31 = llvm.load %1 : !llvm.ptr -> i64
        %32 = llvm.load %3 : !llvm.ptr -> i64
        %33 = llvm.mlir.constant(0 : i64) : i64
        %34 = llvm.call cc_11 %30(%32, %31, %29, %33, %28, %27, %26, %25, %24) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i64, i32, i32, i64) -> !llvm.struct<(i64, i64, i64)>
        %35 = llvm.extractvalue %34[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %35, %3 : i64, !llvm.ptr
        %36 = llvm.extractvalue %34[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %36, %1 : i64, !llvm.ptr
        %37 = llvm.extractvalue %34[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb2
      ^bb2:  // 2 preds: ^bb0, ^bb1
        %38 = llvm.load %1 : !llvm.ptr -> i64
        %39 = llvm.inttoptr %38 : i64 to !llvm.ptr
        %40 = llvm.mlir.constant(1277 : i64) : i64
        llvm.store %40, %39 : i64, !llvm.ptr
        %41 = llvm.mlir.constant(8 : i64) : i64
        %42 = llvm.add %38, %41 : i64
        %43 = llvm.inline_asm "", "=r,0" %42 : (i64) -> !llvm.ptr<1>
        %44 = llvm.getelementptr %43[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %15, %44 : f64, !llvm.ptr<1>
        %45 = llvm.load %6 : !llvm.ptr<1> -> f64
        %46 = llvm.load %43 : !llvm.ptr<1> -> f64
        %47 = llvm.fadd %45, %46 : f64
        %48 = llvm.mlir.constant(16 : i64) : i64
        %49 = llvm.load %1 : !llvm.ptr -> i64
        %50 = llvm.sub %49, %48 : i64
        %51 = llvm.load %3 : !llvm.ptr -> i64
        %52 = llvm.inttoptr %51 : i64 to !llvm.ptr
        %53 = llvm.getelementptr %52[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %54 = llvm.load %53 : !llvm.ptr -> i64
        %55 = llvm.icmp "uge" %50, %54 : i64
        llvm.store %50, %1 : i64, !llvm.ptr
        llvm.cond_br %55, ^bb4, ^bb3
      ^bb3:  // pred: ^bb2
        %56 = llvm.mlir.constant(0 : i64) : i64
        %57 = llvm.mlir.constant(1 : i32) : i32
        %58 = llvm.mlir.constant(3 : i32) : i32
        %59 = llvm.mlir.constant(1 : i64) : i64
        %60 = llvm.load %3 : !llvm.ptr -> i64
        %61 = llvm.mlir.addressof @caml_alloc_small_dispatch : !llvm.ptr
        %62 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %63 = llvm.load %1 : !llvm.ptr -> i64
        %64 = llvm.load %3 : !llvm.ptr -> i64
        %65 = llvm.mlir.constant(0 : i64) : i64
        %66 = llvm.call cc_11 %62(%64, %63, %61, %65, %60, %59, %58, %57, %56) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i64, i32, i32, i64) -> !llvm.struct<(i64, i64, i64)>
        %67 = llvm.extractvalue %66[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %67, %3 : i64, !llvm.ptr
        %68 = llvm.extractvalue %66[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %68, %1 : i64, !llvm.ptr
        %69 = llvm.extractvalue %66[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb4
      ^bb4:  // 2 preds: ^bb2, ^bb3
        %70 = llvm.load %1 : !llvm.ptr -> i64
        %71 = llvm.inttoptr %70 : i64 to !llvm.ptr
        %72 = llvm.mlir.constant(1277 : i64) : i64
        llvm.store %72, %71 : i64, !llvm.ptr
        %73 = llvm.mlir.constant(8 : i64) : i64
        %74 = llvm.add %70, %73 : i64
        %75 = llvm.inline_asm "", "=r,0" %74 : (i64) -> !llvm.ptr<1>
        %76 = llvm.getelementptr %75[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %47, %76 : f64, !llvm.ptr<1>
        %77 = llvm.mlir.addressof @camlFloat_arith : !llvm.ptr
        %78 = llvm.addrspacecast %77 : !llvm.ptr to !llvm.ptr<1>
        %79 = llvm.getelementptr %78[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %80 = llvm.mlir.addressof @caml_initialize : !llvm.ptr
        %81 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %82 = llvm.load %1 : !llvm.ptr -> i64
        %83 = llvm.load %3 : !llvm.ptr -> i64
        %84 = llvm.mlir.constant(0 : i64) : i64
        %85 = llvm.call cc_11 %81(%83, %82, %80, %84, %79, %75) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %86 = llvm.extractvalue %85[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %86, %3 : i64, !llvm.ptr
        %87 = llvm.extractvalue %85[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %87, %1 : i64, !llvm.ptr
        %88 = llvm.extractvalue %85[2] : !llvm.struct<(i64, i64, i64)>
        %89 = llvm.mlir.constant(1 : i64) : i64
        %90 = llvm.mlir.constant(1 : i64) : i64
        %91 = llvm.load %1 : !llvm.ptr -> i64
        %92 = llvm.load %3 : !llvm.ptr -> i64
        %93 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %94 = llvm.insertvalue %92, %93[0] : !llvm.struct<(i64, i64, i64)>
        %95 = llvm.insertvalue %91, %94[1] : !llvm.struct<(i64, i64, i64)>
        %96 = llvm.insertvalue %90, %95[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %96 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlFloat_arith.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_arith.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_arith.3("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\08@") {addr_space = 0 : i32}
      llvm.func @caml_alloc_small_dispatch()
      llvm.func @caml_c_call()
      llvm.func @caml_initialize()
      llvm.mlir.global external @camlFloat_arith__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_arith__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_arith__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_arith__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Float_arith'
    source_filename = "float_arith.ml"

    @camlFloat_arith__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlFloat_arith__gc_roots = global [2 x ptr] [ptr @camlFloat_arith, ptr null]
    @camlFloat_arith.1 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?"
    @camlFloat_arith.2 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@"
    @camlFloat_arith.3 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\08@"
    @camlFloat_arith__data_begin = global i64 0
    @camlFloat_arith__data_end = global i64 0
    @camlFloat_arith__code_begin = global i64 0
    @camlFloat_arith__code_end = global i64 0

    @camlFloat_arith = alias i64, getelementptr inbounds nuw (i8, ptr @camlFloat_arith__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlFloat_arith__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_arith.2, i64 8) to ptr addrspace(1)), align 8
      %6 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_arith.3, i64 8) to ptr addrspace(1)), align 8
      %7 = fmul double %5, %6
      %8 = load i64, ptr %3, align 4
      %9 = sub i64 %8, 16
      %10 = load i64, ptr %4, align 4
      %11 = inttoptr i64 %10 to ptr
      %12 = getelementptr i8, ptr %11, i32 0
      %13 = load i64, ptr %12, align 4
      %14 = icmp uge i64 %9, %13
      store i64 %9, ptr %3, align 4
      br i1 %14, label %23, label %15

    15:                                               ; preds = %2
      %16 = load i64, ptr %4, align 4
      %17 = load i64, ptr %3, align 4
      %18 = load i64, ptr %4, align 4
      %19 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %18, i64 %17, ptr @caml_alloc_small_dispatch, i64 0, i64 %16, i64 1, i32 3, i32 1, i64 0)
      %20 = extractvalue { i64, i64, i64 } %19, 0
      store i64 %20, ptr %4, align 4
      %21 = extractvalue { i64, i64, i64 } %19, 1
      store i64 %21, ptr %3, align 4
      %22 = extractvalue { i64, i64, i64 } %19, 2
      br label %23

    23:                                               ; preds = %15, %2
      %24 = load i64, ptr %3, align 4
      %25 = inttoptr i64 %24 to ptr
      store i64 1277, ptr %25, align 4
      %26 = add i64 %24, 8
      %27 = call ptr addrspace(1) asm "", "=r,0"(i64 %26)
      %28 = getelementptr i64, ptr addrspace(1) %27, i32 0
      store double %7, ptr addrspace(1) %28, align 8
      %29 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_arith.1, i64 8) to ptr addrspace(1)), align 8
      %30 = load double, ptr addrspace(1) %27, align 8
      %31 = fadd double %29, %30
      %32 = load i64, ptr %3, align 4
      %33 = sub i64 %32, 16
      %34 = load i64, ptr %4, align 4
      %35 = inttoptr i64 %34 to ptr
      %36 = getelementptr i8, ptr %35, i32 0
      %37 = load i64, ptr %36, align 4
      %38 = icmp uge i64 %33, %37
      store i64 %33, ptr %3, align 4
      br i1 %38, label %47, label %39

    39:                                               ; preds = %23
      %40 = load i64, ptr %4, align 4
      %41 = load i64, ptr %3, align 4
      %42 = load i64, ptr %4, align 4
      %43 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %42, i64 %41, ptr @caml_alloc_small_dispatch, i64 0, i64 %40, i64 1, i32 3, i32 1, i64 0)
      %44 = extractvalue { i64, i64, i64 } %43, 0
      store i64 %44, ptr %4, align 4
      %45 = extractvalue { i64, i64, i64 } %43, 1
      store i64 %45, ptr %3, align 4
      %46 = extractvalue { i64, i64, i64 } %43, 2
      br label %47

    47:                                               ; preds = %39, %23
      %48 = load i64, ptr %3, align 4
      %49 = inttoptr i64 %48 to ptr
      store i64 1277, ptr %49, align 4
      %50 = add i64 %48, 8
      %51 = call ptr addrspace(1) asm "", "=r,0"(i64 %50)
      %52 = getelementptr i64, ptr addrspace(1) %51, i32 0
      store double %31, ptr addrspace(1) %52, align 8
      %53 = load i64, ptr %3, align 4
      %54 = load i64, ptr %4, align 4
      %55 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %54, i64 %53, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlFloat_arith to ptr addrspace(1)), ptr addrspace(1) %51)
      %56 = extractvalue { i64, i64, i64 } %55, 0
      store i64 %56, ptr %4, align 4
      %57 = extractvalue { i64, i64, i64 } %55, 1
      store i64 %57, ptr %3, align 4
      %58 = extractvalue { i64, i64, i64 } %55, 2
      %59 = load i64, ptr %3, align 4
      %60 = load i64, ptr %4, align 4
      %61 = insertvalue { i64, i64, i64 } undef, i64 %60, 0
      %62 = insertvalue { i64, i64, i64 } %61, i64 %59, 1
      %63 = insertvalue { i64, i64, i64 } %62, i64 1, 2
      ret { i64, i64, i64 } %63
    }

    declare void @caml_alloc_small_dispatch()

    declare void @caml_c_call()

    declare void @caml_initialize()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "float_arith_run" =
  let t =
    test_compile_and_run ~name:"float_arith_run"
      ~code:
        {|
    external ( +. ) : float -> float -> float = "%addfloat"
    external ( *. ) : float -> float -> float = "%mulfloat"
    external print_float : float -> unit = "print_float"
    let () = print_float (1.5 +. 2.0 *. 3.0)
    |}
  in
  verify_stdout t;
  [%expect {| 7.5 |}]

let%expect_test "float_cmp" =
  let t =
    test_compile ~name:"float_cmp"
      ~code:
        {|
    external ( < ) : float -> float -> bool = "%lessthan"
    external ( <= ) : float -> float -> bool = "%lessequal"
    external ( >= ) : float -> float -> bool = "%greaterequal"
    external ( = ) : float -> float -> bool = "%equal"
    let a = 1.5 < 2.0
    let c = 1.5 <= 2.0
    let d = 2.0 >= 1.5
    let b = 1.5 = 2.0
    |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Float_cmp {
      ocaml.module_block "camlFloat_cmp"(4), "camlFloat_cmp__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 1.500000e+00 : f64 : !ocaml.float loc(#loc1)
        %1 = ocaml.constant 2.000000e+00 : f64 : !ocaml.float loc(#loc2)
        %2 = ocaml.cmp "lt" %0, %1 : !ocaml.float -> !ocaml.bool loc(#loc1)
        %3 = ocaml.global "camlFloat_cmp" : !ocaml.value loc(#loc3)
        %4 = ocaml.block_set %3[0] = %2 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc3)
        %5 = ocaml.constant 1.500000e+00 : f64 : !ocaml.float loc(#loc4)
        %6 = ocaml.constant 2.000000e+00 : f64 : !ocaml.float loc(#loc5)
        %7 = ocaml.cmp "le" %5, %6 : !ocaml.float -> !ocaml.bool loc(#loc4)
        %8 = ocaml.global "camlFloat_cmp" : !ocaml.value loc(#loc6)
        %9 = ocaml.block_set %8[1] = %7 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc6)
        %10 = ocaml.constant 2.000000e+00 : f64 : !ocaml.float loc(#loc7)
        %11 = ocaml.constant 1.500000e+00 : f64 : !ocaml.float loc(#loc8)
        %12 = ocaml.cmp "ge" %10, %11 : !ocaml.float -> !ocaml.bool loc(#loc7)
        %13 = ocaml.global "camlFloat_cmp" : !ocaml.value loc(#loc9)
        %14 = ocaml.block_set %13[2] = %12 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc9)
        %15 = ocaml.constant 1.500000e+00 : f64 : !ocaml.float loc(#loc10)
        %16 = ocaml.constant 2.000000e+00 : f64 : !ocaml.float loc(#loc11)
        %17 = ocaml.cmp "eq" %15, %16 : !ocaml.float -> !ocaml.bool loc(#loc10)
        %18 = ocaml.global "camlFloat_cmp" : !ocaml.value loc(#loc12)
        %19 = ocaml.block_set %18[3] = %17 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc12)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("float_cmp.ml":6:13)
    #loc2 = loc("float_cmp.ml":6:19)
    #loc3 = loc("float_cmp.ml":6:5)
    #loc4 = loc("float_cmp.ml":7:13)
    #loc5 = loc("float_cmp.ml":7:20)
    #loc6 = loc("float_cmp.ml":7:5)
    #loc7 = loc("float_cmp.ml":8:13)
    #loc8 = loc("float_cmp.ml":8:20)
    #loc9 = loc("float_cmp.ml":8:5)
    #loc10 = loc("float_cmp.ml":9:13)
    #loc11 = loc("float_cmp.ml":9:19)
    #loc12 = loc("float_cmp.ml":9:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlFloat_cmp__mlir_block(dense<[4864, 1, 1, 1, 1]> : tensor<5xi64>) {addr_space = 0 : i32} : !llvm.array<5 x i64>
      llvm.mlir.alias external @camlFloat_cmp : i64 {
        %0 = llvm.mlir.addressof @camlFloat_cmp__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlFloat_cmp__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlFloat_cmp : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func cc_10 @camlFloat_cmp__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlFloat_cmp.1 : !llvm.ptr
        %5 = llvm.getelementptr %4[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.addrspacecast %5 : !llvm.ptr to !llvm.ptr<1>
        %7 = llvm.mlir.addressof @camlFloat_cmp.2 : !llvm.ptr
        %8 = llvm.getelementptr %7[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %9 = llvm.addrspacecast %8 : !llvm.ptr to !llvm.ptr<1>
        %10 = llvm.load %6 : !llvm.ptr<1> -> f64
        %11 = llvm.load %9 : !llvm.ptr<1> -> f64
        %12 = llvm.fcmp "olt" %10, %11 : f64
        %13 = llvm.mlir.constant(3 : i64) : i64
        %14 = llvm.mlir.constant(1 : i64) : i64
        %15 = llvm.select %12, %13, %14 : i1, i64
        %16 = llvm.mlir.addressof @camlFloat_cmp : !llvm.ptr
        %17 = llvm.addrspacecast %16 : !llvm.ptr to !llvm.ptr<1>
        %18 = llvm.getelementptr %17[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %15, %18 : i64, !llvm.ptr<1>
        %19 = llvm.mlir.constant(1 : i64) : i64
        %20 = llvm.mlir.addressof @camlFloat_cmp.3 : !llvm.ptr
        %21 = llvm.getelementptr %20[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %22 = llvm.addrspacecast %21 : !llvm.ptr to !llvm.ptr<1>
        %23 = llvm.mlir.addressof @camlFloat_cmp.4 : !llvm.ptr
        %24 = llvm.getelementptr %23[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %25 = llvm.addrspacecast %24 : !llvm.ptr to !llvm.ptr<1>
        %26 = llvm.load %22 : !llvm.ptr<1> -> f64
        %27 = llvm.load %25 : !llvm.ptr<1> -> f64
        %28 = llvm.fcmp "ole" %26, %27 : f64
        %29 = llvm.mlir.constant(3 : i64) : i64
        %30 = llvm.mlir.constant(1 : i64) : i64
        %31 = llvm.select %28, %29, %30 : i1, i64
        %32 = llvm.mlir.addressof @camlFloat_cmp : !llvm.ptr
        %33 = llvm.addrspacecast %32 : !llvm.ptr to !llvm.ptr<1>
        %34 = llvm.getelementptr %33[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %31, %34 : i64, !llvm.ptr<1>
        %35 = llvm.mlir.constant(1 : i64) : i64
        %36 = llvm.mlir.addressof @camlFloat_cmp.5 : !llvm.ptr
        %37 = llvm.getelementptr %36[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %38 = llvm.addrspacecast %37 : !llvm.ptr to !llvm.ptr<1>
        %39 = llvm.mlir.addressof @camlFloat_cmp.6 : !llvm.ptr
        %40 = llvm.getelementptr %39[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %41 = llvm.addrspacecast %40 : !llvm.ptr to !llvm.ptr<1>
        %42 = llvm.load %38 : !llvm.ptr<1> -> f64
        %43 = llvm.load %41 : !llvm.ptr<1> -> f64
        %44 = llvm.fcmp "oge" %42, %43 : f64
        %45 = llvm.mlir.constant(3 : i64) : i64
        %46 = llvm.mlir.constant(1 : i64) : i64
        %47 = llvm.select %44, %45, %46 : i1, i64
        %48 = llvm.mlir.addressof @camlFloat_cmp : !llvm.ptr
        %49 = llvm.addrspacecast %48 : !llvm.ptr to !llvm.ptr<1>
        %50 = llvm.getelementptr %49[2] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %47, %50 : i64, !llvm.ptr<1>
        %51 = llvm.mlir.constant(1 : i64) : i64
        %52 = llvm.mlir.addressof @camlFloat_cmp.7 : !llvm.ptr
        %53 = llvm.getelementptr %52[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %54 = llvm.addrspacecast %53 : !llvm.ptr to !llvm.ptr<1>
        %55 = llvm.mlir.addressof @camlFloat_cmp.8 : !llvm.ptr
        %56 = llvm.getelementptr %55[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %57 = llvm.addrspacecast %56 : !llvm.ptr to !llvm.ptr<1>
        %58 = llvm.load %54 : !llvm.ptr<1> -> f64
        %59 = llvm.load %57 : !llvm.ptr<1> -> f64
        %60 = llvm.fcmp "oeq" %58, %59 : f64
        %61 = llvm.mlir.constant(3 : i64) : i64
        %62 = llvm.mlir.constant(1 : i64) : i64
        %63 = llvm.select %60, %61, %62 : i1, i64
        %64 = llvm.mlir.addressof @camlFloat_cmp : !llvm.ptr
        %65 = llvm.addrspacecast %64 : !llvm.ptr to !llvm.ptr<1>
        %66 = llvm.getelementptr %65[3] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %63, %66 : i64, !llvm.ptr<1>
        %67 = llvm.mlir.constant(1 : i64) : i64
        %68 = llvm.mlir.constant(1 : i64) : i64
        %69 = llvm.load %1 : !llvm.ptr -> i64
        %70 = llvm.load %3 : !llvm.ptr -> i64
        %71 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %72 = llvm.insertvalue %70, %71[0] : !llvm.struct<(i64, i64, i64)>
        %73 = llvm.insertvalue %69, %72[1] : !llvm.struct<(i64, i64, i64)>
        %74 = llvm.insertvalue %68, %73[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %74 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlFloat_cmp.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_cmp.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_cmp.3("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_cmp.4("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_cmp.5("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_cmp.6("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_cmp.7("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_cmp.8("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@") {addr_space = 0 : i32}
      llvm.mlir.global external @camlFloat_cmp__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_cmp__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_cmp__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_cmp__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Float_cmp'
    source_filename = "float_cmp.ml"

    @camlFloat_cmp__mlir_block = global [5 x i64] [i64 4864, i64 1, i64 1, i64 1, i64 1]
    @camlFloat_cmp__gc_roots = global [2 x ptr] [ptr @camlFloat_cmp, ptr null]
    @camlFloat_cmp.1 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?"
    @camlFloat_cmp.2 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@"
    @camlFloat_cmp.3 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?"
    @camlFloat_cmp.4 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@"
    @camlFloat_cmp.5 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@"
    @camlFloat_cmp.6 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?"
    @camlFloat_cmp.7 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?"
    @camlFloat_cmp.8 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@"
    @camlFloat_cmp__data_begin = global i64 0
    @camlFloat_cmp__data_end = global i64 0
    @camlFloat_cmp__code_begin = global i64 0
    @camlFloat_cmp__code_end = global i64 0

    @camlFloat_cmp = alias i64, getelementptr inbounds nuw (i8, ptr @camlFloat_cmp__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlFloat_cmp__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.1, i64 8) to ptr addrspace(1)), align 8
      %6 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.2, i64 8) to ptr addrspace(1)), align 8
      %7 = fcmp olt double %5, %6
      %8 = select i1 %7, i64 3, i64 1
      store i64 %8, ptr addrspace(1) addrspacecast (ptr @camlFloat_cmp to ptr addrspace(1)), align 4
      %9 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.3, i64 8) to ptr addrspace(1)), align 8
      %10 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.4, i64 8) to ptr addrspace(1)), align 8
      %11 = fcmp ole double %9, %10
      %12 = select i1 %11, i64 3, i64 1
      store i64 %12, ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlFloat_cmp to ptr addrspace(1)), i64 8), align 4
      %13 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.5, i64 8) to ptr addrspace(1)), align 8
      %14 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.6, i64 8) to ptr addrspace(1)), align 8
      %15 = fcmp oge double %13, %14
      %16 = select i1 %15, i64 3, i64 1
      store i64 %16, ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlFloat_cmp to ptr addrspace(1)), i64 16), align 4
      %17 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.7, i64 8) to ptr addrspace(1)), align 8
      %18 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.8, i64 8) to ptr addrspace(1)), align 8
      %19 = fcmp oeq double %17, %18
      %20 = select i1 %19, i64 3, i64 1
      store i64 %20, ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlFloat_cmp to ptr addrspace(1)), i64 24), align 4
      %21 = load i64, ptr %3, align 4
      %22 = load i64, ptr %4, align 4
      %23 = insertvalue { i64, i64, i64 } undef, i64 %22, 0
      %24 = insertvalue { i64, i64, i64 } %23, i64 %21, 1
      %25 = insertvalue { i64, i64, i64 } %24, i64 1, 2
      ret { i64, i64, i64 } %25
    }

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "float_cmp_run" =
  let t =
    test_compile_and_run ~name:"float_cmp_run"
      ~code:
        {|
    external ( < ) : float -> float -> bool = "%lessthan"
    external print_int : bool -> unit = "print_int"
    let () = print_int (1.5 < 2.0)
    let () = print_int (2.0 < 1.5)
    |}
  in
  verify_stdout t;
  [%expect {|
    1
    0
    |}]
