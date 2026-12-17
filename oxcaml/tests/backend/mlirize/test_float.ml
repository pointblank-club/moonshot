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
      llvm.func @camlFloat__entry() -> i64 {
        %0 = llvm.mlir.addressof @camlFloat.1 : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %2 = llvm.mlir.addressof @camlFloat : !llvm.ptr
        %3 = llvm.getelementptr %2[0] : (!llvm.ptr) -> !llvm.ptr, i64
        %4 = llvm.ptrtoint %1 : !llvm.ptr to i64
        llvm.call @caml_initialize(%3, %4) : (!llvm.ptr, i64) -> ()
        %5 = llvm.mlir.constant(1 : i64) : i64
        %6 = llvm.mlir.addressof @camlFloat.2 : !llvm.ptr
        %7 = llvm.getelementptr %6[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %8 = llvm.mlir.addressof @camlFloat : !llvm.ptr
        %9 = llvm.getelementptr %8[1] : (!llvm.ptr) -> !llvm.ptr, i64
        %10 = llvm.ptrtoint %7 : !llvm.ptr to i64
        llvm.call @caml_initialize(%9, %10) : (!llvm.ptr, i64) -> ()
        %11 = llvm.mlir.constant(1 : i64) : i64
        %12 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %12 : i64
      }
      llvm.mlir.global external constant @camlFloat.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.func @caml_initialize(!llvm.ptr, i64)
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
    ; ModuleID = 'float.ml'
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

    define i64 @camlFloat__entry() {
      call void @caml_initialize(ptr @camlFloat, i64 ptrtoint (ptr getelementptr inbounds nuw (i8, ptr @camlFloat.1, i64 8) to i64))
      call void @caml_initialize(ptr getelementptr (i8, ptr @camlFloat, i64 8), i64 ptrtoint (ptr getelementptr inbounds nuw (i8, ptr @camlFloat.2, i64 8) to i64))
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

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
      llvm.func @camlFloat_arith__entry() -> i64 {
        %0 = llvm.mlir.addressof @camlFloat_arith.1 : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %2 = llvm.mlir.addressof @camlFloat_arith.2 : !llvm.ptr
        %3 = llvm.getelementptr %2[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %4 = llvm.mlir.addressof @camlFloat_arith.3 : !llvm.ptr
        %5 = llvm.getelementptr %4[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.load %3 : !llvm.ptr -> f64
        %7 = llvm.load %5 : !llvm.ptr -> f64
        %8 = llvm.fmul %6, %7 : f64
        %9 = llvm.call @caml_copy_double(%8) : (f64) -> i64
        %10 = llvm.inttoptr %9 : i64 to !llvm.ptr
        %11 = llvm.load %1 : !llvm.ptr -> f64
        %12 = llvm.load %10 : !llvm.ptr -> f64
        %13 = llvm.fadd %11, %12 : f64
        %14 = llvm.call @caml_copy_double(%13) : (f64) -> i64
        %15 = llvm.inttoptr %14 : i64 to !llvm.ptr
        %16 = llvm.mlir.addressof @camlFloat_arith : !llvm.ptr
        %17 = llvm.getelementptr %16[0] : (!llvm.ptr) -> !llvm.ptr, i64
        %18 = llvm.ptrtoint %15 : !llvm.ptr to i64
        llvm.call @caml_initialize(%17, %18) : (!llvm.ptr, i64) -> ()
        %19 = llvm.mlir.constant(1 : i64) : i64
        %20 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %20 : i64
      }
      llvm.mlir.global external constant @camlFloat_arith.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_arith.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\00@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_arith.3("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\08@") {addr_space = 0 : i32}
      llvm.func @caml_copy_double(f64) -> i64
      llvm.func @caml_initialize(!llvm.ptr, i64)
      llvm.mlir.global external @camlFloat_arith__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_arith__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_arith__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_arith__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'float_arith.ml'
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

    define i64 @camlFloat_arith__entry() {
      %1 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_arith.2, i64 8), align 8
      %2 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_arith.3, i64 8), align 8
      %3 = fmul double %1, %2
      %4 = call i64 @caml_copy_double(double %3)
      %5 = inttoptr i64 %4 to ptr
      %6 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_arith.1, i64 8), align 8
      %7 = load double, ptr %5, align 8
      %8 = fadd double %6, %7
      %9 = call i64 @caml_copy_double(double %8)
      %10 = inttoptr i64 %9 to ptr
      %11 = ptrtoint ptr %10 to i64
      call void @caml_initialize(ptr @camlFloat_arith, i64 %11)
      ret i64 1
    }

    declare i64 @caml_copy_double(double)

    declare void @caml_initialize(ptr, i64)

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
      llvm.func @camlFloat_cmp__entry() -> i64 {
        %0 = llvm.mlir.addressof @camlFloat_cmp.1 : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %2 = llvm.mlir.addressof @camlFloat_cmp.2 : !llvm.ptr
        %3 = llvm.getelementptr %2[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %4 = llvm.load %1 : !llvm.ptr -> f64
        %5 = llvm.load %3 : !llvm.ptr -> f64
        %6 = llvm.fcmp "olt" %4, %5 : f64
        %7 = llvm.mlir.constant(3 : i64) : i64
        %8 = llvm.mlir.constant(1 : i64) : i64
        %9 = llvm.select %6, %7, %8 : i1, i64
        %10 = llvm.mlir.addressof @camlFloat_cmp : !llvm.ptr
        %11 = llvm.getelementptr %10[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %9, %11 : i64, !llvm.ptr
        %12 = llvm.mlir.constant(1 : i64) : i64
        %13 = llvm.mlir.addressof @camlFloat_cmp.3 : !llvm.ptr
        %14 = llvm.getelementptr %13[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %15 = llvm.mlir.addressof @camlFloat_cmp.4 : !llvm.ptr
        %16 = llvm.getelementptr %15[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %17 = llvm.load %14 : !llvm.ptr -> f64
        %18 = llvm.load %16 : !llvm.ptr -> f64
        %19 = llvm.fcmp "ole" %17, %18 : f64
        %20 = llvm.mlir.constant(3 : i64) : i64
        %21 = llvm.mlir.constant(1 : i64) : i64
        %22 = llvm.select %19, %20, %21 : i1, i64
        %23 = llvm.mlir.addressof @camlFloat_cmp : !llvm.ptr
        %24 = llvm.getelementptr %23[1] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %22, %24 : i64, !llvm.ptr
        %25 = llvm.mlir.constant(1 : i64) : i64
        %26 = llvm.mlir.addressof @camlFloat_cmp.5 : !llvm.ptr
        %27 = llvm.getelementptr %26[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %28 = llvm.mlir.addressof @camlFloat_cmp.6 : !llvm.ptr
        %29 = llvm.getelementptr %28[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %30 = llvm.load %27 : !llvm.ptr -> f64
        %31 = llvm.load %29 : !llvm.ptr -> f64
        %32 = llvm.fcmp "oge" %30, %31 : f64
        %33 = llvm.mlir.constant(3 : i64) : i64
        %34 = llvm.mlir.constant(1 : i64) : i64
        %35 = llvm.select %32, %33, %34 : i1, i64
        %36 = llvm.mlir.addressof @camlFloat_cmp : !llvm.ptr
        %37 = llvm.getelementptr %36[2] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %35, %37 : i64, !llvm.ptr
        %38 = llvm.mlir.constant(1 : i64) : i64
        %39 = llvm.mlir.addressof @camlFloat_cmp.7 : !llvm.ptr
        %40 = llvm.getelementptr %39[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %41 = llvm.mlir.addressof @camlFloat_cmp.8 : !llvm.ptr
        %42 = llvm.getelementptr %41[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %43 = llvm.load %40 : !llvm.ptr -> f64
        %44 = llvm.load %42 : !llvm.ptr -> f64
        %45 = llvm.fcmp "oeq" %43, %44 : f64
        %46 = llvm.mlir.constant(3 : i64) : i64
        %47 = llvm.mlir.constant(1 : i64) : i64
        %48 = llvm.select %45, %46, %47 : i1, i64
        %49 = llvm.mlir.addressof @camlFloat_cmp : !llvm.ptr
        %50 = llvm.getelementptr %49[3] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %48, %50 : i64, !llvm.ptr
        %51 = llvm.mlir.constant(1 : i64) : i64
        %52 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %52 : i64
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
    ; ModuleID = 'float_cmp.ml'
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

    define i64 @camlFloat_cmp__entry() {
      %1 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.1, i64 8), align 8
      %2 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.2, i64 8), align 8
      %3 = fcmp olt double %1, %2
      %4 = select i1 %3, i64 3, i64 1
      store i64 %4, ptr @camlFloat_cmp, align 4
      %5 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.3, i64 8), align 8
      %6 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.4, i64 8), align 8
      %7 = fcmp ole double %5, %6
      %8 = select i1 %7, i64 3, i64 1
      store i64 %8, ptr getelementptr (i8, ptr @camlFloat_cmp, i64 8), align 4
      %9 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.5, i64 8), align 8
      %10 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.6, i64 8), align 8
      %11 = fcmp oge double %9, %10
      %12 = select i1 %11, i64 3, i64 1
      store i64 %12, ptr getelementptr (i8, ptr @camlFloat_cmp, i64 16), align 4
      %13 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.7, i64 8), align 8
      %14 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_cmp.8, i64 8), align 8
      %15 = fcmp oeq double %13, %14
      %16 = select i1 %15, i64 3, i64 1
      store i64 %16, ptr getelementptr (i8, ptr @camlFloat_cmp, i64 24), align 4
      ret i64 1
    }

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
