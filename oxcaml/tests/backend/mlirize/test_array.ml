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
      llvm.func @camlInt_array_constant__entry() -> i64 {
        %0 = llvm.mlir.constant(3 : i64) : i64
        %1 = llvm.mlir.constant(5 : i64) : i64
        %2 = llvm.mlir.constant(7 : i64) : i64
        %3 = llvm.mlir.constant(3 : i64) : i64
        %4 = llvm.mlir.constant(0 : i32) : i32
        %5 = llvm.call @caml_alloc(%3, %4) : (i64, i32) -> !llvm.ptr
        %6 = llvm.getelementptr %5[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %0, %6 : i64, !llvm.ptr
        %7 = llvm.getelementptr %5[1] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %1, %7 : i64, !llvm.ptr
        %8 = llvm.getelementptr %5[2] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %2, %8 : i64, !llvm.ptr
        %9 = llvm.mlir.addressof @camlInt_array_constant : !llvm.ptr
        %10 = llvm.getelementptr %9[0] : (!llvm.ptr) -> !llvm.ptr, i64
        %11 = llvm.ptrtoint %5 : !llvm.ptr to i64
        llvm.call @caml_initialize(%10, %11) : (!llvm.ptr, i64) -> ()
        %12 = llvm.mlir.constant(1 : i64) : i64
        %13 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %13 : i64
      }
      llvm.func @caml_alloc(i64, i32) -> !llvm.ptr
      llvm.func @caml_initialize(!llvm.ptr, i64)
      llvm.mlir.global external @camlInt_array_constant__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlInt_array_constant__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlInt_array_constant__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlInt_array_constant__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'int_array_constant.ml'
    source_filename = "int_array_constant.ml"

    @camlInt_array_constant__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlInt_array_constant__gc_roots = global [2 x ptr] [ptr @camlInt_array_constant, ptr null]
    @camlInt_array_constant__data_begin = global i64 0
    @camlInt_array_constant__data_end = global i64 0
    @camlInt_array_constant__code_begin = global i64 0
    @camlInt_array_constant__code_end = global i64 0

    @camlInt_array_constant = alias i64, getelementptr inbounds nuw (i8, ptr @camlInt_array_constant__mlir_block, i64 8)

    define i64 @camlInt_array_constant__entry() {
      %1 = call ptr @caml_alloc(i64 3, i32 0)
      %2 = getelementptr i64, ptr %1, i32 0
      store i64 3, ptr %2, align 4
      %3 = getelementptr i64, ptr %1, i32 1
      store i64 5, ptr %3, align 4
      %4 = getelementptr i64, ptr %1, i32 2
      store i64 7, ptr %4, align 4
      %5 = ptrtoint ptr %1 to i64
      call void @caml_initialize(ptr @camlInt_array_constant, i64 %5)
      ret i64 1
    }

    declare ptr @caml_alloc(i64, i32)

    declare void @caml_initialize(ptr, i64)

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
      llvm.func @camlEmpty_array_constant__entry() -> i64 {
        %0 = llvm.mlir.constant(0 : i64) : i64
        %1 = llvm.mlir.constant(0 : i32) : i32
        %2 = llvm.call @caml_alloc(%0, %1) : (i64, i32) -> !llvm.ptr
        %3 = llvm.mlir.addressof @camlEmpty_array_constant : !llvm.ptr
        %4 = llvm.getelementptr %3[0] : (!llvm.ptr) -> !llvm.ptr, i64
        %5 = llvm.ptrtoint %2 : !llvm.ptr to i64
        llvm.call @caml_initialize(%4, %5) : (!llvm.ptr, i64) -> ()
        %6 = llvm.mlir.constant(1 : i64) : i64
        %7 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %7 : i64
      }
      llvm.func @caml_alloc(i64, i32) -> !llvm.ptr
      llvm.func @caml_initialize(!llvm.ptr, i64)
      llvm.mlir.global external @camlEmpty_array_constant__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlEmpty_array_constant__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlEmpty_array_constant__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlEmpty_array_constant__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'empty_array_constant.ml'
    source_filename = "empty_array_constant.ml"

    @camlEmpty_array_constant__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlEmpty_array_constant__gc_roots = global [2 x ptr] [ptr @camlEmpty_array_constant, ptr null]
    @camlEmpty_array_constant__data_begin = global i64 0
    @camlEmpty_array_constant__data_end = global i64 0
    @camlEmpty_array_constant__code_begin = global i64 0
    @camlEmpty_array_constant__code_end = global i64 0

    @camlEmpty_array_constant = alias i64, getelementptr inbounds nuw (i8, ptr @camlEmpty_array_constant__mlir_block, i64 8)

    define i64 @camlEmpty_array_constant__entry() {
      %1 = call ptr @caml_alloc(i64 0, i32 0)
      %2 = ptrtoint ptr %1 to i64
      call void @caml_initialize(ptr @camlEmpty_array_constant, i64 %2)
      ret i64 1
    }

    declare ptr @caml_alloc(i64, i32)

    declare void @caml_initialize(ptr, i64)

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
      llvm.func @camlArray_get_set_length__entry() -> i64 {
        %0 = llvm.mlir.addressof @camlArray_get_set_length__test_8_closure : !llvm.ptr
        %1 = llvm.mlir.addressof @camlArray_get_set_length : !llvm.ptr
        %2 = llvm.getelementptr %1[0] : (!llvm.ptr) -> !llvm.ptr, i64
        %3 = llvm.ptrtoint %0 : !llvm.ptr to i64
        llvm.call @caml_initialize(%2, %3) : (!llvm.ptr, i64) -> ()
        %4 = llvm.mlir.constant(1 : i64) : i64
        %5 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %5 : i64
      }
      llvm.func @caml_initialize(!llvm.ptr, i64)
      llvm.func @camlArray_get_set_length__test_8(%arg0: i64) -> i64 {
        %0 = llvm.mlir.constant(21 : i64) : i64
        %1 = llvm.mlir.constant(41 : i64) : i64
        %2 = llvm.mlir.constant(2 : i64) : i64
        %3 = llvm.mlir.constant(0 : i32) : i32
        %4 = llvm.call @caml_alloc(%2, %3) : (i64, i32) -> !llvm.ptr
        %5 = llvm.getelementptr %4[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %0, %5 : i64, !llvm.ptr
        %6 = llvm.getelementptr %4[1] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %1, %6 : i64, !llvm.ptr
        %7 = llvm.getelementptr %4[-1] : (!llvm.ptr) -> !llvm.ptr, i64
        %8 = llvm.load %7 : !llvm.ptr -> i64
        %9 = llvm.mlir.constant(9 : i64) : i64
        %10 = llvm.lshr %8, %9 : i64
        %11 = llvm.mlir.constant(1 : i64) : i64
        %12 = llvm.or %10, %11 : i64
        %13 = llvm.mlir.constant(1 : i64) : i64
        %14 = llvm.getelementptr %4[-1] : (!llvm.ptr) -> !llvm.ptr, i64
        %15 = llvm.load %14 : !llvm.ptr -> i64
        %16 = llvm.mlir.constant(9 : i64) : i64
        %17 = llvm.lshr %15, %16 : i64
        %18 = llvm.mlir.constant(1 : i64) : i64
        %19 = llvm.or %17, %18 : i64
        %20 = llvm.mlir.constant(1 : i64) : i64
        %21 = llvm.icmp "sge" %13, %20 : i64
        %22 = llvm.mlir.constant(3 : i64) : i64
        %23 = llvm.mlir.constant(1 : i64) : i64
        %24 = llvm.select %21, %22, %23 : i1, i64
        %25 = llvm.mlir.constant(3 : i64) : i64
        %26 = llvm.icmp "eq" %24, %25 : i64
        llvm.cond_br %26, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        %27 = llvm.icmp "slt" %13, %19 : i64
        %28 = llvm.mlir.constant(3 : i64) : i64
        %29 = llvm.mlir.constant(1 : i64) : i64
        %30 = llvm.select %27, %28, %29 : i1, i64
        llvm.br ^bb3(%30 : i64)
      ^bb2:  // pred: ^bb0
        %31 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb3(%31 : i64)
      ^bb3(%32: i64):  // 2 preds: ^bb1, ^bb2
        %33 = llvm.mlir.constant(3 : i64) : i64
        %34 = llvm.icmp "eq" %32, %33 : i64
        llvm.cond_br %34, ^bb4, ^bb5
      ^bb4:  // pred: ^bb3
        %35 = llvm.mlir.constant(1 : i64) : i64
        %36 = llvm.lshr %13, %35 : i64
        %37 = llvm.getelementptr %4[%36] : (!llvm.ptr, i64) -> !llvm.ptr, i64
        %38 = llvm.load %37 : !llvm.ptr -> i64
        llvm.br ^bb6(%38 : i64)
      ^bb5:  // pred: ^bb3
        %39 = llvm.ptrtoint %4 : !llvm.ptr to i64
        %40 = llvm.mlir.addressof @caml_state : !llvm.ptr
        %41 = llvm.load %40 : !llvm.ptr -> !llvm.ptr
        %42 = llvm.ptrtoint %41 : !llvm.ptr to i64
        %43 = llvm.getelementptr %41[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %44 = llvm.load %43 : !llvm.ptr -> !llvm.ptr
        %45 = llvm.ptrtoint %44 : !llvm.ptr to i64
        %46 = llvm.mlir.addressof @caml_array_get : !llvm.ptr
        %47 = llvm.mlir.constant(0 : i64) : i64
        %48 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %49 = llvm.call %48(%42, %45, %46, %47, %39, %13) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i64) -> i64
        llvm.br ^bb6(%49 : i64)
      ^bb6(%50: i64):  // 2 preds: ^bb4, ^bb5
        %51 = llvm.mlir.constant(3 : i64) : i64
        %52 = llvm.add %50, %12 : i64
        %53 = llvm.mlir.constant(1 : i64) : i64
        %54 = llvm.sub %52, %53 : i64
        %55 = llvm.getelementptr %4[-1] : (!llvm.ptr) -> !llvm.ptr, i64
        %56 = llvm.load %55 : !llvm.ptr -> i64
        %57 = llvm.mlir.constant(9 : i64) : i64
        %58 = llvm.lshr %56, %57 : i64
        %59 = llvm.mlir.constant(1 : i64) : i64
        %60 = llvm.or %58, %59 : i64
        %61 = llvm.mlir.constant(1 : i64) : i64
        %62 = llvm.icmp "sge" %51, %61 : i64
        %63 = llvm.mlir.constant(3 : i64) : i64
        %64 = llvm.mlir.constant(1 : i64) : i64
        %65 = llvm.select %62, %63, %64 : i1, i64
        %66 = llvm.mlir.constant(3 : i64) : i64
        %67 = llvm.icmp "eq" %65, %66 : i64
        llvm.cond_br %67, ^bb7, ^bb8
      ^bb7:  // pred: ^bb6
        %68 = llvm.icmp "slt" %51, %60 : i64
        %69 = llvm.mlir.constant(3 : i64) : i64
        %70 = llvm.mlir.constant(1 : i64) : i64
        %71 = llvm.select %68, %69, %70 : i1, i64
        llvm.br ^bb9(%71 : i64)
      ^bb8:  // pred: ^bb6
        %72 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb9(%72 : i64)
      ^bb9(%73: i64):  // 2 preds: ^bb7, ^bb8
        %74 = llvm.mlir.constant(3 : i64) : i64
        %75 = llvm.icmp "eq" %73, %74 : i64
        llvm.cond_br %75, ^bb10, ^bb11
      ^bb10:  // pred: ^bb9
        %76 = llvm.mlir.constant(1 : i64) : i64
        %77 = llvm.lshr %51, %76 : i64
        %78 = llvm.getelementptr %4[%77] : (!llvm.ptr, i64) -> !llvm.ptr, i64
        llvm.store %54, %78 : i64, !llvm.ptr
        %79 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb12(%79 : i64)
      ^bb11:  // pred: ^bb9
        %80 = llvm.ptrtoint %4 : !llvm.ptr to i64
        %81 = llvm.mlir.addressof @caml_state : !llvm.ptr
        %82 = llvm.load %81 : !llvm.ptr -> !llvm.ptr
        %83 = llvm.ptrtoint %82 : !llvm.ptr to i64
        %84 = llvm.getelementptr %82[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %85 = llvm.load %84 : !llvm.ptr -> !llvm.ptr
        %86 = llvm.ptrtoint %85 : !llvm.ptr to i64
        %87 = llvm.mlir.addressof @caml_array_set : !llvm.ptr
        %88 = llvm.mlir.constant(0 : i64) : i64
        %89 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %90 = llvm.call %89(%83, %86, %87, %88, %80, %51, %54) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i64, i64) -> i64
        llvm.br ^bb12(%90 : i64)
      ^bb12(%91: i64):  // 2 preds: ^bb10, ^bb11
        llvm.return %91 : i64
      }
      llvm.func @caml_alloc(i64, i32) -> !llvm.ptr
      llvm.func @caml_array_get(i64, i64) -> i64
      llvm.mlir.global external thread_local @caml_state() {addr_space = 0 : i32} : !llvm.ptr
      llvm.func @caml_c_call(i64, i64, !llvm.ptr, i64) -> i64
      llvm.func @caml_array_set(i64, i64, i64) -> i64
      llvm.func @camlArray_get_set_length__test_8_abi(%arg0: i64, %arg1: i64, %arg2: i64, %arg3: i64) -> !llvm.struct<(i64, i64, i64)> {
        %0 = llvm.inttoptr %arg0 : i64 to !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %2 = llvm.call @camlArray_get_set_length__test_8(%arg2) : (i64) -> i64
        %3 = llvm.load %1 : !llvm.ptr -> i64
        %4 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %5 = llvm.insertvalue %arg0, %4[0] : !llvm.struct<(i64, i64, i64)>
        %6 = llvm.insertvalue %3, %5[1] : !llvm.struct<(i64, i64, i64)>
        %7 = llvm.insertvalue %2, %6[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %7 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external @camlArray_get_set_length__test_8_closure_block() {addr_space = 0 : i32} : !llvm.struct<(i64, ptr, i64)> {
        %0 = llvm.mlir.addressof @camlArray_get_set_length__test_8_abi : !llvm.ptr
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
    ; ModuleID = 'array_get_set_length.ml'
    source_filename = "array_get_set_length.ml"

    @camlArray_get_set_length__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlArray_get_set_length__gc_roots = global [2 x ptr] [ptr @camlArray_get_set_length, ptr null]
    @caml_state = external thread_local global ptr
    @camlArray_get_set_length__test_8_closure_block = global { i64, ptr, i64 } { i64 3063, ptr @camlArray_get_set_length__test_8_abi, i64 108086391056891909 }
    @camlArray_get_set_length__data_begin = global i64 0
    @camlArray_get_set_length__data_end = global i64 0
    @camlArray_get_set_length__code_begin = global i64 0
    @camlArray_get_set_length__code_end = global i64 0

    @camlArray_get_set_length = alias i64, getelementptr inbounds nuw (i8, ptr @camlArray_get_set_length__mlir_block, i64 8)
    @camlArray_get_set_length__test_8_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlArray_get_set_length__test_8_closure_block, i64 8)

    define i64 @camlArray_get_set_length__entry() {
      call void @caml_initialize(ptr @camlArray_get_set_length, i64 ptrtoint (ptr @camlArray_get_set_length__test_8_closure to i64))
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

    define i64 @camlArray_get_set_length__test_8(i64 %0) {
      %2 = call ptr @caml_alloc(i64 2, i32 0)
      %3 = getelementptr i64, ptr %2, i32 0
      store i64 21, ptr %3, align 4
      %4 = getelementptr i64, ptr %2, i32 1
      store i64 41, ptr %4, align 4
      %5 = getelementptr i64, ptr %2, i32 -1
      %6 = load i64, ptr %5, align 4
      %7 = lshr i64 %6, 9
      %8 = or i64 %7, 1
      %9 = getelementptr i64, ptr %2, i32 -1
      %10 = load i64, ptr %9, align 4
      %11 = lshr i64 %10, 9
      %12 = or i64 %11, 1
      br i1 true, label %13, label %16

    13:                                               ; preds = %1
      %14 = icmp slt i64 1, %12
      %15 = select i1 %14, i64 3, i64 1
      br label %17

    16:                                               ; preds = %1
      br label %17

    17:                                               ; preds = %13, %16
      %18 = phi i64 [ 1, %16 ], [ %15, %13 ]
      %19 = icmp eq i64 %18, 3
      br i1 %19, label %20, label %23

    20:                                               ; preds = %17
      %21 = getelementptr i64, ptr %2, i64 0
      %22 = load i64, ptr %21, align 4
      br label %31

    23:                                               ; preds = %17
      %24 = ptrtoint ptr %2 to i64
      %25 = load ptr, ptr @caml_state, align 8
      %26 = ptrtoint ptr %25 to i64
      %27 = getelementptr i8, ptr %25, i32 8
      %28 = load ptr, ptr %27, align 8
      %29 = ptrtoint ptr %28 to i64
      %30 = call cc129 i64 @caml_c_call(i64 %26, i64 %29, ptr @caml_array_get, i64 0, i64 %24, i64 1)
      br label %31

    31:                                               ; preds = %20, %23
      %32 = phi i64 [ %30, %23 ], [ %22, %20 ]
      %33 = add i64 %32, %8
      %34 = sub i64 %33, 1
      %35 = getelementptr i64, ptr %2, i32 -1
      %36 = load i64, ptr %35, align 4
      %37 = lshr i64 %36, 9
      %38 = or i64 %37, 1
      br i1 true, label %39, label %42

    39:                                               ; preds = %31
      %40 = icmp slt i64 3, %38
      %41 = select i1 %40, i64 3, i64 1
      br label %43

    42:                                               ; preds = %31
      br label %43

    43:                                               ; preds = %39, %42
      %44 = phi i64 [ 1, %42 ], [ %41, %39 ]
      %45 = icmp eq i64 %44, 3
      br i1 %45, label %46, label %48

    46:                                               ; preds = %43
      %47 = getelementptr i64, ptr %2, i64 1
      store i64 %34, ptr %47, align 4
      br label %56

    48:                                               ; preds = %43
      %49 = ptrtoint ptr %2 to i64
      %50 = load ptr, ptr @caml_state, align 8
      %51 = ptrtoint ptr %50 to i64
      %52 = getelementptr i8, ptr %50, i32 8
      %53 = load ptr, ptr %52, align 8
      %54 = ptrtoint ptr %53 to i64
      %55 = call cc129 i64 @caml_c_call(i64 %51, i64 %54, ptr @caml_array_set, i64 0, i64 %49, i64 3, i64 %34)
      br label %56

    56:                                               ; preds = %46, %48
      %57 = phi i64 [ %55, %48 ], [ 1, %46 ]
      ret i64 %57
    }

    declare ptr @caml_alloc(i64, i32)

    declare i64 @caml_array_get(i64, i64)

    declare cc129 i64 @caml_c_call(i64, i64, ptr, i64)

    declare i64 @caml_array_set(i64, i64, i64)

    define ocamlcc { i64, i64, i64 } @camlArray_get_set_length__test_8_abi(i64 %0, i64 %1, i64 %2, i64 %3) {
      %5 = inttoptr i64 %0 to ptr
      %6 = getelementptr i8, ptr %5, i32 8
      store i64 %1, ptr %6, align 4
      %7 = call i64 @camlArray_get_set_length__test_8(i64 %2)
      %8 = load i64, ptr %6, align 4
      %9 = insertvalue { i64, i64, i64 } undef, i64 %0, 0
      %10 = insertvalue { i64, i64, i64 } %9, i64 %8, 1
      %11 = insertvalue { i64, i64, i64 } %10, i64 %7, 2
      ret { i64, i64, i64 } %11
    }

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
      llvm.func @camlFloat_array_constant__entry() -> i64 {
        %0 = llvm.mlir.addressof @camlFloat_array_constant.1 : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %2 = llvm.mlir.addressof @camlFloat_array_constant.2 : !llvm.ptr
        %3 = llvm.getelementptr %2[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %4 = llvm.mlir.addressof @camlFloat_array_constant.3 : !llvm.ptr
        %5 = llvm.getelementptr %4[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.mlir.constant(3 : i64) : i64
        %7 = llvm.mlir.constant(254 : i32) : i32
        %8 = llvm.call @caml_alloc(%6, %7) : (i64, i32) -> !llvm.ptr
        %9 = llvm.load %1 : !llvm.ptr -> f64
        %10 = llvm.getelementptr %8[0] : (!llvm.ptr) -> !llvm.ptr, f64
        llvm.store %9, %10 : f64, !llvm.ptr
        %11 = llvm.load %3 : !llvm.ptr -> f64
        %12 = llvm.getelementptr %8[1] : (!llvm.ptr) -> !llvm.ptr, f64
        llvm.store %11, %12 : f64, !llvm.ptr
        %13 = llvm.load %5 : !llvm.ptr -> f64
        %14 = llvm.getelementptr %8[2] : (!llvm.ptr) -> !llvm.ptr, f64
        llvm.store %13, %14 : f64, !llvm.ptr
        %15 = llvm.mlir.addressof @camlFloat_array_constant : !llvm.ptr
        %16 = llvm.getelementptr %15[0] : (!llvm.ptr) -> !llvm.ptr, i64
        %17 = llvm.ptrtoint %8 : !llvm.ptr to i64
        llvm.call @caml_initialize(%16, %17) : (!llvm.ptr, i64) -> ()
        %18 = llvm.mlir.constant(1 : i64) : i64
        %19 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %19 : i64
      }
      llvm.mlir.global external constant @camlFloat_array_constant.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_array_constant.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\04@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_array_constant.3("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\0C@") {addr_space = 0 : i32}
      llvm.func @caml_alloc(i64, i32) -> !llvm.ptr
      llvm.func @caml_initialize(!llvm.ptr, i64)
      llvm.mlir.global external @camlFloat_array_constant__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_array_constant__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_array_constant__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFloat_array_constant__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'float_array_constant.ml'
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

    define i64 @camlFloat_array_constant__entry() {
      %1 = call ptr @caml_alloc(i64 3, i32 254)
      %2 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_array_constant.1, i64 8), align 8
      %3 = getelementptr double, ptr %1, i32 0
      store double %2, ptr %3, align 8
      %4 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_array_constant.2, i64 8), align 8
      %5 = getelementptr double, ptr %1, i32 1
      store double %4, ptr %5, align 8
      %6 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_array_constant.3, i64 8), align 8
      %7 = getelementptr double, ptr %1, i32 2
      store double %6, ptr %7, align 8
      %8 = ptrtoint ptr %1 to i64
      call void @caml_initialize(ptr @camlFloat_array_constant, i64 %8)
      ret i64 1
    }

    declare ptr @caml_alloc(i64, i32)

    declare void @caml_initialize(ptr, i64)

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
      llvm.func @camlFloat_array_get_set_length__entry() -> i64 {
        %0 = llvm.mlir.addressof @camlFloat_array_get_set_length__test_9_closure : !llvm.ptr
        %1 = llvm.mlir.addressof @camlFloat_array_get_set_length : !llvm.ptr
        %2 = llvm.getelementptr %1[0] : (!llvm.ptr) -> !llvm.ptr, i64
        %3 = llvm.ptrtoint %0 : !llvm.ptr to i64
        llvm.call @caml_initialize(%2, %3) : (!llvm.ptr, i64) -> ()
        %4 = llvm.mlir.constant(1 : i64) : i64
        %5 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %5 : i64
      }
      llvm.func @caml_initialize(!llvm.ptr, i64)
      llvm.func @camlFloat_array_get_set_length__test_9(%arg0: i64) -> i64 {
        %0 = llvm.mlir.addressof @camlFloat_array_get_set_length.1 : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %2 = llvm.mlir.addressof @camlFloat_array_get_set_length.2 : !llvm.ptr
        %3 = llvm.getelementptr %2[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %4 = llvm.mlir.constant(2 : i64) : i64
        %5 = llvm.mlir.constant(254 : i32) : i32
        %6 = llvm.call @caml_alloc(%4, %5) : (i64, i32) -> !llvm.ptr
        %7 = llvm.load %1 : !llvm.ptr -> f64
        %8 = llvm.getelementptr %6[0] : (!llvm.ptr) -> !llvm.ptr, f64
        llvm.store %7, %8 : f64, !llvm.ptr
        %9 = llvm.load %3 : !llvm.ptr -> f64
        %10 = llvm.getelementptr %6[1] : (!llvm.ptr) -> !llvm.ptr, f64
        llvm.store %9, %10 : f64, !llvm.ptr
        %11 = llvm.getelementptr %6[-1] : (!llvm.ptr) -> !llvm.ptr, i64
        %12 = llvm.load %11 : !llvm.ptr -> i64
        %13 = llvm.mlir.constant(9 : i64) : i64
        %14 = llvm.lshr %12, %13 : i64
        %15 = llvm.mlir.constant(1 : i64) : i64
        %16 = llvm.or %14, %15 : i64
        %17 = llvm.mlir.constant(1 : i64) : i64
        %18 = llvm.getelementptr %6[-1] : (!llvm.ptr) -> !llvm.ptr, i64
        %19 = llvm.load %18 : !llvm.ptr -> i64
        %20 = llvm.mlir.constant(9 : i64) : i64
        %21 = llvm.lshr %19, %20 : i64
        %22 = llvm.mlir.constant(1 : i64) : i64
        %23 = llvm.or %21, %22 : i64
        %24 = llvm.mlir.constant(1 : i64) : i64
        %25 = llvm.icmp "sge" %17, %24 : i64
        %26 = llvm.mlir.constant(3 : i64) : i64
        %27 = llvm.mlir.constant(1 : i64) : i64
        %28 = llvm.select %25, %26, %27 : i1, i64
        %29 = llvm.mlir.constant(3 : i64) : i64
        %30 = llvm.icmp "eq" %28, %29 : i64
        llvm.cond_br %30, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        %31 = llvm.icmp "slt" %17, %23 : i64
        %32 = llvm.mlir.constant(3 : i64) : i64
        %33 = llvm.mlir.constant(1 : i64) : i64
        %34 = llvm.select %31, %32, %33 : i1, i64
        llvm.br ^bb3(%34 : i64)
      ^bb2:  // pred: ^bb0
        %35 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb3(%35 : i64)
      ^bb3(%36: i64):  // 2 preds: ^bb1, ^bb2
        %37 = llvm.mlir.constant(3 : i64) : i64
        %38 = llvm.icmp "eq" %36, %37 : i64
        llvm.cond_br %38, ^bb4, ^bb5
      ^bb4:  // pred: ^bb3
        %39 = llvm.mlir.constant(1 : i64) : i64
        %40 = llvm.lshr %17, %39 : i64
        %41 = llvm.getelementptr %6[%40] : (!llvm.ptr, i64) -> !llvm.ptr, f64
        %42 = llvm.load %41 : !llvm.ptr -> f64
        %43 = llvm.call @caml_copy_double(%42) : (f64) -> i64
        %44 = llvm.inttoptr %43 : i64 to !llvm.ptr
        llvm.br ^bb6(%44 : !llvm.ptr)
      ^bb5:  // pred: ^bb3
        %45 = llvm.ptrtoint %6 : !llvm.ptr to i64
        %46 = llvm.mlir.addressof @caml_state : !llvm.ptr
        %47 = llvm.load %46 : !llvm.ptr -> !llvm.ptr
        %48 = llvm.ptrtoint %47 : !llvm.ptr to i64
        %49 = llvm.getelementptr %47[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %50 = llvm.load %49 : !llvm.ptr -> !llvm.ptr
        %51 = llvm.ptrtoint %50 : !llvm.ptr to i64
        %52 = llvm.mlir.addressof @caml_array_get : !llvm.ptr
        %53 = llvm.mlir.constant(0 : i64) : i64
        %54 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %55 = llvm.call %54(%48, %51, %52, %53, %45, %17) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i64) -> i64
        %56 = llvm.inttoptr %55 : i64 to !llvm.ptr
        llvm.br ^bb6(%56 : !llvm.ptr)
      ^bb6(%57: !llvm.ptr):  // 2 preds: ^bb4, ^bb5
        %58 = llvm.mlir.constant(3 : i64) : i64
        %59 = llvm.getelementptr %6[-1] : (!llvm.ptr) -> !llvm.ptr, i64
        %60 = llvm.load %59 : !llvm.ptr -> i64
        %61 = llvm.mlir.constant(9 : i64) : i64
        %62 = llvm.lshr %60, %61 : i64
        %63 = llvm.mlir.constant(1 : i64) : i64
        %64 = llvm.or %62, %63 : i64
        %65 = llvm.mlir.constant(1 : i64) : i64
        %66 = llvm.icmp "sge" %58, %65 : i64
        %67 = llvm.mlir.constant(3 : i64) : i64
        %68 = llvm.mlir.constant(1 : i64) : i64
        %69 = llvm.select %66, %67, %68 : i1, i64
        %70 = llvm.mlir.constant(3 : i64) : i64
        %71 = llvm.icmp "eq" %69, %70 : i64
        llvm.cond_br %71, ^bb7, ^bb8
      ^bb7:  // pred: ^bb6
        %72 = llvm.icmp "slt" %58, %64 : i64
        %73 = llvm.mlir.constant(3 : i64) : i64
        %74 = llvm.mlir.constant(1 : i64) : i64
        %75 = llvm.select %72, %73, %74 : i1, i64
        llvm.br ^bb9(%75 : i64)
      ^bb8:  // pred: ^bb6
        %76 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb9(%76 : i64)
      ^bb9(%77: i64):  // 2 preds: ^bb7, ^bb8
        %78 = llvm.mlir.constant(3 : i64) : i64
        %79 = llvm.icmp "eq" %77, %78 : i64
        llvm.cond_br %79, ^bb10, ^bb11
      ^bb10:  // pred: ^bb9
        %80 = llvm.mlir.constant(1 : i64) : i64
        %81 = llvm.lshr %58, %80 : i64
        %82 = llvm.getelementptr %6[%81] : (!llvm.ptr, i64) -> !llvm.ptr, f64
        %83 = llvm.load %82 : !llvm.ptr -> f64
        %84 = llvm.call @caml_copy_double(%83) : (f64) -> i64
        %85 = llvm.inttoptr %84 : i64 to !llvm.ptr
        llvm.br ^bb12(%85 : !llvm.ptr)
      ^bb11:  // pred: ^bb9
        %86 = llvm.ptrtoint %6 : !llvm.ptr to i64
        %87 = llvm.mlir.addressof @caml_state : !llvm.ptr
        %88 = llvm.load %87 : !llvm.ptr -> !llvm.ptr
        %89 = llvm.ptrtoint %88 : !llvm.ptr to i64
        %90 = llvm.getelementptr %88[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %91 = llvm.load %90 : !llvm.ptr -> !llvm.ptr
        %92 = llvm.ptrtoint %91 : !llvm.ptr to i64
        %93 = llvm.mlir.addressof @caml_array_get : !llvm.ptr
        %94 = llvm.mlir.constant(0 : i64) : i64
        %95 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %96 = llvm.call %95(%89, %92, %93, %94, %86, %58) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i64) -> i64
        %97 = llvm.inttoptr %96 : i64 to !llvm.ptr
        llvm.br ^bb12(%97 : !llvm.ptr)
      ^bb12(%98: !llvm.ptr):  // 2 preds: ^bb10, ^bb11
        %99 = llvm.mlir.constant(3 : i64) : i64
        %100 = llvm.load %57 : !llvm.ptr -> f64
        %101 = llvm.load %98 : !llvm.ptr -> f64
        %102 = llvm.fadd %100, %101 : f64
        %103 = llvm.call @caml_copy_double(%102) : (f64) -> i64
        %104 = llvm.inttoptr %103 : i64 to !llvm.ptr
        %105 = llvm.getelementptr %6[-1] : (!llvm.ptr) -> !llvm.ptr, i64
        %106 = llvm.load %105 : !llvm.ptr -> i64
        %107 = llvm.mlir.constant(9 : i64) : i64
        %108 = llvm.lshr %106, %107 : i64
        %109 = llvm.mlir.constant(1 : i64) : i64
        %110 = llvm.or %108, %109 : i64
        %111 = llvm.mlir.constant(1 : i64) : i64
        %112 = llvm.icmp "sge" %99, %111 : i64
        %113 = llvm.mlir.constant(3 : i64) : i64
        %114 = llvm.mlir.constant(1 : i64) : i64
        %115 = llvm.select %112, %113, %114 : i1, i64
        %116 = llvm.mlir.constant(3 : i64) : i64
        %117 = llvm.icmp "eq" %115, %116 : i64
        llvm.cond_br %117, ^bb13, ^bb14
      ^bb13:  // pred: ^bb12
        %118 = llvm.icmp "slt" %99, %110 : i64
        %119 = llvm.mlir.constant(3 : i64) : i64
        %120 = llvm.mlir.constant(1 : i64) : i64
        %121 = llvm.select %118, %119, %120 : i1, i64
        llvm.br ^bb15(%121 : i64)
      ^bb14:  // pred: ^bb12
        %122 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb15(%122 : i64)
      ^bb15(%123: i64):  // 2 preds: ^bb13, ^bb14
        %124 = llvm.mlir.constant(3 : i64) : i64
        %125 = llvm.icmp "eq" %123, %124 : i64
        llvm.cond_br %125, ^bb16, ^bb17
      ^bb16:  // pred: ^bb15
        %126 = llvm.mlir.constant(1 : i64) : i64
        %127 = llvm.lshr %99, %126 : i64
        %128 = llvm.getelementptr %6[%127] : (!llvm.ptr, i64) -> !llvm.ptr, f64
        %129 = llvm.load %104 : !llvm.ptr -> f64
        llvm.store %129, %128 : f64, !llvm.ptr
        %130 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb18(%130 : i64)
      ^bb17:  // pred: ^bb15
        %131 = llvm.ptrtoint %6 : !llvm.ptr to i64
        %132 = llvm.mlir.addressof @caml_state : !llvm.ptr
        %133 = llvm.load %132 : !llvm.ptr -> !llvm.ptr
        %134 = llvm.ptrtoint %133 : !llvm.ptr to i64
        %135 = llvm.getelementptr %133[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %136 = llvm.load %135 : !llvm.ptr -> !llvm.ptr
        %137 = llvm.ptrtoint %136 : !llvm.ptr to i64
        %138 = llvm.mlir.addressof @caml_array_set : !llvm.ptr
        %139 = llvm.mlir.constant(0 : i64) : i64
        %140 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %141 = llvm.call %140(%134, %137, %138, %139, %131, %99, %104) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i64, !llvm.ptr) -> i64
        llvm.br ^bb18(%141 : i64)
      ^bb18(%142: i64):  // 2 preds: ^bb16, ^bb17
        llvm.return %16 : i64
      }
      llvm.mlir.global external constant @camlFloat_array_get_set_length.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_array_get_set_length.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\04@") {addr_space = 0 : i32}
      llvm.func @caml_alloc(i64, i32) -> !llvm.ptr
      llvm.func @caml_copy_double(f64) -> i64
      llvm.func @caml_array_get(i64, i64) -> !llvm.ptr
      llvm.mlir.global external thread_local @caml_state() {addr_space = 0 : i32} : !llvm.ptr
      llvm.func @caml_c_call(i64, i64, !llvm.ptr, i64) -> i64
      llvm.func @caml_array_set(i64, i64, !llvm.ptr) -> i64
      llvm.func @camlFloat_array_get_set_length__test_9_abi(%arg0: i64, %arg1: i64, %arg2: i64, %arg3: i64) -> !llvm.struct<(i64, i64, i64)> {
        %0 = llvm.inttoptr %arg0 : i64 to !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %2 = llvm.call @camlFloat_array_get_set_length__test_9(%arg2) : (i64) -> i64
        %3 = llvm.load %1 : !llvm.ptr -> i64
        %4 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %5 = llvm.insertvalue %arg0, %4[0] : !llvm.struct<(i64, i64, i64)>
        %6 = llvm.insertvalue %3, %5[1] : !llvm.struct<(i64, i64, i64)>
        %7 = llvm.insertvalue %2, %6[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %7 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external @camlFloat_array_get_set_length__test_9_closure_block() {addr_space = 0 : i32} : !llvm.struct<(i64, ptr, i64)> {
        %0 = llvm.mlir.addressof @camlFloat_array_get_set_length__test_9_abi : !llvm.ptr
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
    ; ModuleID = 'float_array_get_set_length.ml'
    source_filename = "float_array_get_set_length.ml"

    @camlFloat_array_get_set_length__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlFloat_array_get_set_length__gc_roots = global [2 x ptr] [ptr @camlFloat_array_get_set_length, ptr null]
    @camlFloat_array_get_set_length.1 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?"
    @camlFloat_array_get_set_length.2 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\04@"
    @caml_state = external thread_local global ptr
    @camlFloat_array_get_set_length__test_9_closure_block = global { i64, ptr, i64 } { i64 3063, ptr @camlFloat_array_get_set_length__test_9_abi, i64 108086391056891909 }
    @camlFloat_array_get_set_length__data_begin = global i64 0
    @camlFloat_array_get_set_length__data_end = global i64 0
    @camlFloat_array_get_set_length__code_begin = global i64 0
    @camlFloat_array_get_set_length__code_end = global i64 0

    @camlFloat_array_get_set_length = alias i64, getelementptr inbounds nuw (i8, ptr @camlFloat_array_get_set_length__mlir_block, i64 8)
    @camlFloat_array_get_set_length__test_9_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlFloat_array_get_set_length__test_9_closure_block, i64 8)

    define i64 @camlFloat_array_get_set_length__entry() {
      call void @caml_initialize(ptr @camlFloat_array_get_set_length, i64 ptrtoint (ptr @camlFloat_array_get_set_length__test_9_closure to i64))
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

    define i64 @camlFloat_array_get_set_length__test_9(i64 %0) {
      %2 = call ptr @caml_alloc(i64 2, i32 254)
      %3 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_array_get_set_length.1, i64 8), align 8
      %4 = getelementptr double, ptr %2, i32 0
      store double %3, ptr %4, align 8
      %5 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlFloat_array_get_set_length.2, i64 8), align 8
      %6 = getelementptr double, ptr %2, i32 1
      store double %5, ptr %6, align 8
      %7 = getelementptr i64, ptr %2, i32 -1
      %8 = load i64, ptr %7, align 4
      %9 = lshr i64 %8, 9
      %10 = or i64 %9, 1
      %11 = getelementptr i64, ptr %2, i32 -1
      %12 = load i64, ptr %11, align 4
      %13 = lshr i64 %12, 9
      %14 = or i64 %13, 1
      br i1 true, label %15, label %18

    15:                                               ; preds = %1
      %16 = icmp slt i64 1, %14
      %17 = select i1 %16, i64 3, i64 1
      br label %19

    18:                                               ; preds = %1
      br label %19

    19:                                               ; preds = %15, %18
      %20 = phi i64 [ 1, %18 ], [ %17, %15 ]
      %21 = icmp eq i64 %20, 3
      br i1 %21, label %22, label %27

    22:                                               ; preds = %19
      %23 = getelementptr double, ptr %2, i64 0
      %24 = load double, ptr %23, align 8
      %25 = call i64 @caml_copy_double(double %24)
      %26 = inttoptr i64 %25 to ptr
      br label %36

    27:                                               ; preds = %19
      %28 = ptrtoint ptr %2 to i64
      %29 = load ptr, ptr @caml_state, align 8
      %30 = ptrtoint ptr %29 to i64
      %31 = getelementptr i8, ptr %29, i32 8
      %32 = load ptr, ptr %31, align 8
      %33 = ptrtoint ptr %32 to i64
      %34 = call cc129 i64 @caml_c_call(i64 %30, i64 %33, ptr @caml_array_get, i64 0, i64 %28, i64 1)
      %35 = inttoptr i64 %34 to ptr
      br label %36

    36:                                               ; preds = %22, %27
      %37 = phi ptr [ %35, %27 ], [ %26, %22 ]
      %38 = getelementptr i64, ptr %2, i32 -1
      %39 = load i64, ptr %38, align 4
      %40 = lshr i64 %39, 9
      %41 = or i64 %40, 1
      br i1 true, label %42, label %45

    42:                                               ; preds = %36
      %43 = icmp slt i64 3, %41
      %44 = select i1 %43, i64 3, i64 1
      br label %46

    45:                                               ; preds = %36
      br label %46

    46:                                               ; preds = %42, %45
      %47 = phi i64 [ 1, %45 ], [ %44, %42 ]
      %48 = icmp eq i64 %47, 3
      br i1 %48, label %49, label %54

    49:                                               ; preds = %46
      %50 = getelementptr double, ptr %2, i64 1
      %51 = load double, ptr %50, align 8
      %52 = call i64 @caml_copy_double(double %51)
      %53 = inttoptr i64 %52 to ptr
      br label %63

    54:                                               ; preds = %46
      %55 = ptrtoint ptr %2 to i64
      %56 = load ptr, ptr @caml_state, align 8
      %57 = ptrtoint ptr %56 to i64
      %58 = getelementptr i8, ptr %56, i32 8
      %59 = load ptr, ptr %58, align 8
      %60 = ptrtoint ptr %59 to i64
      %61 = call cc129 i64 @caml_c_call(i64 %57, i64 %60, ptr @caml_array_get, i64 0, i64 %55, i64 3)
      %62 = inttoptr i64 %61 to ptr
      br label %63

    63:                                               ; preds = %49, %54
      %64 = phi ptr [ %62, %54 ], [ %53, %49 ]
      %65 = load double, ptr %37, align 8
      %66 = load double, ptr %64, align 8
      %67 = fadd double %65, %66
      %68 = call i64 @caml_copy_double(double %67)
      %69 = inttoptr i64 %68 to ptr
      %70 = getelementptr i64, ptr %2, i32 -1
      %71 = load i64, ptr %70, align 4
      %72 = lshr i64 %71, 9
      %73 = or i64 %72, 1
      br i1 true, label %74, label %77

    74:                                               ; preds = %63
      %75 = icmp slt i64 3, %73
      %76 = select i1 %75, i64 3, i64 1
      br label %78

    77:                                               ; preds = %63
      br label %78

    78:                                               ; preds = %74, %77
      %79 = phi i64 [ 1, %77 ], [ %76, %74 ]
      %80 = icmp eq i64 %79, 3
      br i1 %80, label %81, label %84

    81:                                               ; preds = %78
      %82 = getelementptr double, ptr %2, i64 1
      %83 = load double, ptr %69, align 8
      store double %83, ptr %82, align 8
      br label %92

    84:                                               ; preds = %78
      %85 = ptrtoint ptr %2 to i64
      %86 = load ptr, ptr @caml_state, align 8
      %87 = ptrtoint ptr %86 to i64
      %88 = getelementptr i8, ptr %86, i32 8
      %89 = load ptr, ptr %88, align 8
      %90 = ptrtoint ptr %89 to i64
      %91 = call cc129 i64 @caml_c_call(i64 %87, i64 %90, ptr @caml_array_set, i64 0, i64 %85, i64 3, ptr %69)
      br label %92

    92:                                               ; preds = %81, %84
      %93 = phi i64 [ %91, %84 ], [ 1, %81 ]
      ret i64 %10
    }

    declare ptr @caml_alloc(i64, i32)

    declare i64 @caml_copy_double(double)

    declare ptr @caml_array_get(i64, i64)

    declare cc129 i64 @caml_c_call(i64, i64, ptr, i64)

    declare i64 @caml_array_set(i64, i64, ptr)

    define ocamlcc { i64, i64, i64 } @camlFloat_array_get_set_length__test_9_abi(i64 %0, i64 %1, i64 %2, i64 %3) {
      %5 = inttoptr i64 %0 to ptr
      %6 = getelementptr i8, ptr %5, i32 8
      store i64 %1, ptr %6, align 4
      %7 = call i64 @camlFloat_array_get_set_length__test_9(i64 %2)
      %8 = load i64, ptr %6, align 4
      %9 = insertvalue { i64, i64, i64 } undef, i64 %0, 0
      %10 = insertvalue { i64, i64, i64 } %9, i64 %8, 1
      %11 = insertvalue { i64, i64, i64 } %10, i64 %7, 2
      ret { i64, i64, i64 } %11
    }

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
