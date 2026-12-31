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
        %10 = llvm.call @caml_initialize(%9, %6) : (!llvm.ptr<1>, !llvm.ptr<1>) -> i64
        %11 = llvm.mlir.constant(1 : i64) : i64
        %12 = llvm.mlir.addressof @camlFloat.2 : !llvm.ptr
        %13 = llvm.getelementptr %12[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %14 = llvm.addrspacecast %13 : !llvm.ptr to !llvm.ptr<1>
        %15 = llvm.mlir.addressof @camlFloat : !llvm.ptr
        %16 = llvm.addrspacecast %15 : !llvm.ptr to !llvm.ptr<1>
        %17 = llvm.getelementptr %16[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %18 = llvm.call @caml_initialize(%17, %14) : (!llvm.ptr<1>, !llvm.ptr<1>) -> i64
        %19 = llvm.mlir.constant(1 : i64) : i64
        %20 = llvm.mlir.constant(1 : i64) : i64
        %21 = llvm.load %1 : !llvm.ptr -> i64
        %22 = llvm.load %3 : !llvm.ptr -> i64
        %23 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %24 = llvm.insertvalue %22, %23[0] : !llvm.struct<(i64, i64, i64)>
        %25 = llvm.insertvalue %21, %24[1] : !llvm.struct<(i64, i64, i64)>
        %26 = llvm.insertvalue %20, %25[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %26 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlFloat.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.func @caml_initialize(!llvm.ptr<1>, !llvm.ptr<1>) -> i64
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
      %5 = call i64 @caml_initialize(ptr addrspace(1) addrspacecast (ptr @camlFloat to ptr addrspace(1)), ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat.1, i64 8) to ptr addrspace(1)))
      %6 = call i64 @caml_initialize(ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlFloat to ptr addrspace(1)), i64 8), ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat.2, i64 8) to ptr addrspace(1)))
      %7 = load i64, ptr %3, align 4
      %8 = load i64, ptr %4, align 4
      %9 = insertvalue { i64, i64, i64 } undef, i64 %8, 0
      %10 = insertvalue { i64, i64, i64 } %9, i64 %7, 1
      %11 = insertvalue { i64, i64, i64 } %10, i64 1, 2
      ret { i64, i64, i64 } %11
    }

    declare i64 @caml_initialize(ptr addrspace(1), ptr addrspace(1))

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
        %16 = llvm.load %6 : !llvm.ptr<1> -> f64
        %17 = llvm.fadd %16, %15 : f64
        %18 = llvm.mlir.addressof @camlFloat_arith : !llvm.ptr
        %19 = llvm.addrspacecast %18 : !llvm.ptr to !llvm.ptr<1>
        %20 = llvm.getelementptr %19[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %21 = llvm.mlir.constant(16 : i64) : i64
        %22 = llvm.load %1 : !llvm.ptr -> i64
        %23 = llvm.sub %22, %21 : i64
        %24 = llvm.load %3 : !llvm.ptr -> i64
        %25 = llvm.inttoptr %24 : i64 to !llvm.ptr
        %26 = llvm.getelementptr %25[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %27 = llvm.load %26 : !llvm.ptr -> i64
        %28 = llvm.icmp "uge" %23, %27 : i64
        llvm.store %23, %1 : i64, !llvm.ptr
        llvm.cond_br %28, ^bb2, ^bb1
      ^bb1:  // pred: ^bb0
        %29 = llvm.mlir.constant(0 : i64) : i64
        %30 = llvm.mlir.constant(1 : i32) : i32
        %31 = llvm.mlir.constant(3 : i32) : i32
        %32 = llvm.mlir.constant(1 : i64) : i64
        %33 = llvm.load %3 : !llvm.ptr -> i64
        %34 = llvm.mlir.addressof @caml_alloc_small_dispatch : !llvm.ptr
        %35 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %36 = llvm.load %1 : !llvm.ptr -> i64
        %37 = llvm.load %3 : !llvm.ptr -> i64
        %38 = llvm.mlir.constant(0 : i64) : i64
        %39 = llvm.call cc_11 %35(%37, %36, %34, %38, %33, %32, %31, %30, %29) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i64, i32, i32, i64) -> !llvm.struct<(i64, i64, i64)>
        %40 = llvm.extractvalue %39[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %40, %3 : i64, !llvm.ptr
        %41 = llvm.extractvalue %39[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %41, %1 : i64, !llvm.ptr
        %42 = llvm.extractvalue %39[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb2
      ^bb2:  // 2 preds: ^bb0, ^bb1
        %43 = llvm.load %1 : !llvm.ptr -> i64
        %44 = llvm.inttoptr %43 : i64 to !llvm.ptr
        %45 = llvm.mlir.constant(1277 : i64) : i64
        llvm.store %45, %44 : i64, !llvm.ptr
        %46 = llvm.mlir.constant(8 : i64) : i64
        %47 = llvm.add %43, %46 : i64
        %48 = llvm.inline_asm "", "=r,0" %47 : (i64) -> !llvm.ptr<1>
        %49 = llvm.getelementptr %48[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %17, %49 : f64, !llvm.ptr<1>
        %50 = llvm.call @caml_initialize(%20, %48) : (!llvm.ptr<1>, !llvm.ptr<1>) -> i64
        %51 = llvm.mlir.constant(1 : i64) : i64
        %52 = llvm.mlir.constant(1 : i64) : i64
        %53 = llvm.load %1 : !llvm.ptr -> i64
        %54 = llvm.load %3 : !llvm.ptr -> i64
        %55 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %56 = llvm.insertvalue %54, %55[0] : !llvm.struct<(i64, i64, i64)>
        %57 = llvm.insertvalue %53, %56[1] : !llvm.struct<(i64, i64, i64)>
        %58 = llvm.insertvalue %52, %57[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %58 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlFloat_arith.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_arith.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_arith.3("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\08@") {addr_space = 0 : i32}
      llvm.func @caml_alloc_small_dispatch()
      llvm.func @caml_c_call()
      llvm.func @caml_initialize(!llvm.ptr<1>, !llvm.ptr<1>) -> i64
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
      %8 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlFloat_arith.1, i64 8) to ptr addrspace(1)), align 8
      %9 = fadd double %8, %7
      %10 = load i64, ptr %3, align 4
      %11 = sub i64 %10, 16
      %12 = load i64, ptr %4, align 4
      %13 = inttoptr i64 %12 to ptr
      %14 = getelementptr i8, ptr %13, i32 0
      %15 = load i64, ptr %14, align 4
      %16 = icmp uge i64 %11, %15
      store i64 %11, ptr %3, align 4
      br i1 %16, label %25, label %17

    17:                                               ; preds = %2
      %18 = load i64, ptr %4, align 4
      %19 = load i64, ptr %3, align 4
      %20 = load i64, ptr %4, align 4
      %21 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %20, i64 %19, ptr @caml_alloc_small_dispatch, i64 0, i64 %18, i64 1, i32 3, i32 1, i64 0)
      %22 = extractvalue { i64, i64, i64 } %21, 0
      store i64 %22, ptr %4, align 4
      %23 = extractvalue { i64, i64, i64 } %21, 1
      store i64 %23, ptr %3, align 4
      %24 = extractvalue { i64, i64, i64 } %21, 2
      br label %25

    25:                                               ; preds = %17, %2
      %26 = load i64, ptr %3, align 4
      %27 = inttoptr i64 %26 to ptr
      store i64 1277, ptr %27, align 4
      %28 = add i64 %26, 8
      %29 = call ptr addrspace(1) asm "", "=r,0"(i64 %28)
      %30 = getelementptr i64, ptr addrspace(1) %29, i32 0
      store double %9, ptr addrspace(1) %30, align 8
      %31 = call i64 @caml_initialize(ptr addrspace(1) addrspacecast (ptr @camlFloat_arith to ptr addrspace(1)), ptr addrspace(1) %29)
      %32 = load i64, ptr %3, align 4
      %33 = load i64, ptr %4, align 4
      %34 = insertvalue { i64, i64, i64 } undef, i64 %33, 0
      %35 = insertvalue { i64, i64, i64 } %34, i64 %32, 1
      %36 = insertvalue { i64, i64, i64 } %35, i64 1, 2
      ret { i64, i64, i64 } %36
    }

    declare void @caml_alloc_small_dispatch()

    declare void @caml_c_call()

    declare i64 @caml_initialize(ptr addrspace(1), ptr addrspace(1))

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
