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
      llvm.func cc_10 @camlInt_array_constant__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.constant(3 : i64) : i64
        %5 = llvm.mlir.constant(5 : i64) : i64
        %6 = llvm.mlir.constant(7 : i64) : i64
        %7 = llvm.mlir.constant(32 : i64) : i64
        %8 = llvm.load %1 : !llvm.ptr -> i64
        %9 = llvm.sub %8, %7 : i64
        %10 = llvm.load %3 : !llvm.ptr -> i64
        %11 = llvm.inttoptr %10 : i64 to !llvm.ptr
        %12 = llvm.getelementptr %11[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %13 = llvm.load %12 : !llvm.ptr -> i64
        %14 = llvm.icmp "uge" %9, %13 : i64
        llvm.store %9, %1 : i64, !llvm.ptr
        llvm.cond_br %14, ^bb2, ^bb1
      ^bb1:  // pred: ^bb0
        %15 = llvm.mlir.constant(0 : i64) : i64
        %16 = llvm.mlir.constant(1 : i32) : i32
        %17 = llvm.mlir.constant(3 : i32) : i32
        %18 = llvm.mlir.constant(3 : i64) : i64
        %19 = llvm.load %3 : !llvm.ptr -> i64
        %20 = llvm.mlir.addressof @caml_alloc_small_dispatch : !llvm.ptr
        %21 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %22 = llvm.load %1 : !llvm.ptr -> i64
        %23 = llvm.load %3 : !llvm.ptr -> i64
        %24 = llvm.mlir.constant(0 : i64) : i64
        %25 = llvm.call cc_11 %21(%23, %22, %20, %24, %19, %18, %17, %16, %15) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i64, i32, i32, i64) -> !llvm.struct<(i64, i64, i64)>
        %26 = llvm.extractvalue %25[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %26, %3 : i64, !llvm.ptr
        %27 = llvm.extractvalue %25[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %27, %1 : i64, !llvm.ptr
        %28 = llvm.extractvalue %25[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb2
      ^bb2:  // 2 preds: ^bb0, ^bb1
        %29 = llvm.load %1 : !llvm.ptr -> i64
        %30 = llvm.inttoptr %29 : i64 to !llvm.ptr
        %31 = llvm.mlir.constant(3072 : i64) : i64
        llvm.store %31, %30 : i64, !llvm.ptr
        %32 = llvm.mlir.constant(8 : i64) : i64
        %33 = llvm.add %29, %32 : i64
        %34 = llvm.inline_asm "", "=r,0" %33 : (i64) -> !llvm.ptr<1>
        %35 = llvm.getelementptr %34[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %4, %35 : i64, !llvm.ptr<1>
        %36 = llvm.getelementptr %34[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %5, %36 : i64, !llvm.ptr<1>
        %37 = llvm.getelementptr %34[2] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %6, %37 : i64, !llvm.ptr<1>
        %38 = llvm.mlir.addressof @camlInt_array_constant : !llvm.ptr
        %39 = llvm.addrspacecast %38 : !llvm.ptr to !llvm.ptr<1>
        %40 = llvm.getelementptr %39[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %41 = llvm.call @caml_initialize(%40, %34) : (!llvm.ptr<1>, !llvm.ptr<1>) -> i64
        %42 = llvm.mlir.constant(1 : i64) : i64
        %43 = llvm.mlir.constant(1 : i64) : i64
        %44 = llvm.load %1 : !llvm.ptr -> i64
        %45 = llvm.load %3 : !llvm.ptr -> i64
        %46 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %47 = llvm.insertvalue %45, %46[0] : !llvm.struct<(i64, i64, i64)>
        %48 = llvm.insertvalue %44, %47[1] : !llvm.struct<(i64, i64, i64)>
        %49 = llvm.insertvalue %43, %48[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %49 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @caml_alloc_small_dispatch()
      llvm.func @caml_c_call()
      llvm.func @caml_initialize(!llvm.ptr<1>, !llvm.ptr<1>) -> i64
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

    ; Function Attrs: noimplicitfloat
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
      store i64 %6, ptr %3, align 4
      br i1 %11, label %20, label %12

    12:                                               ; preds = %2
      %13 = load i64, ptr %4, align 4
      %14 = load i64, ptr %3, align 4
      %15 = load i64, ptr %4, align 4
      %16 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %15, i64 %14, ptr @caml_alloc_small_dispatch, i64 0, i64 %13, i64 3, i32 3, i32 1, i64 0)
      %17 = extractvalue { i64, i64, i64 } %16, 0
      store i64 %17, ptr %4, align 4
      %18 = extractvalue { i64, i64, i64 } %16, 1
      store i64 %18, ptr %3, align 4
      %19 = extractvalue { i64, i64, i64 } %16, 2
      br label %20

    20:                                               ; preds = %12, %2
      %21 = load i64, ptr %3, align 4
      %22 = inttoptr i64 %21 to ptr
      store i64 3072, ptr %22, align 4
      %23 = add i64 %21, 8
      %24 = call ptr addrspace(1) asm "", "=r,0"(i64 %23)
      %25 = getelementptr i64, ptr addrspace(1) %24, i32 0
      store i64 3, ptr addrspace(1) %25, align 4
      %26 = getelementptr i64, ptr addrspace(1) %24, i32 1
      store i64 5, ptr addrspace(1) %26, align 4
      %27 = getelementptr i64, ptr addrspace(1) %24, i32 2
      store i64 7, ptr addrspace(1) %27, align 4
      %28 = call i64 @caml_initialize(ptr addrspace(1) addrspacecast (ptr @camlInt_array_constant to ptr addrspace(1)), ptr addrspace(1) %24)
      %29 = load i64, ptr %3, align 4
      %30 = load i64, ptr %4, align 4
      %31 = insertvalue { i64, i64, i64 } undef, i64 %30, 0
      %32 = insertvalue { i64, i64, i64 } %31, i64 %29, 1
      %33 = insertvalue { i64, i64, i64 } %32, i64 1, 2
      ret { i64, i64, i64 } %33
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
        %0 = ocaml.empty_block : !ocaml.value loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.value -> !ocaml.array loc(#loc1)
        %2 = ocaml.global "camlEmpty_array_constant" : !ocaml.value loc(#loc2)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.array -> !ocaml.unit loc(#loc2)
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
      llvm.func cc_10 @camlEmpty_array_constant__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlEmpty_array_constant__mlir_empty : !llvm.ptr
        %5 = llvm.addrspacecast %4 : !llvm.ptr to !llvm.ptr<1>
        %6 = llvm.mlir.addressof @camlEmpty_array_constant : !llvm.ptr
        %7 = llvm.addrspacecast %6 : !llvm.ptr to !llvm.ptr<1>
        %8 = llvm.getelementptr %7[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %9 = llvm.call @caml_initialize(%8, %5) : (!llvm.ptr<1>, !llvm.ptr<1>) -> i64
        %10 = llvm.mlir.constant(1 : i64) : i64
        %11 = llvm.mlir.constant(1 : i64) : i64
        %12 = llvm.load %1 : !llvm.ptr -> i64
        %13 = llvm.load %3 : !llvm.ptr -> i64
        %14 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %15 = llvm.insertvalue %13, %14[0] : !llvm.struct<(i64, i64, i64)>
        %16 = llvm.insertvalue %12, %15[1] : !llvm.struct<(i64, i64, i64)>
        %17 = llvm.insertvalue %11, %16[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %17 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external @camlEmpty_array_constant__mlir_empty__mlir_block(dense<768> : tensor<1xi64>) {addr_space = 0 : i32} : !llvm.array<1 x i64>
      llvm.mlir.alias external @camlEmpty_array_constant__mlir_empty : i64 {
        %0 = llvm.mlir.addressof @camlEmpty_array_constant__mlir_empty__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.func @caml_initialize(!llvm.ptr<1>, !llvm.ptr<1>) -> i64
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
    @camlEmpty_array_constant__mlir_empty__mlir_block = global [1 x i64] [i64 768]
    @camlEmpty_array_constant__data_begin = global i64 0
    @camlEmpty_array_constant__data_end = global i64 0
    @camlEmpty_array_constant__code_begin = global i64 0
    @camlEmpty_array_constant__code_end = global i64 0

    @camlEmpty_array_constant = alias i64, getelementptr inbounds nuw (i8, ptr @camlEmpty_array_constant__mlir_block, i64 8)
    @camlEmpty_array_constant__mlir_empty = alias i64, getelementptr inbounds nuw (i8, ptr @camlEmpty_array_constant__mlir_empty__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlEmpty_array_constant__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = call i64 @caml_initialize(ptr addrspace(1) addrspacecast (ptr @camlEmpty_array_constant to ptr addrspace(1)), ptr addrspace(1) addrspacecast (ptr @camlEmpty_array_constant__mlir_empty to ptr addrspace(1)))
      %6 = load i64, ptr %3, align 4
      %7 = load i64, ptr %4, align 4
      %8 = insertvalue { i64, i64, i64 } undef, i64 %7, 0
      %9 = insertvalue { i64, i64, i64 } %8, i64 %6, 1
      %10 = insertvalue { i64, i64, i64 } %9, i64 1, 2
      ret { i64, i64, i64 } %10
    }

    declare i64 @caml_initialize(ptr addrspace(1), ptr addrspace(1))

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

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
      llvm.func cc_10 @camlArray_get_set_length__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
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
        %9 = llvm.call @caml_initialize(%8, %5) : (!llvm.ptr<1>, !llvm.ptr<1>) -> i64
        %10 = llvm.mlir.constant(1 : i64) : i64
        %11 = llvm.mlir.constant(1 : i64) : i64
        %12 = llvm.load %1 : !llvm.ptr -> i64
        %13 = llvm.load %3 : !llvm.ptr -> i64
        %14 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %15 = llvm.insertvalue %13, %14[0] : !llvm.struct<(i64, i64, i64)>
        %16 = llvm.insertvalue %12, %15[1] : !llvm.struct<(i64, i64, i64)>
        %17 = llvm.insertvalue %11, %16[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %17 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @caml_initialize(!llvm.ptr<1>, !llvm.ptr<1>) -> i64
      llvm.func cc_10 @camlArray_get_set_length__test_8(%arg0: i64, %arg1: i64, %arg2: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.constant(21 : i64) : i64
        %5 = llvm.mlir.constant(41 : i64) : i64
        %6 = llvm.mlir.constant(24 : i64) : i64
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
        %17 = llvm.mlir.constant(2 : i64) : i64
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
        %30 = llvm.mlir.constant(2048 : i64) : i64
        llvm.store %30, %29 : i64, !llvm.ptr
        %31 = llvm.mlir.constant(8 : i64) : i64
        %32 = llvm.add %28, %31 : i64
        %33 = llvm.inline_asm "", "=r,0" %32 : (i64) -> !llvm.ptr<1>
        %34 = llvm.getelementptr %33[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %4, %34 : i64, !llvm.ptr<1>
        %35 = llvm.getelementptr %33[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %5, %35 : i64, !llvm.ptr<1>
        %36 = llvm.getelementptr %33[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %37 = llvm.load %36 : !llvm.ptr<1> -> i64
        %38 = llvm.mlir.constant(9 : i64) : i64
        %39 = llvm.lshr %37, %38 : i64
        %40 = llvm.mlir.constant(1 : i64) : i64
        %41 = llvm.or %39, %40 : i64
        %42 = llvm.mlir.constant(1 : i64) : i64
        %43 = llvm.getelementptr %33[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %44 = llvm.load %43 : !llvm.ptr<1> -> i64
        %45 = llvm.mlir.constant(9 : i64) : i64
        %46 = llvm.lshr %44, %45 : i64
        %47 = llvm.mlir.constant(1 : i64) : i64
        %48 = llvm.or %46, %47 : i64
        %49 = llvm.mlir.constant(1 : i64) : i64
        %50 = llvm.icmp "sge" %42, %49 : i64
        %51 = llvm.mlir.constant(3 : i64) : i64
        %52 = llvm.mlir.constant(1 : i64) : i64
        %53 = llvm.select %50, %51, %52 : i1, i64
        %54 = llvm.mlir.constant(3 : i64) : i64
        %55 = llvm.icmp "eq" %53, %54 : i64
        llvm.cond_br %55, ^bb3, ^bb4
      ^bb3:  // pred: ^bb2
        %56 = llvm.icmp "slt" %42, %48 : i64
        %57 = llvm.mlir.constant(3 : i64) : i64
        %58 = llvm.mlir.constant(1 : i64) : i64
        %59 = llvm.select %56, %57, %58 : i1, i64
        llvm.br ^bb5(%59 : i64)
      ^bb4:  // pred: ^bb2
        %60 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb5(%60 : i64)
      ^bb5(%61: i64):  // 2 preds: ^bb3, ^bb4
        %62 = llvm.mlir.constant(3 : i64) : i64
        %63 = llvm.icmp "eq" %61, %62 : i64
        llvm.cond_br %63, ^bb6, ^bb7
      ^bb6:  // pred: ^bb5
        %64 = llvm.mlir.constant(1 : i64) : i64
        %65 = llvm.lshr %42, %64 : i64
        %66 = llvm.getelementptr %33[%65] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, i64
        %67 = llvm.load %66 : !llvm.ptr<1> -> i64
        llvm.br ^bb8(%67 : i64)
      ^bb7:  // pred: ^bb5
        %68 = llvm.mlir.addressof @caml_array_get : !llvm.ptr
        %69 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %70 = llvm.load %1 : !llvm.ptr -> i64
        %71 = llvm.load %3 : !llvm.ptr -> i64
        %72 = llvm.mlir.constant(0 : i64) : i64
        %73 = llvm.call cc_11 %69(%71, %70, %68, %72, %33, %42) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, i64) -> !llvm.struct<(i64, i64, i64)>
        %74 = llvm.extractvalue %73[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %74, %3 : i64, !llvm.ptr
        %75 = llvm.extractvalue %73[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %75, %1 : i64, !llvm.ptr
        %76 = llvm.extractvalue %73[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb8(%76 : i64)
      ^bb8(%77: i64):  // 2 preds: ^bb6, ^bb7
        %78 = llvm.mlir.constant(3 : i64) : i64
        %79 = llvm.add %77, %41 : i64
        %80 = llvm.mlir.constant(1 : i64) : i64
        %81 = llvm.sub %79, %80 : i64
        %82 = llvm.getelementptr %33[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %83 = llvm.load %82 : !llvm.ptr<1> -> i64
        %84 = llvm.mlir.constant(9 : i64) : i64
        %85 = llvm.lshr %83, %84 : i64
        %86 = llvm.mlir.constant(1 : i64) : i64
        %87 = llvm.or %85, %86 : i64
        %88 = llvm.mlir.constant(1 : i64) : i64
        %89 = llvm.icmp "sge" %78, %88 : i64
        %90 = llvm.mlir.constant(3 : i64) : i64
        %91 = llvm.mlir.constant(1 : i64) : i64
        %92 = llvm.select %89, %90, %91 : i1, i64
        %93 = llvm.mlir.constant(3 : i64) : i64
        %94 = llvm.icmp "eq" %92, %93 : i64
        llvm.cond_br %94, ^bb9, ^bb10
      ^bb9:  // pred: ^bb8
        %95 = llvm.icmp "slt" %78, %87 : i64
        %96 = llvm.mlir.constant(3 : i64) : i64
        %97 = llvm.mlir.constant(1 : i64) : i64
        %98 = llvm.select %95, %96, %97 : i1, i64
        llvm.br ^bb11(%98 : i64)
      ^bb10:  // pred: ^bb8
        %99 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb11(%99 : i64)
      ^bb11(%100: i64):  // 2 preds: ^bb9, ^bb10
        %101 = llvm.mlir.constant(3 : i64) : i64
        %102 = llvm.icmp "eq" %100, %101 : i64
        llvm.cond_br %102, ^bb12, ^bb13
      ^bb12:  // pred: ^bb11
        %103 = llvm.mlir.constant(1 : i64) : i64
        %104 = llvm.lshr %78, %103 : i64
        %105 = llvm.getelementptr %33[%104] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, i64
        llvm.store %81, %105 : i64, !llvm.ptr<1>
        %106 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb14(%106 : i64)
      ^bb13:  // pred: ^bb11
        %107 = llvm.mlir.addressof @caml_array_set : !llvm.ptr
        %108 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %109 = llvm.load %1 : !llvm.ptr -> i64
        %110 = llvm.load %3 : !llvm.ptr -> i64
        %111 = llvm.mlir.constant(0 : i64) : i64
        %112 = llvm.call cc_11 %108(%110, %109, %107, %111, %33, %78, %81) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, i64, i64) -> !llvm.struct<(i64, i64, i64)>
        %113 = llvm.extractvalue %112[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %113, %3 : i64, !llvm.ptr
        %114 = llvm.extractvalue %112[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %114, %1 : i64, !llvm.ptr
        %115 = llvm.extractvalue %112[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb14(%115 : i64)
      ^bb14(%116: i64):  // 2 preds: ^bb12, ^bb13
        %117 = llvm.load %1 : !llvm.ptr -> i64
        %118 = llvm.load %3 : !llvm.ptr -> i64
        %119 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %120 = llvm.insertvalue %118, %119[0] : !llvm.struct<(i64, i64, i64)>
        %121 = llvm.insertvalue %117, %120[1] : !llvm.struct<(i64, i64, i64)>
        %122 = llvm.insertvalue %116, %121[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %122 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @caml_alloc_small_dispatch()
      llvm.func @caml_c_call()
      llvm.func @caml_array_get()
      llvm.func @caml_array_set()
      llvm.mlir.global external constant @camlArray_get_set_length__test_8_closure_block() {addr_space = 0 : i32} : !llvm.struct<(i64, ptr, i64)> {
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
    @camlArray_get_set_length__test_8_closure_block = constant { i64, ptr, i64 } { i64 3063, ptr @camlArray_get_set_length__test_8, i64 108086391056891909 }
    @camlArray_get_set_length__data_begin = global i64 0
    @camlArray_get_set_length__data_end = global i64 0
    @camlArray_get_set_length__code_begin = global i64 0
    @camlArray_get_set_length__code_end = global i64 0

    @camlArray_get_set_length = alias i64, getelementptr inbounds nuw (i8, ptr @camlArray_get_set_length__mlir_block, i64 8)
    @camlArray_get_set_length__test_8_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlArray_get_set_length__test_8_closure_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlArray_get_set_length__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = call i64 @caml_initialize(ptr addrspace(1) addrspacecast (ptr @camlArray_get_set_length to ptr addrspace(1)), ptr addrspace(1) addrspacecast (ptr @camlArray_get_set_length__test_8_closure to ptr addrspace(1)))
      %6 = load i64, ptr %3, align 4
      %7 = load i64, ptr %4, align 4
      %8 = insertvalue { i64, i64, i64 } undef, i64 %7, 0
      %9 = insertvalue { i64, i64, i64 } %8, i64 %6, 1
      %10 = insertvalue { i64, i64, i64 } %9, i64 1, 2
      ret { i64, i64, i64 } %10
    }

    declare i64 @caml_initialize(ptr addrspace(1), ptr addrspace(1))

    ; Function Attrs: noimplicitfloat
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
      store i64 %7, ptr %4, align 4
      br i1 %12, label %21, label %13

    13:                                               ; preds = %3
      %14 = load i64, ptr %5, align 4
      %15 = load i64, ptr %4, align 4
      %16 = load i64, ptr %5, align 4
      %17 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %16, i64 %15, ptr @caml_alloc_small_dispatch, i64 0, i64 %14, i64 2, i32 3, i32 1, i64 0)
      %18 = extractvalue { i64, i64, i64 } %17, 0
      store i64 %18, ptr %5, align 4
      %19 = extractvalue { i64, i64, i64 } %17, 1
      store i64 %19, ptr %4, align 4
      %20 = extractvalue { i64, i64, i64 } %17, 2
      br label %21

    21:                                               ; preds = %13, %3
      %22 = load i64, ptr %4, align 4
      %23 = inttoptr i64 %22 to ptr
      store i64 2048, ptr %23, align 4
      %24 = add i64 %22, 8
      %25 = call ptr addrspace(1) asm "", "=r,0"(i64 %24)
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

    36:                                               ; preds = %21
      %37 = icmp slt i64 1, %35
      %38 = select i1 %37, i64 3, i64 1
      br label %40

    39:                                               ; preds = %21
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

    declare void @caml_alloc_small_dispatch()

    declare void @caml_c_call()

    declare void @caml_array_get()

    declare void @caml_array_set()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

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
      llvm.func cc_10 @camlFloat_array_constant__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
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
        %16 = llvm.mlir.constant(32 : i64) : i64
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
        %27 = llvm.mlir.constant(3 : i64) : i64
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
        %40 = llvm.mlir.constant(3326 : i64) : i64
        llvm.store %40, %39 : i64, !llvm.ptr
        %41 = llvm.mlir.constant(8 : i64) : i64
        %42 = llvm.add %38, %41 : i64
        %43 = llvm.inline_asm "", "=r,0" %42 : (i64) -> !llvm.ptr<1>
        %44 = llvm.getelementptr %43[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %13, %44 : f64, !llvm.ptr<1>
        %45 = llvm.getelementptr %43[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %14, %45 : f64, !llvm.ptr<1>
        %46 = llvm.getelementptr %43[2] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %15, %46 : f64, !llvm.ptr<1>
        %47 = llvm.mlir.addressof @camlFloat_array_constant : !llvm.ptr
        %48 = llvm.addrspacecast %47 : !llvm.ptr to !llvm.ptr<1>
        %49 = llvm.getelementptr %48[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %50 = llvm.call @caml_initialize(%49, %43) : (!llvm.ptr<1>, !llvm.ptr<1>) -> i64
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
      llvm.mlir.global external constant @camlFloat_array_constant.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_array_constant.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\04@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_array_constant.3("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\0C@") {addr_space = 0 : i32}
      llvm.func @caml_alloc_small_dispatch()
      llvm.func @caml_c_call()
      llvm.func @caml_initialize(!llvm.ptr<1>, !llvm.ptr<1>) -> i64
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

    ; Function Attrs: noimplicitfloat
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
      store i64 %9, ptr %3, align 4
      br i1 %14, label %23, label %15

    15:                                               ; preds = %2
      %16 = load i64, ptr %4, align 4
      %17 = load i64, ptr %3, align 4
      %18 = load i64, ptr %4, align 4
      %19 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %18, i64 %17, ptr @caml_alloc_small_dispatch, i64 0, i64 %16, i64 3, i32 3, i32 1, i64 0)
      %20 = extractvalue { i64, i64, i64 } %19, 0
      store i64 %20, ptr %4, align 4
      %21 = extractvalue { i64, i64, i64 } %19, 1
      store i64 %21, ptr %3, align 4
      %22 = extractvalue { i64, i64, i64 } %19, 2
      br label %23

    23:                                               ; preds = %15, %2
      %24 = load i64, ptr %3, align 4
      %25 = inttoptr i64 %24 to ptr
      store i64 3326, ptr %25, align 4
      %26 = add i64 %24, 8
      %27 = call ptr addrspace(1) asm "", "=r,0"(i64 %26)
      %28 = getelementptr i64, ptr addrspace(1) %27, i32 0
      store double %5, ptr addrspace(1) %28, align 8
      %29 = getelementptr i64, ptr addrspace(1) %27, i32 1
      store double %6, ptr addrspace(1) %29, align 8
      %30 = getelementptr i64, ptr addrspace(1) %27, i32 2
      store double %7, ptr addrspace(1) %30, align 8
      %31 = call i64 @caml_initialize(ptr addrspace(1) addrspacecast (ptr @camlFloat_array_constant to ptr addrspace(1)), ptr addrspace(1) %27)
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
      llvm.func cc_10 @camlFloat_array_get_set_length__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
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
        %9 = llvm.call @caml_initialize(%8, %5) : (!llvm.ptr<1>, !llvm.ptr<1>) -> i64
        %10 = llvm.mlir.constant(1 : i64) : i64
        %11 = llvm.mlir.constant(1 : i64) : i64
        %12 = llvm.load %1 : !llvm.ptr -> i64
        %13 = llvm.load %3 : !llvm.ptr -> i64
        %14 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %15 = llvm.insertvalue %13, %14[0] : !llvm.struct<(i64, i64, i64)>
        %16 = llvm.insertvalue %12, %15[1] : !llvm.struct<(i64, i64, i64)>
        %17 = llvm.insertvalue %11, %16[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %17 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @caml_initialize(!llvm.ptr<1>, !llvm.ptr<1>) -> i64
      llvm.func cc_10 @camlFloat_array_get_set_length__test_9(%arg0: i64, %arg1: i64, %arg2: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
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
        %12 = llvm.mlir.constant(24 : i64) : i64
        %13 = llvm.load %1 : !llvm.ptr -> i64
        %14 = llvm.sub %13, %12 : i64
        %15 = llvm.load %3 : !llvm.ptr -> i64
        %16 = llvm.inttoptr %15 : i64 to !llvm.ptr
        %17 = llvm.getelementptr %16[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %18 = llvm.load %17 : !llvm.ptr -> i64
        %19 = llvm.icmp "uge" %14, %18 : i64
        llvm.store %14, %1 : i64, !llvm.ptr
        llvm.cond_br %19, ^bb2, ^bb1
      ^bb1:  // pred: ^bb0
        %20 = llvm.mlir.constant(0 : i64) : i64
        %21 = llvm.mlir.constant(1 : i32) : i32
        %22 = llvm.mlir.constant(3 : i32) : i32
        %23 = llvm.mlir.constant(2 : i64) : i64
        %24 = llvm.load %3 : !llvm.ptr -> i64
        %25 = llvm.mlir.addressof @caml_alloc_small_dispatch : !llvm.ptr
        %26 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %27 = llvm.load %1 : !llvm.ptr -> i64
        %28 = llvm.load %3 : !llvm.ptr -> i64
        %29 = llvm.mlir.constant(0 : i64) : i64
        %30 = llvm.call cc_11 %26(%28, %27, %25, %29, %24, %23, %22, %21, %20) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i64, i32, i32, i64) -> !llvm.struct<(i64, i64, i64)>
        %31 = llvm.extractvalue %30[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %31, %3 : i64, !llvm.ptr
        %32 = llvm.extractvalue %30[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %32, %1 : i64, !llvm.ptr
        %33 = llvm.extractvalue %30[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb2
      ^bb2:  // 2 preds: ^bb0, ^bb1
        %34 = llvm.load %1 : !llvm.ptr -> i64
        %35 = llvm.inttoptr %34 : i64 to !llvm.ptr
        %36 = llvm.mlir.constant(2302 : i64) : i64
        llvm.store %36, %35 : i64, !llvm.ptr
        %37 = llvm.mlir.constant(8 : i64) : i64
        %38 = llvm.add %34, %37 : i64
        %39 = llvm.inline_asm "", "=r,0" %38 : (i64) -> !llvm.ptr<1>
        %40 = llvm.getelementptr %39[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %10, %40 : f64, !llvm.ptr<1>
        %41 = llvm.getelementptr %39[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %11, %41 : f64, !llvm.ptr<1>
        %42 = llvm.getelementptr %39[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %43 = llvm.load %42 : !llvm.ptr<1> -> i64
        %44 = llvm.mlir.constant(9 : i64) : i64
        %45 = llvm.lshr %43, %44 : i64
        %46 = llvm.mlir.constant(1 : i64) : i64
        %47 = llvm.or %45, %46 : i64
        %48 = llvm.mlir.constant(1 : i64) : i64
        %49 = llvm.getelementptr %39[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %50 = llvm.load %49 : !llvm.ptr<1> -> i64
        %51 = llvm.mlir.constant(9 : i64) : i64
        %52 = llvm.lshr %50, %51 : i64
        %53 = llvm.mlir.constant(1 : i64) : i64
        %54 = llvm.or %52, %53 : i64
        %55 = llvm.mlir.constant(1 : i64) : i64
        %56 = llvm.icmp "sge" %48, %55 : i64
        %57 = llvm.mlir.constant(3 : i64) : i64
        %58 = llvm.mlir.constant(1 : i64) : i64
        %59 = llvm.select %56, %57, %58 : i1, i64
        %60 = llvm.mlir.constant(3 : i64) : i64
        %61 = llvm.icmp "eq" %59, %60 : i64
        llvm.cond_br %61, ^bb3, ^bb4
      ^bb3:  // pred: ^bb2
        %62 = llvm.icmp "slt" %48, %54 : i64
        %63 = llvm.mlir.constant(3 : i64) : i64
        %64 = llvm.mlir.constant(1 : i64) : i64
        %65 = llvm.select %62, %63, %64 : i1, i64
        llvm.br ^bb5(%65 : i64)
      ^bb4:  // pred: ^bb2
        %66 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb5(%66 : i64)
      ^bb5(%67: i64):  // 2 preds: ^bb3, ^bb4
        %68 = llvm.mlir.constant(3 : i64) : i64
        %69 = llvm.icmp "eq" %67, %68 : i64
        llvm.cond_br %69, ^bb6, ^bb7
      ^bb6:  // pred: ^bb5
        %70 = llvm.mlir.constant(1 : i64) : i64
        %71 = llvm.lshr %48, %70 : i64
        %72 = llvm.getelementptr %39[%71] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f64
        %73 = llvm.load %72 : !llvm.ptr<1> -> f64
        llvm.br ^bb8(%73 : f64)
      ^bb7:  // pred: ^bb5
        %74 = llvm.mlir.addressof @caml_array_get : !llvm.ptr
        %75 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %76 = llvm.load %1 : !llvm.ptr -> i64
        %77 = llvm.load %3 : !llvm.ptr -> i64
        %78 = llvm.mlir.constant(0 : i64) : i64
        %79 = llvm.call cc_11 %75(%77, %76, %74, %78, %39, %48) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, i64) -> !llvm.struct<(i64, i64, ptr<1>)>
        %80 = llvm.extractvalue %79[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %80, %3 : i64, !llvm.ptr
        %81 = llvm.extractvalue %79[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %81, %1 : i64, !llvm.ptr
        %82 = llvm.extractvalue %79[2] : !llvm.struct<(i64, i64, ptr<1>)>
        %83 = llvm.load %82 : !llvm.ptr<1> -> f64
        llvm.br ^bb8(%83 : f64)
      ^bb8(%84: f64):  // 2 preds: ^bb6, ^bb7
        %85 = llvm.mlir.constant(3 : i64) : i64
        %86 = llvm.getelementptr %39[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %87 = llvm.load %86 : !llvm.ptr<1> -> i64
        %88 = llvm.mlir.constant(9 : i64) : i64
        %89 = llvm.lshr %87, %88 : i64
        %90 = llvm.mlir.constant(1 : i64) : i64
        %91 = llvm.or %89, %90 : i64
        %92 = llvm.mlir.constant(1 : i64) : i64
        %93 = llvm.icmp "sge" %85, %92 : i64
        %94 = llvm.mlir.constant(3 : i64) : i64
        %95 = llvm.mlir.constant(1 : i64) : i64
        %96 = llvm.select %93, %94, %95 : i1, i64
        %97 = llvm.mlir.constant(3 : i64) : i64
        %98 = llvm.icmp "eq" %96, %97 : i64
        llvm.cond_br %98, ^bb9, ^bb10
      ^bb9:  // pred: ^bb8
        %99 = llvm.icmp "slt" %85, %91 : i64
        %100 = llvm.mlir.constant(3 : i64) : i64
        %101 = llvm.mlir.constant(1 : i64) : i64
        %102 = llvm.select %99, %100, %101 : i1, i64
        llvm.br ^bb11(%102 : i64)
      ^bb10:  // pred: ^bb8
        %103 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb11(%103 : i64)
      ^bb11(%104: i64):  // 2 preds: ^bb9, ^bb10
        %105 = llvm.mlir.constant(3 : i64) : i64
        %106 = llvm.icmp "eq" %104, %105 : i64
        llvm.cond_br %106, ^bb12, ^bb13
      ^bb12:  // pred: ^bb11
        %107 = llvm.mlir.constant(1 : i64) : i64
        %108 = llvm.lshr %85, %107 : i64
        %109 = llvm.getelementptr %39[%108] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f64
        %110 = llvm.load %109 : !llvm.ptr<1> -> f64
        llvm.br ^bb14(%110 : f64)
      ^bb13:  // pred: ^bb11
        %111 = llvm.mlir.addressof @caml_array_get : !llvm.ptr
        %112 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %113 = llvm.load %1 : !llvm.ptr -> i64
        %114 = llvm.load %3 : !llvm.ptr -> i64
        %115 = llvm.mlir.constant(0 : i64) : i64
        %116 = llvm.call cc_11 %112(%114, %113, %111, %115, %39, %85) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, i64) -> !llvm.struct<(i64, i64, ptr<1>)>
        %117 = llvm.extractvalue %116[0] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %117, %3 : i64, !llvm.ptr
        %118 = llvm.extractvalue %116[1] : !llvm.struct<(i64, i64, ptr<1>)>
        llvm.store %118, %1 : i64, !llvm.ptr
        %119 = llvm.extractvalue %116[2] : !llvm.struct<(i64, i64, ptr<1>)>
        %120 = llvm.load %119 : !llvm.ptr<1> -> f64
        llvm.br ^bb14(%120 : f64)
      ^bb14(%121: f64):  // 2 preds: ^bb12, ^bb13
        %122 = llvm.mlir.constant(3 : i64) : i64
        %123 = llvm.fadd %84, %121 : f64
        %124 = llvm.getelementptr %39[-1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %125 = llvm.load %124 : !llvm.ptr<1> -> i64
        %126 = llvm.mlir.constant(9 : i64) : i64
        %127 = llvm.lshr %125, %126 : i64
        %128 = llvm.mlir.constant(1 : i64) : i64
        %129 = llvm.or %127, %128 : i64
        %130 = llvm.mlir.constant(1 : i64) : i64
        %131 = llvm.icmp "sge" %122, %130 : i64
        %132 = llvm.mlir.constant(3 : i64) : i64
        %133 = llvm.mlir.constant(1 : i64) : i64
        %134 = llvm.select %131, %132, %133 : i1, i64
        %135 = llvm.mlir.constant(3 : i64) : i64
        %136 = llvm.icmp "eq" %134, %135 : i64
        llvm.cond_br %136, ^bb15, ^bb16
      ^bb15:  // pred: ^bb14
        %137 = llvm.icmp "slt" %122, %129 : i64
        %138 = llvm.mlir.constant(3 : i64) : i64
        %139 = llvm.mlir.constant(1 : i64) : i64
        %140 = llvm.select %137, %138, %139 : i1, i64
        llvm.br ^bb17(%140 : i64)
      ^bb16:  // pred: ^bb14
        %141 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb17(%141 : i64)
      ^bb17(%142: i64):  // 2 preds: ^bb15, ^bb16
        %143 = llvm.mlir.constant(3 : i64) : i64
        %144 = llvm.icmp "eq" %142, %143 : i64
        llvm.cond_br %144, ^bb18, ^bb19
      ^bb18:  // pred: ^bb17
        %145 = llvm.mlir.constant(1 : i64) : i64
        %146 = llvm.lshr %122, %145 : i64
        %147 = llvm.getelementptr %39[%146] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f64
        llvm.store %123, %147 : f64, !llvm.ptr<1>
        %148 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb22(%148 : i64)
      ^bb19:  // pred: ^bb17
        %149 = llvm.mlir.constant(16 : i64) : i64
        %150 = llvm.load %1 : !llvm.ptr -> i64
        %151 = llvm.sub %150, %149 : i64
        %152 = llvm.load %3 : !llvm.ptr -> i64
        %153 = llvm.inttoptr %152 : i64 to !llvm.ptr
        %154 = llvm.getelementptr %153[0] : (!llvm.ptr) -> !llvm.ptr, i8
        %155 = llvm.load %154 : !llvm.ptr -> i64
        %156 = llvm.icmp "uge" %151, %155 : i64
        llvm.store %151, %1 : i64, !llvm.ptr
        llvm.cond_br %156, ^bb21, ^bb20
      ^bb20:  // pred: ^bb19
        %157 = llvm.mlir.constant(0 : i64) : i64
        %158 = llvm.mlir.constant(1 : i32) : i32
        %159 = llvm.mlir.constant(3 : i32) : i32
        %160 = llvm.mlir.constant(1 : i64) : i64
        %161 = llvm.load %3 : !llvm.ptr -> i64
        %162 = llvm.mlir.addressof @caml_alloc_small_dispatch : !llvm.ptr
        %163 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %164 = llvm.load %1 : !llvm.ptr -> i64
        %165 = llvm.load %3 : !llvm.ptr -> i64
        %166 = llvm.mlir.constant(0 : i64) : i64
        %167 = llvm.call cc_11 %163(%165, %164, %162, %166, %161, %160, %159, %158, %157) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64, i64, i32, i32, i64) -> !llvm.struct<(i64, i64, i64)>
        %168 = llvm.extractvalue %167[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %168, %3 : i64, !llvm.ptr
        %169 = llvm.extractvalue %167[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %169, %1 : i64, !llvm.ptr
        %170 = llvm.extractvalue %167[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb21
      ^bb21:  // 2 preds: ^bb19, ^bb20
        %171 = llvm.load %1 : !llvm.ptr -> i64
        %172 = llvm.inttoptr %171 : i64 to !llvm.ptr
        %173 = llvm.mlir.constant(1277 : i64) : i64
        llvm.store %173, %172 : i64, !llvm.ptr
        %174 = llvm.mlir.constant(8 : i64) : i64
        %175 = llvm.add %171, %174 : i64
        %176 = llvm.inline_asm "", "=r,0" %175 : (i64) -> !llvm.ptr<1>
        %177 = llvm.getelementptr %176[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %123, %177 : f64, !llvm.ptr<1>
        %178 = llvm.mlir.addressof @caml_array_set : !llvm.ptr
        %179 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %180 = llvm.load %1 : !llvm.ptr -> i64
        %181 = llvm.load %3 : !llvm.ptr -> i64
        %182 = llvm.mlir.constant(0 : i64) : i64
        %183 = llvm.call cc_11 %179(%181, %180, %178, %182, %39, %122, %176) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, i64, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %184 = llvm.extractvalue %183[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %184, %3 : i64, !llvm.ptr
        %185 = llvm.extractvalue %183[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %185, %1 : i64, !llvm.ptr
        %186 = llvm.extractvalue %183[2] : !llvm.struct<(i64, i64, i64)>
        llvm.br ^bb22(%186 : i64)
      ^bb22(%187: i64):  // 2 preds: ^bb18, ^bb21
        %188 = llvm.load %1 : !llvm.ptr -> i64
        %189 = llvm.load %3 : !llvm.ptr -> i64
        %190 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %191 = llvm.insertvalue %189, %190[0] : !llvm.struct<(i64, i64, i64)>
        %192 = llvm.insertvalue %188, %191[1] : !llvm.struct<(i64, i64, i64)>
        %193 = llvm.insertvalue %47, %192[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %193 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlFloat_array_get_set_length.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\F8?") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlFloat_array_get_set_length.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\04@") {addr_space = 0 : i32}
      llvm.func @caml_alloc_small_dispatch()
      llvm.func @caml_c_call()
      llvm.func @caml_array_get()
      llvm.func @caml_array_set()
      llvm.mlir.global external constant @camlFloat_array_get_set_length__test_9_closure_block() {addr_space = 0 : i32} : !llvm.struct<(i64, ptr, i64)> {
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
    @camlFloat_array_get_set_length__test_9_closure_block = constant { i64, ptr, i64 } { i64 3063, ptr @camlFloat_array_get_set_length__test_9, i64 108086391056891909 }
    @camlFloat_array_get_set_length__data_begin = global i64 0
    @camlFloat_array_get_set_length__data_end = global i64 0
    @camlFloat_array_get_set_length__code_begin = global i64 0
    @camlFloat_array_get_set_length__code_end = global i64 0

    @camlFloat_array_get_set_length = alias i64, getelementptr inbounds nuw (i8, ptr @camlFloat_array_get_set_length__mlir_block, i64 8)
    @camlFloat_array_get_set_length__test_9_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlFloat_array_get_set_length__test_9_closure_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlFloat_array_get_set_length__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = call i64 @caml_initialize(ptr addrspace(1) addrspacecast (ptr @camlFloat_array_get_set_length to ptr addrspace(1)), ptr addrspace(1) addrspacecast (ptr @camlFloat_array_get_set_length__test_9_closure to ptr addrspace(1)))
      %6 = load i64, ptr %3, align 4
      %7 = load i64, ptr %4, align 4
      %8 = insertvalue { i64, i64, i64 } undef, i64 %7, 0
      %9 = insertvalue { i64, i64, i64 } %8, i64 %6, 1
      %10 = insertvalue { i64, i64, i64 } %9, i64 1, 2
      ret { i64, i64, i64 } %10
    }

    declare i64 @caml_initialize(ptr addrspace(1), ptr addrspace(1))

    ; Function Attrs: noimplicitfloat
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
      store i64 %9, ptr %4, align 4
      br i1 %14, label %23, label %15

    15:                                               ; preds = %3
      %16 = load i64, ptr %5, align 4
      %17 = load i64, ptr %4, align 4
      %18 = load i64, ptr %5, align 4
      %19 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %18, i64 %17, ptr @caml_alloc_small_dispatch, i64 0, i64 %16, i64 2, i32 3, i32 1, i64 0)
      %20 = extractvalue { i64, i64, i64 } %19, 0
      store i64 %20, ptr %5, align 4
      %21 = extractvalue { i64, i64, i64 } %19, 1
      store i64 %21, ptr %4, align 4
      %22 = extractvalue { i64, i64, i64 } %19, 2
      br label %23

    23:                                               ; preds = %15, %3
      %24 = load i64, ptr %4, align 4
      %25 = inttoptr i64 %24 to ptr
      store i64 2302, ptr %25, align 4
      %26 = add i64 %24, 8
      %27 = call ptr addrspace(1) asm "", "=r,0"(i64 %26)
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

    38:                                               ; preds = %23
      %39 = icmp slt i64 1, %37
      %40 = select i1 %39, i64 3, i64 1
      br label %42

    41:                                               ; preds = %23
      br label %42

    42:                                               ; preds = %38, %41
      %43 = phi i64 [ 1, %41 ], [ %40, %38 ]
      %44 = icmp eq i64 %43, 3
      br i1 %44, label %45, label %48

    45:                                               ; preds = %42
      %46 = getelementptr double, ptr addrspace(1) %27, i64 0
      %47 = load double, ptr addrspace(1) %46, align 8
      br label %56

    48:                                               ; preds = %42
      %49 = load i64, ptr %4, align 4
      %50 = load i64, ptr %5, align 4
      %51 = call cc129 { i64, i64, ptr addrspace(1) } @caml_c_call(i64 %50, i64 %49, ptr @caml_array_get, i64 0, ptr addrspace(1) %27, i64 1)
      %52 = extractvalue { i64, i64, ptr addrspace(1) } %51, 0
      store i64 %52, ptr %5, align 4
      %53 = extractvalue { i64, i64, ptr addrspace(1) } %51, 1
      store i64 %53, ptr %4, align 4
      %54 = extractvalue { i64, i64, ptr addrspace(1) } %51, 2
      %55 = load double, ptr addrspace(1) %54, align 8
      br label %56

    56:                                               ; preds = %45, %48
      %57 = phi double [ %55, %48 ], [ %47, %45 ]
      %58 = getelementptr i64, ptr addrspace(1) %27, i32 -1
      %59 = load i64, ptr addrspace(1) %58, align 4
      %60 = lshr i64 %59, 9
      %61 = or i64 %60, 1
      br i1 true, label %62, label %65

    62:                                               ; preds = %56
      %63 = icmp slt i64 3, %61
      %64 = select i1 %63, i64 3, i64 1
      br label %66

    65:                                               ; preds = %56
      br label %66

    66:                                               ; preds = %62, %65
      %67 = phi i64 [ 1, %65 ], [ %64, %62 ]
      %68 = icmp eq i64 %67, 3
      br i1 %68, label %69, label %72

    69:                                               ; preds = %66
      %70 = getelementptr double, ptr addrspace(1) %27, i64 1
      %71 = load double, ptr addrspace(1) %70, align 8
      br label %80

    72:                                               ; preds = %66
      %73 = load i64, ptr %4, align 4
      %74 = load i64, ptr %5, align 4
      %75 = call cc129 { i64, i64, ptr addrspace(1) } @caml_c_call(i64 %74, i64 %73, ptr @caml_array_get, i64 0, ptr addrspace(1) %27, i64 3)
      %76 = extractvalue { i64, i64, ptr addrspace(1) } %75, 0
      store i64 %76, ptr %5, align 4
      %77 = extractvalue { i64, i64, ptr addrspace(1) } %75, 1
      store i64 %77, ptr %4, align 4
      %78 = extractvalue { i64, i64, ptr addrspace(1) } %75, 2
      %79 = load double, ptr addrspace(1) %78, align 8
      br label %80

    80:                                               ; preds = %69, %72
      %81 = phi double [ %79, %72 ], [ %71, %69 ]
      %82 = fadd double %57, %81
      %83 = getelementptr i64, ptr addrspace(1) %27, i32 -1
      %84 = load i64, ptr addrspace(1) %83, align 4
      %85 = lshr i64 %84, 9
      %86 = or i64 %85, 1
      br i1 true, label %87, label %90

    87:                                               ; preds = %80
      %88 = icmp slt i64 3, %86
      %89 = select i1 %88, i64 3, i64 1
      br label %91

    90:                                               ; preds = %80
      br label %91

    91:                                               ; preds = %87, %90
      %92 = phi i64 [ 1, %90 ], [ %89, %87 ]
      %93 = icmp eq i64 %92, 3
      br i1 %93, label %94, label %96

    94:                                               ; preds = %91
      %95 = getelementptr double, ptr addrspace(1) %27, i64 1
      store double %82, ptr addrspace(1) %95, align 8
      br label %124

    96:                                               ; preds = %91
      %97 = load i64, ptr %4, align 4
      %98 = sub i64 %97, 16
      %99 = load i64, ptr %5, align 4
      %100 = inttoptr i64 %99 to ptr
      %101 = getelementptr i8, ptr %100, i32 0
      %102 = load i64, ptr %101, align 4
      %103 = icmp uge i64 %98, %102
      store i64 %98, ptr %4, align 4
      br i1 %103, label %112, label %104

    104:                                              ; preds = %96
      %105 = load i64, ptr %5, align 4
      %106 = load i64, ptr %4, align 4
      %107 = load i64, ptr %5, align 4
      %108 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %107, i64 %106, ptr @caml_alloc_small_dispatch, i64 0, i64 %105, i64 1, i32 3, i32 1, i64 0)
      %109 = extractvalue { i64, i64, i64 } %108, 0
      store i64 %109, ptr %5, align 4
      %110 = extractvalue { i64, i64, i64 } %108, 1
      store i64 %110, ptr %4, align 4
      %111 = extractvalue { i64, i64, i64 } %108, 2
      br label %112

    112:                                              ; preds = %104, %96
      %113 = load i64, ptr %4, align 4
      %114 = inttoptr i64 %113 to ptr
      store i64 1277, ptr %114, align 4
      %115 = add i64 %113, 8
      %116 = call ptr addrspace(1) asm "", "=r,0"(i64 %115)
      %117 = getelementptr i64, ptr addrspace(1) %116, i32 0
      store double %82, ptr addrspace(1) %117, align 8
      %118 = load i64, ptr %4, align 4
      %119 = load i64, ptr %5, align 4
      %120 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %119, i64 %118, ptr @caml_array_set, i64 0, ptr addrspace(1) %27, i64 3, ptr addrspace(1) %116)
      %121 = extractvalue { i64, i64, i64 } %120, 0
      store i64 %121, ptr %5, align 4
      %122 = extractvalue { i64, i64, i64 } %120, 1
      store i64 %122, ptr %4, align 4
      %123 = extractvalue { i64, i64, i64 } %120, 2
      br label %124

    124:                                              ; preds = %94, %112
      %125 = phi i64 [ %123, %112 ], [ 1, %94 ]
      %126 = load i64, ptr %4, align 4
      %127 = load i64, ptr %5, align 4
      %128 = insertvalue { i64, i64, i64 } undef, i64 %127, 0
      %129 = insertvalue { i64, i64, i64 } %128, i64 %126, 1
      %130 = insertvalue { i64, i64, i64 } %129, i64 %33, 2
      ret { i64, i64, i64 } %130
    }

    declare void @caml_alloc_small_dispatch()

    declare void @caml_c_call()

    declare void @caml_array_get()

    declare void @caml_array_set()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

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

let%expect_test "empty_arrays_in_unit_with_mangled_name" =
  let t =
    test_compile_and_run_stdlib ~name:"empty-arrays"
      ~code:
        {|
    let empty_floats : float array = [||]
    let empty_ints : int array = [||]
    let length a = Array.length a

    let () =
      Printf.printf "%b %b\n" (empty_floats = Array.make 0 0.0)
        (compare empty_ints (Array.make 0 0) = 0);
      Printf.printf "%d %d\n" (length empty_floats) (length [||]);
      let generic () = [||] in
      Printf.printf "%b\n" (generic () == generic ())
  |}
  in
  verify_stdout t;
  [%expect {|
    true true
    0 0
    true
    |}]

let%expect_test "constant_array_literals_are_copied" =
  let t =
    test_compile_and_run_stdlib ~name:"constant_array_literals_are_copied"
      ~code:
        {|
    let floats = [| 1.5; 2.5; nan; infinity; -0.0; 1e-310 |]
    let ints = [| 1; 2; 3; 4; 5; max_int; min_int |]
    let chars = [| 'a'; 'b'; 'c'; 'd'; 'e' |]
    let fresh () = [| 1.0; 2.0; 3.0; 4.0; 5.0 |]

    let () =
      Array.iter (Printf.printf "%h ") floats;
      print_newline ();
      Array.iter (Printf.printf "%d ") ints;
      print_newline ();
      Array.iter print_char chars;
      print_newline ();
      let x = fresh () in
      x.(0) <- 9.0;
      Printf.printf "%g %g %b\n" x.(0) (fresh ()).(0) (fresh () == fresh ());
      Gc.full_major ();
      Printf.printf "%g\n" (Array.fold_left ( +. ) 0. (fresh ()))
  |}
  in
  verify_stdout t;
  [%expect
    {|
    0x1.8p+0 0x1.4p+1 nan infinity -0x0p+0 0x0.012688b70e62bp-1022
    1 2 3 4 5 4611686018427387903 -4611686018427387904
    abcde
    9 1 false
    15
    |}]
