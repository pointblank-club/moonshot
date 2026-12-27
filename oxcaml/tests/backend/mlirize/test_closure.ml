open Helpers

let%expect_test "closure capturing a variable" =
  let t =
    test_compile ~name:"closure_capture"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    let make_adder (n : int) = fun x -> x + n
    let res = (make_adder 1) 2
    |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc6 = loc("closure_capture.ml":3:32)
    #loc7 = loc("closure_capture.ml":3:41)
    ocaml.module @Closure_capture {
      ocaml.module_block "camlClosure_capture"(2), "camlClosure_capture__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlClosure_capture__make_adder_5_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlClosure_capture" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
        %4 = ocaml.constant 2 : !ocaml.int loc(#loc2)
        %5 = ocaml.constant 1 : !ocaml.int loc(#loc3)
        %6 = ocaml.call "make_adder"("camlClosure_capture__make_adder_5") (%5) : (!ocaml.int) -> !ocaml.closure loc(#loc4)
        %7 = ocaml.apply %6(%4) : !ocaml.closure, (!ocaml.int) -> !ocaml.int loc(#loc4)
        %8 = ocaml.global "camlClosure_capture" : !ocaml.value loc(#loc5)
        %9 = ocaml.block_set %8[1] = %7 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc5)
      } loc(#loc)
      ocaml.function @make_adder("camlClosure_capture__make_adder_5") : (!ocaml.int) -> !ocaml.closure {
      ^bb0(%arg0: !ocaml.int loc("closure_capture.ml":3:32)):
        %0 = ocaml.closures ["camlClosure_capture__fun_13"](%arg0) : (!ocaml.int) -> !ocaml.closure loc(#loc6)
        ocaml.return %0 : !ocaml.closure loc(#loc6)
      } loc(#loc6)
      ocaml.function @camlClosure_capture__fun_13("camlClosure_capture__fun_13") : (!ocaml.int, !ocaml.closure) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.int loc("closure_capture.ml":3:41), %arg1: !ocaml.closure loc("closure_capture.ml":3:41)):
        %0 = ocaml.closure_field %arg1[2] : !ocaml.closure -> !ocaml.int loc(#loc7)
        %1 = ocaml.binop "+" %arg0, %0 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc7)
        ocaml.return %1 : !ocaml.int loc(#loc7)
      } loc(#loc7)
      ocaml.static_closure "camlClosure_capture__make_adder_5_closure" = "camlClosure_capture__make_adder_5" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("closure_capture.ml":3:5)
    #loc2 = loc("closure_capture.ml":4:30)
    #loc3 = loc("closure_capture.ml":4:27)
    #loc4 = loc("closure_capture.ml":4:15)
    #loc5 = loc("closure_capture.ml":4:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlClosure_capture__mlir_block(dense<[2816, 1, 1]> : tensor<3xi64>) {addr_space = 0 : i32} : !llvm.array<3 x i64>
      llvm.mlir.alias external @camlClosure_capture : i64 {
        %0 = llvm.mlir.addressof @camlClosure_capture__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlClosure_capture__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlClosure_capture : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func cc_10 @camlClosure_capture__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlClosure_capture__make_adder_5_closure : !llvm.ptr
        %5 = llvm.addrspacecast %4 : !llvm.ptr to !llvm.ptr<1>
        %6 = llvm.mlir.addressof @camlClosure_capture : !llvm.ptr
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
        %19 = llvm.mlir.constant(5 : i64) : i64
        %20 = llvm.mlir.constant(3 : i64) : i64
        %21 = llvm.load %1 : !llvm.ptr -> i64
        %22 = llvm.load %3 : !llvm.ptr -> i64
        %23 = llvm.call cc_10 @camlClosure_capture__make_adder_5(%22, %21, %20) : (i64, i64, i64) -> !llvm.struct<(i64, i64, ptr<1>)>
        %24 = llvm.extractvalue %23[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %24, %3 : i64, !llvm.ptr
        %25 = llvm.extractvalue %23[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %25, %1 : i64, !llvm.ptr
        %26 = llvm.extractvalue %23[2] : !llvm.struct<(i64, i64, ptr<1>)>
        %27 = llvm.getelementptr %26[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %28 = llvm.load %27 : !llvm.ptr<1> -> i64
        %29 = llvm.mlir.constant(56 : i64) : i64
        %30 = llvm.ashr %28, %29 : i64
        %31 = llvm.mlir.constant(1 : i64) : i64
        %32 = llvm.icmp "eq" %30, %31 : i64
        llvm.cond_br %32, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        %33 = llvm.getelementptr %26[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %34 = llvm.load %33 : !llvm.ptr<1> -> !llvm.ptr
        %35 = llvm.load %1 : !llvm.ptr -> i64
        %36 = llvm.load %3 : !llvm.ptr -> i64
        %37 = llvm.call cc_10 %34(%36, %35, %19, %26) : !llvm.ptr, (i64, i64, i64, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %38 = llvm.extractvalue %37[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %38, %3 : i64, !llvm.ptr
        %39 = llvm.extractvalue %37[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %39, %1 : i64, !llvm.ptr
        %40 = llvm.extractvalue %37[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb3(%40 : i64)
      ^bb2:  // pred: ^bb0
        %41 = llvm.mlir.addressof @caml_apply1 : !llvm.ptr
        %42 = llvm.load %1 : !llvm.ptr -> i64
        %43 = llvm.load %3 : !llvm.ptr -> i64
        %44 = llvm.call cc_10 %41(%43, %42, %19, %26) : !llvm.ptr, (i64, i64, i64, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %45 = llvm.extractvalue %44[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %45, %3 : i64, !llvm.ptr
        %46 = llvm.extractvalue %44[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %46, %1 : i64, !llvm.ptr
        %47 = llvm.extractvalue %44[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb3(%47 : i64)
      ^bb3(%48: i64):  // 2 preds: ^bb1, ^bb2
        %49 = llvm.mlir.addressof @camlClosure_capture : !llvm.ptr
        %50 = llvm.addrspacecast %49 : !llvm.ptr to !llvm.ptr<1>
        %51 = llvm.getelementptr %50[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %48, %51 : i64, !llvm.ptr<1>
        %52 = llvm.mlir.constant(1 : i64) : i64
        %53 = llvm.mlir.constant(1 : i64) : i64
        %54 = llvm.load %1 : !llvm.ptr -> i64
        %55 = llvm.load %3 : !llvm.ptr -> i64
        %56 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %57 = llvm.insertvalue %55, %56[0] : !llvm.struct<(i64, i64, i64)>
        %58 = llvm.insertvalue %54, %57[1] : !llvm.struct<(i64, i64, i64)>
        %59 = llvm.insertvalue %53, %58[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %59 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @caml_initialize()
      llvm.func @caml_c_call()
      llvm.func @caml_apply1()
      llvm.func cc_10 @camlClosure_capture__make_adder_5(%arg0: i64, %arg1: i64, %arg2: i64) -> !llvm.struct<(i64, i64, ptr<1>)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlClosure_capture__fun_13 : !llvm.ptr
        %5 = llvm.mlir.constant(108086391056891909 : i64) : i64
        %6 = llvm.mlir.constant(32 : i64) : i64
        %7 = llvm.load %1 : !llvm.ptr -> i64
        %8 = llvm.sub %7, %6 : i64
        %9 = llvm.load %3 : !llvm.ptr -> i64
        %10 = llvm.inttoptr %9 : i64 to !llvm.ptr
        %11 = llvm.getelementptr %10[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %12 = llvm.load %11 : !llvm.ptr -> i64
        %13 = llvm.icmp "uge" %8, %12 : i64
        llvm.store %8, %1 : i64, !llvm.ptr
        llvm.cond_br %13, ^bb2, ^bb1
      ^bb1:  // pred: ^bb0
        %14 = llvm.mlir.constant(0 : i64) : i64
        %15 = llvm.mlir.constant(1 : i32) : i32
        %16 = llvm.mlir.constant(3 : i32) : i32
        %17 = llvm.mlir.constant(3 : i64) : i64
        %18 = llvm.load %3 : !llvm.ptr -> i64
        %19 = llvm.mlir.addressof @caml_alloc_small_dispatch : !llvm.ptr
        %20 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %21 = llvm.load %1 : !llvm.ptr -> i64
        %22 = llvm.load %3 : !llvm.ptr -> i64
        %23 = llvm.mlir.constant(0 : i64) : i64
        %24 = llvm.call cc_11 %20(%22, %21, %19, %23, %18, %17, %16, %15, %14) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i64, i32, i32, i64) -> !llvm.struct<(i64, i64, i64)>
        %25 = llvm.extractvalue %24[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %25, %3 : i64, !llvm.ptr
        %26 = llvm.extractvalue %24[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %26, %1 : i64, !llvm.ptr
        %27 = llvm.extractvalue %24[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb2
      ^bb2:  // 2 preds: ^bb0, ^bb1
        %28 = llvm.load %1 : !llvm.ptr -> i64
        %29 = llvm.inttoptr %28 : i64 to !llvm.ptr
        %30 = llvm.mlir.constant(3319 : i64) : i64
        llvm.store %30, %29 : i64, !llvm.ptr
        %31 = llvm.mlir.constant(8 : i64) : i64
        %32 = llvm.add %28, %31 : i64
        %33 = llvm.inline_asm "", "=r,0" %32 : (i64) -> !llvm.ptr<1>
        %34 = llvm.getelementptr %33[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %4, %34 : !llvm.ptr, !llvm.ptr<1>
        %35 = llvm.getelementptr %33[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %5, %35 : i64, !llvm.ptr<1>
        %36 = llvm.getelementptr %33[2] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %arg2, %36 : i64, !llvm.ptr<1>
        %37 = llvm.load %1 : !llvm.ptr -> i64
        %38 = llvm.load %3 : !llvm.ptr -> i64
        %39 = llvm.mlir.undef : !llvm.struct<(i64, i64, ptr<1>)>
        %40 = llvm.insertvalue %38, %39[0] : !llvm.struct<(i64, i64, ptr<1>)>
        %41 = llvm.insertvalue %37, %40[1] : !llvm.struct<(i64, i64, ptr<1>)>
        %42 = llvm.insertvalue %33, %41[2] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.return %42 : !llvm.struct<(i64, i64, ptr<1>)>
      }
      llvm.func @caml_alloc_small_dispatch()
      llvm.func cc_10 @camlClosure_capture__fun_13(%arg0: i64, %arg1: i64, %arg2: i64, %arg3: !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.getelementptr %arg3[2] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %5 = llvm.load %4 : !llvm.ptr<1> -> i64
        %6 = llvm.add %arg2, %5 : i64
        %7 = llvm.mlir.constant(1 : i64) : i64
        %8 = llvm.sub %6, %7 : i64
        %9 = llvm.load %1 : !llvm.ptr -> i64
        %10 = llvm.load %3 : !llvm.ptr -> i64
        %11 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %12 = llvm.insertvalue %10, %11[0] : !llvm.struct<(i64, i64, i64)>
        %13 = llvm.insertvalue %9, %12[1] : !llvm.struct<(i64, i64, i64)>
        %14 = llvm.insertvalue %8, %13[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %14 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlClosure_capture__make_adder_5_closure_block() {addr_space = 0 : i32} : !llvm.struct<(i64, ptr, i64)> {
        %0 = llvm.mlir.addressof @camlClosure_capture__make_adder_5 : !llvm.ptr
        %1 = llvm.mlir.constant(108086391056891909 : i64) : i64
        %2 = llvm.mlir.constant(3063 : i64) : i64
        %3 = llvm.mlir.undef : !llvm.struct<(i64, ptr, i64)>
        %4 = llvm.insertvalue %2, %3[0] : !llvm.struct<(i64, ptr, i64)>
        %5 = llvm.insertvalue %0, %4[1] : !llvm.struct<(i64, ptr, i64)>
        %6 = llvm.insertvalue %1, %5[2] : !llvm.struct<(i64, ptr, i64)>
        llvm.return %6 : !llvm.struct<(i64, ptr, i64)>
      }
      llvm.mlir.alias external @camlClosure_capture__make_adder_5_closure : i64 {
        %0 = llvm.mlir.addressof @camlClosure_capture__make_adder_5_closure_block : !llvm.ptr
        %1 = llvm.getelementptr %0[1] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlClosure_capture__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlClosure_capture__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlClosure_capture__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlClosure_capture__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}]

let%expect_test "top-level function used as a value" =
  let t =
    test_compile ~name:"closure_static"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    let add x y = x + y
    let apply (f : int -> int -> int) = f 1 2
    let res = apply add
    |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc6 = loc("closure_static.ml":3:19)
    #loc7 = loc("closure_static.ml":4:41)
    ocaml.module @Closure_static {
      ocaml.module_block "camlClosure_static"(3), "camlClosure_static__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlClosure_static__add_5_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlClosure_static" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
        %4 = ocaml.closure_symbol "camlClosure_static__apply_9_closure" : !ocaml.closure loc(#loc2)
        %5 = ocaml.coerce %4 : !ocaml.closure -> !ocaml.value loc(#loc2)
        %6 = ocaml.global "camlClosure_static" : !ocaml.value loc(#loc2)
        %7 = ocaml.block_set %6[1] = %5 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc2)
        %8 = ocaml.closure_symbol "camlClosure_static__add_5_closure" : !ocaml.closure loc(#loc3)
        %9 = ocaml.call "apply"("camlClosure_static__apply_9") (%8) : (!ocaml.closure) -> !ocaml.int loc(#loc4)
        %10 = ocaml.global "camlClosure_static" : !ocaml.value loc(#loc5)
        %11 = ocaml.block_set %10[2] = %9 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc5)
      } loc(#loc)
      ocaml.function @add("camlClosure_static__add_5") : (!ocaml.int, !ocaml.int) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.int loc("closure_static.ml":3:19), %arg1: !ocaml.int loc("closure_static.ml":3:19)):
        %0 = ocaml.binop "+" %arg0, %arg1 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc6)
        ocaml.return %0 : !ocaml.int loc(#loc6)
      } loc(#loc6)
      ocaml.static_closure "camlClosure_static__add_5_closure" = "camlClosure_static__add_5" loc(#loc1)
      ocaml.function @apply("camlClosure_static__apply_9") : (!ocaml.closure) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.closure loc("closure_static.ml":4:41)):
        %0 = ocaml.constant 1 : !ocaml.int loc(#loc8)
        %1 = ocaml.constant 2 : !ocaml.int loc(#loc9)
        %2 = ocaml.apply %arg0(%0, %1) : !ocaml.closure, (!ocaml.int, !ocaml.int) -> !ocaml.int loc(#loc7)
        ocaml.return %2 : !ocaml.int loc(#loc7)
      } loc(#loc7)
      ocaml.static_closure "camlClosure_static__apply_9_closure" = "camlClosure_static__apply_9" loc(#loc2)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("closure_static.ml":3:5)
    #loc2 = loc("closure_static.ml":4:5)
    #loc3 = loc("closure_static.ml":5:21)
    #loc4 = loc("closure_static.ml":5:15)
    #loc5 = loc("closure_static.ml":5:5)
    #loc8 = loc("closure_static.ml":4:43)
    #loc9 = loc("closure_static.ml":4:45)
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Closure_static'
    source_filename = "closure_static.ml"

    @camlClosure_static__mlir_block = global [4 x i64] [i64 3840, i64 1, i64 1, i64 1]
    @camlClosure_static__gc_roots = global [2 x ptr] [ptr @camlClosure_static, ptr null]
    @camlClosure_static__add_5_closure_block = constant { i64, ptr, i64, ptr } { i64 4087, ptr @caml_curry2, i64 180143985094819847, ptr @camlClosure_static__add_5 }
    @camlClosure_static__apply_9_closure_block = constant { i64, ptr, i64 } { i64 3063, ptr @camlClosure_static__apply_9, i64 108086391056891909 }
    @camlClosure_static__data_begin = global i64 0
    @camlClosure_static__data_end = global i64 0
    @camlClosure_static__code_begin = global i64 0
    @camlClosure_static__code_end = global i64 0

    @camlClosure_static = alias i64, getelementptr inbounds nuw (i8, ptr @camlClosure_static__mlir_block, i64 8)
    @camlClosure_static__add_5_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlClosure_static__add_5_closure_block, i64 8)
    @camlClosure_static__apply_9_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlClosure_static__apply_9_closure_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlClosure_static__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %6, i64 %5, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlClosure_static to ptr addrspace(1)), ptr addrspace(1) addrspacecast (ptr @camlClosure_static__add_5_closure to ptr addrspace(1)))
      %8 = extractvalue { i64, i64, i64 } %7, 0
      store i64 %8, ptr %4, align 4
      %9 = extractvalue { i64, i64, i64 } %7, 1
      store i64 %9, ptr %3, align 4
      %10 = extractvalue { i64, i64, i64 } %7, 2
      %11 = load i64, ptr %3, align 4
      %12 = load i64, ptr %4, align 4
      %13 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %12, i64 %11, ptr @caml_initialize, i64 0, ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlClosure_static to ptr addrspace(1)), i64 8), ptr addrspace(1) addrspacecast (ptr @camlClosure_static__apply_9_closure to ptr addrspace(1)))
      %14 = extractvalue { i64, i64, i64 } %13, 0
      store i64 %14, ptr %4, align 4
      %15 = extractvalue { i64, i64, i64 } %13, 1
      store i64 %15, ptr %3, align 4
      %16 = extractvalue { i64, i64, i64 } %13, 2
      %17 = load i64, ptr %3, align 4
      %18 = load i64, ptr %4, align 4
      %19 = call ocamlcc { i64, i64, i64 } @camlClosure_static__apply_9(i64 %18, i64 %17, ptr addrspace(1) addrspacecast (ptr @camlClosure_static__add_5_closure to ptr addrspace(1)))
      %20 = extractvalue { i64, i64, i64 } %19, 0
      store i64 %20, ptr %4, align 4
      %21 = extractvalue { i64, i64, i64 } %19, 1
      store i64 %21, ptr %3, align 4
      %22 = extractvalue { i64, i64, i64 } %19, 2
      store i64 %22, ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlClosure_static to ptr addrspace(1)), i64 16), align 4
      %23 = load i64, ptr %3, align 4
      %24 = load i64, ptr %4, align 4
      %25 = insertvalue { i64, i64, i64 } undef, i64 %24, 0
      %26 = insertvalue { i64, i64, i64 } %25, i64 %23, 1
      %27 = insertvalue { i64, i64, i64 } %26, i64 1, 2
      ret { i64, i64, i64 } %27
    }

    declare void @caml_initialize()

    declare void @caml_c_call()

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlClosure_static__add_5(i64 %0, i64 %1, i64 %2, i64 %3) #0 gc "statepoint-example" {
      %5 = alloca i64, i64 1, align 8
      %6 = alloca i64, i64 1, align 8
      store i64 %0, ptr %6, align 4
      store i64 %1, ptr %5, align 4
      %7 = add i64 %2, %3
      %8 = sub i64 %7, 1
      %9 = load i64, ptr %5, align 4
      %10 = load i64, ptr %6, align 4
      %11 = insertvalue { i64, i64, i64 } undef, i64 %10, 0
      %12 = insertvalue { i64, i64, i64 } %11, i64 %9, 1
      %13 = insertvalue { i64, i64, i64 } %12, i64 %8, 2
      ret { i64, i64, i64 } %13
    }

    declare void @caml_curry2()

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlClosure_static__apply_9(i64 %0, i64 %1, ptr addrspace(1) %2) #0 gc "statepoint-example" {
      %4 = alloca i64, i64 1, align 8
      %5 = alloca i64, i64 1, align 8
      store i64 %0, ptr %5, align 4
      store i64 %1, ptr %4, align 4
      %6 = getelementptr i64, ptr addrspace(1) %2, i32 1
      %7 = load i64, ptr addrspace(1) %6, align 4
      %8 = ashr i64 %7, 56
      %9 = icmp eq i64 %8, 2
      br i1 %9, label %10, label %19

    10:                                               ; preds = %3
      %11 = getelementptr i64, ptr addrspace(1) %2, i32 2
      %12 = load ptr, ptr addrspace(1) %11, align 8
      %13 = load i64, ptr %4, align 4
      %14 = load i64, ptr %5, align 4
      %15 = call ocamlcc { i64, i64, i64 } %12(i64 %14, i64 %13, i64 3, i64 5, ptr addrspace(1) %2)
      %16 = extractvalue { i64, i64, i64 } %15, 0
      store i64 %16, ptr %5, align 4
      %17 = extractvalue { i64, i64, i64 } %15, 1
      store i64 %17, ptr %4, align 4
      %18 = extractvalue { i64, i64, i64 } %15, 2
      br label %26

    19:                                               ; preds = %3
      %20 = load i64, ptr %4, align 4
      %21 = load i64, ptr %5, align 4
      %22 = call ocamlcc { i64, i64, i64 } @caml_apply2(i64 %21, i64 %20, i64 3, i64 5, ptr addrspace(1) %2)
      %23 = extractvalue { i64, i64, i64 } %22, 0
      store i64 %23, ptr %5, align 4
      %24 = extractvalue { i64, i64, i64 } %22, 1
      store i64 %24, ptr %4, align 4
      %25 = extractvalue { i64, i64, i64 } %22, 2
      br label %26

    26:                                               ; preds = %10, %19
      %27 = phi i64 [ %25, %19 ], [ %18, %10 ]
      %28 = load i64, ptr %4, align 4
      %29 = load i64, ptr %5, align 4
      %30 = insertvalue { i64, i64, i64 } undef, i64 %29, 0
      %31 = insertvalue { i64, i64, i64 } %30, i64 %28, 1
      %32 = insertvalue { i64, i64, i64 } %31, i64 %27, 2
      ret { i64, i64, i64 } %32
    }

    declare void @caml_apply2()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "mutually recursive closures" =
  let t =
    test_compile ~name:"closure_rec"
      ~code:
        {|
    external ( - ) : int -> int -> int = "%subint"
    external ( = ) : int -> int -> bool = "%equal"
    let parity (step : int) (n : int) =
      let rec even n = if n = 0 then true else odd (n - step)
      and odd n = if n = 0 then false else even (n - step) in
      even n
    |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc2 = loc("closure_rec.ml":5:7)
    #loc4 = loc("closure_rec.ml":5:24)
    #loc10 = loc("closure_rec.ml":6:19)
    ocaml.module @Closure_rec {
      ocaml.module_block "camlClosure_rec"(1), "camlClosure_rec__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlClosure_rec__parity_6_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlClosure_rec" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
      } loc(#loc)
      ocaml.function @parity("camlClosure_rec__parity_6") : (!ocaml.int, !ocaml.int) -> !ocaml.bool {
      ^bb0(%arg0: !ocaml.int loc("closure_rec.ml":5:7), %arg1: !ocaml.int loc("closure_rec.ml":5:7)):
        %0:2 = ocaml.closures ["camlClosure_rec__even_10", "camlClosure_rec__odd_11"](%arg0) : (!ocaml.int) -> (!ocaml.closure, !ocaml.closure) loc(#loc2)
        %1 = ocaml.call "camlClosure_rec__even_10"("camlClosure_rec__even_10") (%arg1, %0#0) : (!ocaml.int, !ocaml.closure) -> !ocaml.bool loc(#loc3)
        ocaml.return %1 : !ocaml.bool loc(#loc2)
      } loc(#loc2)
      ocaml.function @camlClosure_rec__even_10("camlClosure_rec__even_10") : (!ocaml.int, !ocaml.closure) -> !ocaml.bool {
      ^bb0(%arg0: !ocaml.int loc("closure_rec.ml":5:24), %arg1: !ocaml.closure loc("closure_rec.ml":5:24)):
        %0 = ocaml.closure_field %arg1[5] : !ocaml.closure -> !ocaml.int loc(#loc4)
        %1 = ocaml.closure_offset %arg1[3] : !ocaml.closure -> !ocaml.closure loc(#loc4)
        %2 = ocaml.constant 0 : !ocaml.int loc(#loc5)
        %3 = ocaml.cmp "eq" %arg0, %2 : !ocaml.int -> !ocaml.bool loc(#loc6)
        %4 = ocaml.if_then_else %3 : !ocaml.bool -> !ocaml.bool then {
          %5 = ocaml.constant 1 : !ocaml.bool loc(#loc7)
          ocaml.yield %5 : !ocaml.bool loc(#loc4)
        } else {
          %5 = ocaml.binop "-" %arg0, %0 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc8)
          %6 = ocaml.call "camlClosure_rec__odd_11"("camlClosure_rec__odd_11") (%5, %1) : (!ocaml.int, !ocaml.closure) -> !ocaml.bool loc(#loc9)
          ocaml.yield %6 : !ocaml.bool loc(#loc4)
        } loc(#loc4)
        ocaml.return %4 : !ocaml.bool loc(#loc4)
      } loc(#loc4)
      ocaml.function @camlClosure_rec__odd_11("camlClosure_rec__odd_11") : (!ocaml.int, !ocaml.closure) -> !ocaml.bool {
      ^bb0(%arg0: !ocaml.int loc("closure_rec.ml":6:19), %arg1: !ocaml.closure loc("closure_rec.ml":6:19)):
        %0 = ocaml.closure_field %arg1[2] : !ocaml.closure -> !ocaml.int loc(#loc10)
        %1 = ocaml.closure_offset %arg1[-3] : !ocaml.closure -> !ocaml.closure loc(#loc10)
        %2 = ocaml.constant 0 : !ocaml.int loc(#loc11)
        %3 = ocaml.cmp "eq" %arg0, %2 : !ocaml.int -> !ocaml.bool loc(#loc12)
        %4 = ocaml.if_then_else %3 : !ocaml.bool -> !ocaml.bool then {
          %5 = ocaml.constant 0 : !ocaml.bool loc(#loc13)
          ocaml.yield %5 : !ocaml.bool loc(#loc10)
        } else {
          %5 = ocaml.binop "-" %arg0, %0 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc14)
          %6 = ocaml.call "camlClosure_rec__even_10"("camlClosure_rec__even_10") (%5, %1) : (!ocaml.int, !ocaml.closure) -> !ocaml.bool loc(#loc15)
          ocaml.yield %6 : !ocaml.bool loc(#loc10)
        } loc(#loc10)
        ocaml.return %4 : !ocaml.bool loc(#loc10)
      } loc(#loc10)
      ocaml.static_closure "camlClosure_rec__parity_6_closure" = "camlClosure_rec__parity_6" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("closure_rec.ml":4:5)
    #loc3 = loc("closure_rec.ml":7:7)
    #loc5 = loc("closure_rec.ml":5:31)
    #loc6 = loc("closure_rec.ml":5:27)
    #loc7 = loc("closure_rec.ml":5:38)
    #loc8 = loc("closure_rec.ml":5:52)
    #loc9 = loc("closure_rec.ml":5:48)
    #loc11 = loc("closure_rec.ml":6:26)
    #loc12 = loc("closure_rec.ml":6:22)
    #loc13 = loc("closure_rec.ml":6:33)
    #loc14 = loc("closure_rec.ml":6:49)
    #loc15 = loc("closure_rec.ml":6:44)
    |}]

let%expect_test "function cases" =
  let t =
    test_compile ~name:"closure_cases"
      ~code:{|
    let f = function 0 -> 1 | n -> n
    |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc2 = loc("closure_cases.ml":2:13)
    ocaml.module @Closure_cases {
      ocaml.module_block "camlClosure_cases"(1), "camlClosure_cases__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlClosure_cases__f_4_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlClosure_cases" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
      } loc(#loc)
      ocaml.function @f("camlClosure_cases__f_4") : (!ocaml.int) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.int loc("closure_cases.ml":2:13)):
        %0 = ocaml.constant 0 : !ocaml.int loc(#loc3)
        %1 = ocaml.cmp "eq" %arg0, %0 : !ocaml.int -> !ocaml.bool loc(#loc3)
        %2 = ocaml.if_then_else %1 : !ocaml.bool -> !ocaml.bool then {
          %4 = ocaml.constant 1 : !ocaml.bool loc(#loc2)
          ocaml.yield %4 : !ocaml.bool loc(#loc2)
        } else {
          %4 = ocaml.constant 0 : !ocaml.bool loc(#loc2)
          ocaml.yield %4 : !ocaml.bool loc(#loc2)
        } loc(#loc2)
        %3 = ocaml.if_then_else %2 : !ocaml.bool -> !ocaml.int then {
          %4 = ocaml.constant 1 : !ocaml.int loc(#loc4)
          ocaml.yield %4 : !ocaml.int loc(#loc2)
        } else {
          ocaml.yield %arg0 : !ocaml.int loc(#loc2)
        } loc(#loc2)
        ocaml.return %3 : !ocaml.int loc(#loc2)
      } loc(#loc2)
      ocaml.static_closure "camlClosure_cases__f_4_closure" = "camlClosure_cases__f_4" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("closure_cases.ml":2:5)
    #loc3 = loc("closure_cases.ml":2:22)
    #loc4 = loc("closure_cases.ml":2:27)
    |}]

let%expect_test "optional parameters with a default" =
  let t =
    test_compile ~name:"closure_optional"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    let add ?(step = 1) x = x + step
    |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc2 = loc("closure_optional.ml":3:29)
    ocaml.module @Closure_optional {
      ocaml.module_block "camlClosure_optional"(1), "camlClosure_optional__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlClosure_optional__add_5_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlClosure_optional" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
      } loc(#loc)
      ocaml.function @add("camlClosure_optional__add_5") : (!ocaml.value, !ocaml.int) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.value loc("closure_optional.ml":3:29), %arg1: !ocaml.int loc("closure_optional.ml":3:29)):
        %0 = ocaml.is_int %arg0 : !ocaml.value -> !ocaml.bool loc(#loc3)
        %1 = ocaml.if_then_else %0 : !ocaml.bool -> !ocaml.int then {
          %3 = ocaml.constant 1 : !ocaml.int loc(#loc4)
          ocaml.yield %3 : !ocaml.int loc(#loc3)
        } else {
          %3 = ocaml.block_get %arg0[0] : !ocaml.value -> !ocaml.int loc(#loc3)
          ocaml.yield %3 : !ocaml.int loc(#loc3)
        } loc(#loc3)
        %2 = ocaml.binop "+" %arg1, %1 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc2)
        ocaml.return %2 : !ocaml.int loc(#loc2)
      } loc(#loc2)
      ocaml.static_closure "camlClosure_optional__add_5_closure" = "camlClosure_optional__add_5" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("closure_optional.ml":3:5)
    #loc3 = loc("closure_optional.ml":3:13)
    #loc4 = loc("closure_optional.ml":3:22)
    |}]

let%expect_test "closures and native code calling each other" =
  let t =
    test_compile_and_run_stdlib ~name:"closure_native"
      ~code:
        {|
    let pr n = print_int n; print_newline ()
    let add x y = x + y
    let make_counter start =
      let r = ref start in
      fun () -> incr r; !r
    let () =
      let k = 10 in
      Array.iter (fun x -> pr (x + k)) [| 1; 2; 3 |];
      Array.iter pr (Array.map (add 100) [| 1; 2 |]);
      pr (Array.fold_left add 0 [| 1; 2; 3; 4 |]);
      pr (Array.fold_left ( * ) 1 [| 1; 2; 3; 4 |]);
      let a = [| 5; 3; 9; 1 |] in
      Array.sort (fun x y -> x - y) a;
      Array.iter pr a;
      let total = ref 0 in
      Array.iteri (fun i x -> total := !total + (i * x)) [| 1; 2; 3 |];
      pr !total;
      Array.iter print_endline (Array.map string_of_int [| 7; 8 |]);
      let c = make_counter 10 in
      ignore (c ());
      pr (c ())
    |}
  in
  verify_stdout t;
  [%expect
    {|
    11
    12
    13
    101
    102
    10
    24
    1
    3
    5
    9
    8
    7
    8
    12
    |}]

let%expect_test "partial and over-application" =
  let t =
    test_compile_and_run_stdlib ~name:"closure_apply"
      ~code:
        {|
    let pr n = print_int n; print_newline ()
    let compose (f : int -> int) (g : int -> int) x = f (g x)
    let twice (f : int -> int) = compose f f
    let () =
      let add3 a b c = a + b + c in
      let p = add3 1 in
      let q = p 2 in
      pr (q 3);
      pr (twice (fun x -> x * 3) 7);
      pr (Sys.opaque_identity compose (fun x -> x + 1) (fun x -> x * 2) 20);
      let sub ~x ~y = x - y in
      let from_ten = sub ~x:10 in
      let minus_one = sub ~y:1 in
      pr (from_ten ~y:3);
      pr (minus_one ~x:10);
      let base = 3 in
      let rec even n = if n = 0 then true else odd (n - base + 2)
      and odd n = if n = 0 then false else even (n - base + 2) in
      pr (if even 10 then 1 else 0);
      pr (if odd 7 then 1 else 0);
      let rec fact n = if n <= 1 then 1 else n * fact (n - 1) in
      pr (fact 10)
    |}
  in
  verify_stdout t;
  [%expect {|
    6
    63
    41
    7
    9
    1
    1
    3628800
    |}]

let%expect_test "polymorphic functions and module block closures" =
  let t =
    test_compile_and_run_stdlib ~name:"closure_poly"
      ~code:
        {|
    let pr n = print_int n; print_newline ()
    let base = 100
    let rec map f = function [] -> [] | x :: l -> f x :: map f l
    let rec sum = function [] -> 0 | x :: l -> x + sum l
    let pair x y = (x, y)
    let add ?(step = 1) x = x + step
    let classify = function 0 -> "zero" | 1 -> "one" | _ -> "many"
    let add_base x = x + base
    external plus : int -> int -> int = "%addint"
    let () =
      pr (sum (map (fun x -> x * 2) [1; 2; 3]));
      pr (fst (pair 7 "x"));
      pr (add 1);
      pr (add ~step:10 1);
      List.iter print_endline (map classify [1; 0; 5]);
      pr (List.fold_left plus 0 [1; 2; 3]);
      pr ((Sys.opaque_identity add_base) 1);
      let k = 3 in
      let f = function Some x -> x + k | None -> k in
      pr (f (Some 1) + f None)
    |}
  in
  verify_stdout t;
  [%expect
    {|
    12
    7
    2
    11
    one
    zero
    many
    6
    101
    7
    |}]

let%expect_test "values live across calls into native code" =
  let t =
    test_compile_and_run_stdlib ~name:"closure_native_loop"
      ~code:
        {|
    let concat_all n =
      let words = List.map Bytes.of_string ["I"; "AM"; "A"; "FISH"] in
      let sep = Bytes.of_string " " in
      for _ = 1 to n do
        ignore (Sys.opaque_identity (Bytes.concat sep words))
      done;
      print_endline (Bytes.to_string (Bytes.concat sep words))
    let () = concat_all 3
    |}
  in
  verify_stdout t;
  [%expect {| I AM A FISH |}]

let%expect_test "closures of functions with more than nine parameters" =
  let t =
    test_compile_and_run_stdlib ~name:"closure_many_params"
      ~code:
        {|
    let sum a b c d e f g h i j k l m n o p q =
      a + b + c + d + e + f + g + h + i + j + k + l + m + n + o + p + q
    let scale k =
      fun a b c d e f g h i j l -> k * (a + b + c + d + e + f + g + h + i + j + l)
    let mix a b c d e f g h i j (k : float) l = float_of_int (a + l) +. k
    let apply11 f = f 1 2 3 4 5 6 7 8 9 10 11
    let () =
      let partial = (Sys.opaque_identity sum) 1 2 3 in
      print_int (partial 4 5 6 7 8 9 10 11 12 13 14 15 16 17);
      print_newline ();
      print_int (apply11 (Sys.opaque_identity (scale 2)));
      print_newline ();
      print_float ((Sys.opaque_identity mix) 1 2 3 4 5 6 7 8 9 10 0.5 20);
      print_newline ()
    |}
  in
  verify_stdout t;
  [%expect {|
    153
    132
    21.5
    |}]
