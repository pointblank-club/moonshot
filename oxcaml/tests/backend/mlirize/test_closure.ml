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
      llvm.func @camlClosure_capture__entry() -> i64 {
        %0 = llvm.mlir.addressof @camlClosure_capture__make_adder_5_closure : !llvm.ptr
        %1 = llvm.mlir.addressof @camlClosure_capture : !llvm.ptr
        %2 = llvm.getelementptr %1[0] : (!llvm.ptr) -> !llvm.ptr, i64
        %3 = llvm.ptrtoint %0 : !llvm.ptr to i64
        llvm.call @caml_initialize(%2, %3) : (!llvm.ptr, i64) -> ()
        %4 = llvm.mlir.constant(1 : i64) : i64
        %5 = llvm.mlir.constant(5 : i64) : i64
        %6 = llvm.mlir.constant(3 : i64) : i64
        %7 = llvm.call @camlClosure_capture__make_adder_5(%6) : (i64) -> !llvm.ptr
        %8 = llvm.ptrtoint %7 : !llvm.ptr to i64
        %9 = llvm.mlir.addressof @caml_state : !llvm.ptr
        %10 = llvm.load %9 : !llvm.ptr -> !llvm.ptr
        %11 = llvm.getelementptr %10[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %12 = llvm.load %11 : !llvm.ptr -> i64
        %13 = llvm.ptrtoint %10 : !llvm.ptr to i64
        %14 = llvm.call @caml_apply1(%13, %12, %5, %8) : (i64, i64, i64, i64) -> !llvm.struct<(i64, i64, i64)>
        llvm.inline_asm has_side_effects "", "~{rbp}"  : () -> ()
        %15 = llvm.extractvalue %14[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %15, %11 : i64, !llvm.ptr
        %16 = llvm.extractvalue %14[2] : !llvm.struct<(i64, i64, i64)>
        %17 = llvm.mlir.addressof @camlClosure_capture : !llvm.ptr
        %18 = llvm.getelementptr %17[1] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %16, %18 : i64, !llvm.ptr
        %19 = llvm.mlir.constant(1 : i64) : i64
        %20 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %20 : i64
      }
      llvm.func @caml_initialize(!llvm.ptr, i64)
      llvm.func @caml_apply1(i64, i64, i64, i64) -> !llvm.struct<(i64, i64, i64)>
      llvm.mlir.global external thread_local @caml_state() {addr_space = 0 : i32} : !llvm.ptr
      llvm.func @camlClosure_capture__make_adder_5(%arg0: i64) -> !llvm.ptr {
        %0 = llvm.mlir.addressof @camlClosure_capture__fun_13_abi : !llvm.ptr
        %1 = llvm.mlir.constant(108086391056891909 : i64) : i64
        %2 = llvm.mlir.constant(3 : i64) : i64
        %3 = llvm.mlir.constant(247 : i32) : i32
        %4 = llvm.call @caml_alloc(%2, %3) : (i64, i32) -> !llvm.ptr
        %5 = llvm.getelementptr %4[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %0, %5 : !llvm.ptr, !llvm.ptr
        %6 = llvm.getelementptr %4[1] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %1, %6 : i64, !llvm.ptr
        %7 = llvm.getelementptr %4[2] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %arg0, %7 : i64, !llvm.ptr
        llvm.return %4 : !llvm.ptr
      }
      llvm.func @camlClosure_capture__fun_13_abi(%arg0: i64, %arg1: i64, %arg2: i64, %arg3: i64) -> !llvm.struct<(i64, i64, i64)> {
        %0 = llvm.inttoptr %arg0 : i64 to !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %2 = llvm.inttoptr %arg3 : i64 to !llvm.ptr
        %3 = llvm.call @camlClosure_capture__fun_13(%arg2, %2) : (i64, !llvm.ptr) -> i64
        %4 = llvm.load %1 : !llvm.ptr -> i64
        %5 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %6 = llvm.insertvalue %arg0, %5[0] : !llvm.struct<(i64, i64, i64)>
        %7 = llvm.insertvalue %4, %6[1] : !llvm.struct<(i64, i64, i64)>
        %8 = llvm.insertvalue %3, %7[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %8 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @caml_alloc(i64, i32) -> !llvm.ptr
      llvm.func @camlClosure_capture__fun_13(%arg0: i64, %arg1: !llvm.ptr) -> i64 {
        %0 = llvm.getelementptr %arg1[2] : (!llvm.ptr) -> !llvm.ptr, i64
        %1 = llvm.load %0 : !llvm.ptr -> i64
        %2 = llvm.add %arg0, %1 : i64
        %3 = llvm.mlir.constant(1 : i64) : i64
        %4 = llvm.sub %2, %3 : i64
        llvm.return %4 : i64
      }
      llvm.func @camlClosure_capture__make_adder_5_abi(%arg0: i64, %arg1: i64, %arg2: i64, %arg3: i64) -> !llvm.struct<(i64, i64, i64)> {
        %0 = llvm.inttoptr %arg0 : i64 to !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %2 = llvm.call @camlClosure_capture__make_adder_5(%arg2) : (i64) -> !llvm.ptr
        %3 = llvm.load %1 : !llvm.ptr -> i64
        %4 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %5 = llvm.ptrtoint %2 : !llvm.ptr to i64
        %6 = llvm.insertvalue %arg0, %4[0] : !llvm.struct<(i64, i64, i64)>
        %7 = llvm.insertvalue %3, %6[1] : !llvm.struct<(i64, i64, i64)>
        %8 = llvm.insertvalue %5, %7[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %8 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external @camlClosure_capture__make_adder_5_closure_block() {addr_space = 0 : i32} : !llvm.struct<(i64, ptr, i64)> {
        %0 = llvm.mlir.addressof @camlClosure_capture__make_adder_5_abi : !llvm.ptr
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
    ; ModuleID = 'closure_static.ml'
    source_filename = "closure_static.ml"

    @camlClosure_static__mlir_block = global [4 x i64] [i64 3840, i64 1, i64 1, i64 1]
    @camlClosure_static__gc_roots = global [2 x ptr] [ptr @camlClosure_static, ptr null]
    @camlClosure_static__add_5_closure_block = global { i64, ptr, i64, ptr } { i64 4087, ptr @caml_curry2, i64 180143985094819847, ptr @camlClosure_static__add_5_abi }
    @caml_state = external thread_local global ptr
    @camlClosure_static__apply_9_closure_block = global { i64, ptr, i64 } { i64 3063, ptr @camlClosure_static__apply_9_abi, i64 108086391056891909 }
    @camlClosure_static__data_begin = global i64 0
    @camlClosure_static__data_end = global i64 0
    @camlClosure_static__code_begin = global i64 0
    @camlClosure_static__code_end = global i64 0

    @camlClosure_static = alias i64, getelementptr inbounds nuw (i8, ptr @camlClosure_static__mlir_block, i64 8)
    @camlClosure_static__add_5_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlClosure_static__add_5_closure_block, i64 8)
    @camlClosure_static__apply_9_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlClosure_static__apply_9_closure_block, i64 8)

    define i64 @camlClosure_static__entry() {
      call void @caml_initialize(ptr @camlClosure_static, i64 ptrtoint (ptr @camlClosure_static__add_5_closure to i64))
      call void @caml_initialize(ptr getelementptr (i8, ptr @camlClosure_static, i64 8), i64 ptrtoint (ptr @camlClosure_static__apply_9_closure to i64))
      %1 = call i64 @camlClosure_static__apply_9(ptr @camlClosure_static__add_5_closure)
      store i64 %1, ptr getelementptr (i8, ptr @camlClosure_static, i64 16), align 4
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

    define i64 @camlClosure_static__add_5(i64 %0, i64 %1) {
      %3 = add i64 %0, %1
      %4 = sub i64 %3, 1
      ret i64 %4
    }

    define ocamlcc { i64, i64, i64 } @camlClosure_static__add_5_abi(i64 %0, i64 %1, i64 %2, i64 %3, i64 %4) {
      %6 = inttoptr i64 %0 to ptr
      %7 = getelementptr i8, ptr %6, i32 8
      store i64 %1, ptr %7, align 4
      %8 = call i64 @camlClosure_static__add_5(i64 %2, i64 %3)
      %9 = load i64, ptr %7, align 4
      %10 = insertvalue { i64, i64, i64 } undef, i64 %0, 0
      %11 = insertvalue { i64, i64, i64 } %10, i64 %9, 1
      %12 = insertvalue { i64, i64, i64 } %11, i64 %8, 2
      ret { i64, i64, i64 } %12
    }

    declare ocamlcc { i64, i64, i64 } @caml_curry2(i64, i64, i64, i64)

    define i64 @camlClosure_static__apply_9(ptr %0) {
      %2 = ptrtoint ptr %0 to i64
      %3 = load ptr, ptr @caml_state, align 8
      %4 = getelementptr i8, ptr %3, i32 8
      %5 = load i64, ptr %4, align 4
      %6 = ptrtoint ptr %3 to i64
      %7 = call ocamlcc { i64, i64, i64 } @caml_apply2(i64 %6, i64 %5, i64 3, i64 5, i64 %2)
      call void asm sideeffect "", "~{rbp}"()
      %8 = extractvalue { i64, i64, i64 } %7, 1
      store i64 %8, ptr %4, align 4
      %9 = extractvalue { i64, i64, i64 } %7, 2
      ret i64 %9
    }

    declare ocamlcc { i64, i64, i64 } @caml_apply2(i64, i64, i64, i64, i64)

    define ocamlcc { i64, i64, i64 } @camlClosure_static__apply_9_abi(i64 %0, i64 %1, i64 %2, i64 %3) {
      %5 = inttoptr i64 %0 to ptr
      %6 = getelementptr i8, ptr %5, i32 8
      store i64 %1, ptr %6, align 4
      %7 = inttoptr i64 %2 to ptr
      %8 = call i64 @camlClosure_static__apply_9(ptr %7)
      %9 = load i64, ptr %6, align 4
      %10 = insertvalue { i64, i64, i64 } undef, i64 %0, 0
      %11 = insertvalue { i64, i64, i64 } %10, i64 %9, 1
      %12 = insertvalue { i64, i64, i64 } %11, i64 %8, 2
      ret { i64, i64, i64 } %12
    }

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
