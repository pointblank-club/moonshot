open Helpers

let%expect_test "function definition" =
  let t =
    test_compile ~name:"function_def"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    let add x y = x + y
    |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc2 = loc("function_def.ml":3:19)
    ocaml.module @Function_def {
      ocaml.module_block "camlFunction_def"(1), "camlFunction_def__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlFunction_def__add_5_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlFunction_def" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
      } loc(#loc)
      ocaml.function @add("camlFunction_def__add_5") : (!ocaml.int, !ocaml.int) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.int loc("function_def.ml":3:19), %arg1: !ocaml.int loc("function_def.ml":3:19)):
        %0 = ocaml.binop "+" %arg0, %arg1 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc2)
        ocaml.return %0 : !ocaml.int loc(#loc2)
      } loc(#loc2)
      ocaml.static_closure "camlFunction_def__add_5_closure" = "camlFunction_def__add_5" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("function_def.ml":3:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlFunction_def__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlFunction_def : i64 {
        %0 = llvm.mlir.addressof @camlFunction_def__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlFunction_def__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlFunction_def : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func @camlFunction_def__entry() -> i64 {
        %0 = llvm.mlir.addressof @camlFunction_def__add_5_closure : !llvm.ptr
        %1 = llvm.mlir.addressof @camlFunction_def : !llvm.ptr
        %2 = llvm.getelementptr %1[0] : (!llvm.ptr) -> !llvm.ptr, i64
        %3 = llvm.ptrtoint %0 : !llvm.ptr to i64
        llvm.call @caml_initialize(%2, %3) : (!llvm.ptr, i64) -> ()
        %4 = llvm.mlir.constant(1 : i64) : i64
        %5 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %5 : i64
      }
      llvm.func @caml_initialize(!llvm.ptr, i64)
      llvm.func @camlFunction_def__add_5(%arg0: i64, %arg1: i64) -> i64 {
        %0 = llvm.add %arg0, %arg1 : i64
        %1 = llvm.mlir.constant(1 : i64) : i64
        %2 = llvm.sub %0, %1 : i64
        llvm.return %2 : i64
      }
      llvm.func @camlFunction_def__add_5_abi(%arg0: i64, %arg1: i64, %arg2: i64, %arg3: i64, %arg4: i64) -> !llvm.struct<(i64, i64, i64)> {
        %0 = llvm.inttoptr %arg0 : i64 to !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %2 = llvm.call @camlFunction_def__add_5(%arg2, %arg3) : (i64, i64) -> i64
        %3 = llvm.load %1 : !llvm.ptr -> i64
        %4 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %5 = llvm.insertvalue %arg0, %4[0] : !llvm.struct<(i64, i64, i64)>
        %6 = llvm.insertvalue %3, %5[1] : !llvm.struct<(i64, i64, i64)>
        %7 = llvm.insertvalue %2, %6[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %7 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @caml_curry2(i64, i64, i64, i64) -> !llvm.struct<(i64, i64, i64)>
      llvm.mlir.global external @camlFunction_def__add_5_closure_block() {addr_space = 0 : i32} : !llvm.struct<(i64, ptr, i64, ptr)> {
        %0 = llvm.mlir.addressof @camlFunction_def__add_5_abi : !llvm.ptr
        %1 = llvm.mlir.constant(180143985094819847 : i64) : i64
        %2 = llvm.mlir.addressof @caml_curry2 : !llvm.ptr
        %3 = llvm.mlir.constant(4087 : i64) : i64
        %4 = llvm.mlir.undef : !llvm.struct<(i64, ptr, i64, ptr)>
        %5 = llvm.insertvalue %3, %4[0] : !llvm.struct<(i64, ptr, i64, ptr)>
        %6 = llvm.insertvalue %2, %5[1] : !llvm.struct<(i64, ptr, i64, ptr)>
        %7 = llvm.insertvalue %1, %6[2] : !llvm.struct<(i64, ptr, i64, ptr)>
        %8 = llvm.insertvalue %0, %7[3] : !llvm.struct<(i64, ptr, i64, ptr)>
        llvm.return %8 : !llvm.struct<(i64, ptr, i64, ptr)>
      }
      llvm.mlir.alias external @camlFunction_def__add_5_closure : i64 {
        %0 = llvm.mlir.addressof @camlFunction_def__add_5_closure_block : !llvm.ptr
        %1 = llvm.getelementptr %0[1] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlFunction_def__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFunction_def__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFunction_def__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlFunction_def__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'function_def.ml'
    source_filename = "function_def.ml"

    @camlFunction_def__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlFunction_def__gc_roots = global [2 x ptr] [ptr @camlFunction_def, ptr null]
    @camlFunction_def__add_5_closure_block = global { i64, ptr, i64, ptr } { i64 4087, ptr @caml_curry2, i64 180143985094819847, ptr @camlFunction_def__add_5_abi }
    @camlFunction_def__data_begin = global i64 0
    @camlFunction_def__data_end = global i64 0
    @camlFunction_def__code_begin = global i64 0
    @camlFunction_def__code_end = global i64 0

    @camlFunction_def = alias i64, getelementptr inbounds nuw (i8, ptr @camlFunction_def__mlir_block, i64 8)
    @camlFunction_def__add_5_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlFunction_def__add_5_closure_block, i64 8)

    define i64 @camlFunction_def__entry() {
      call void @caml_initialize(ptr @camlFunction_def, i64 ptrtoint (ptr @camlFunction_def__add_5_closure to i64))
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

    define i64 @camlFunction_def__add_5(i64 %0, i64 %1) {
      %3 = add i64 %0, %1
      %4 = sub i64 %3, 1
      ret i64 %4
    }

    define ocamlcc { i64, i64, i64 } @camlFunction_def__add_5_abi(i64 %0, i64 %1, i64 %2, i64 %3, i64 %4) {
      %6 = inttoptr i64 %0 to ptr
      %7 = getelementptr i8, ptr %6, i32 8
      store i64 %1, ptr %7, align 4
      %8 = call i64 @camlFunction_def__add_5(i64 %2, i64 %3)
      %9 = load i64, ptr %7, align 4
      %10 = insertvalue { i64, i64, i64 } undef, i64 %0, 0
      %11 = insertvalue { i64, i64, i64 } %10, i64 %9, 1
      %12 = insertvalue { i64, i64, i64 } %11, i64 %8, 2
      ret { i64, i64, i64 } %12
    }

    declare ocamlcc { i64, i64, i64 } @caml_curry2(i64, i64, i64, i64)

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "function call" =
  let t =
    test_compile ~name:"function_call"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    let add x y = x + y
    let res = add 1 2
    |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc6 = loc("function_call.ml":3:19)
    ocaml.module @Function_call {
      ocaml.module_block "camlFunction_call"(2), "camlFunction_call__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlFunction_call__add_5_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlFunction_call" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
        %4 = ocaml.constant 1 : !ocaml.int loc(#loc2)
        %5 = ocaml.constant 2 : !ocaml.int loc(#loc3)
        %6 = ocaml.call "add"("camlFunction_call__add_5") (%4, %5) : (!ocaml.int, !ocaml.int) -> !ocaml.int loc(#loc4)
        %7 = ocaml.global "camlFunction_call" : !ocaml.value loc(#loc5)
        %8 = ocaml.block_set %7[1] = %6 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc5)
      } loc(#loc)
      ocaml.function @add("camlFunction_call__add_5") : (!ocaml.int, !ocaml.int) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.int loc("function_call.ml":3:19), %arg1: !ocaml.int loc("function_call.ml":3:19)):
        %0 = ocaml.binop "+" %arg0, %arg1 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc6)
        ocaml.return %0 : !ocaml.int loc(#loc6)
      } loc(#loc6)
      ocaml.static_closure "camlFunction_call__add_5_closure" = "camlFunction_call__add_5" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("function_call.ml":3:5)
    #loc2 = loc("function_call.ml":4:19)
    #loc3 = loc("function_call.ml":4:21)
    #loc4 = loc("function_call.ml":4:15)
    #loc5 = loc("function_call.ml":4:5)
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'function_call.ml'
    source_filename = "function_call.ml"

    @camlFunction_call__mlir_block = global [3 x i64] [i64 2816, i64 1, i64 1]
    @camlFunction_call__gc_roots = global [2 x ptr] [ptr @camlFunction_call, ptr null]
    @camlFunction_call__add_5_closure_block = global { i64, ptr, i64, ptr } { i64 4087, ptr @caml_curry2, i64 180143985094819847, ptr @camlFunction_call__add_5_abi }
    @camlFunction_call__data_begin = global i64 0
    @camlFunction_call__data_end = global i64 0
    @camlFunction_call__code_begin = global i64 0
    @camlFunction_call__code_end = global i64 0

    @camlFunction_call = alias i64, getelementptr inbounds nuw (i8, ptr @camlFunction_call__mlir_block, i64 8)
    @camlFunction_call__add_5_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlFunction_call__add_5_closure_block, i64 8)

    define i64 @camlFunction_call__entry() {
      call void @caml_initialize(ptr @camlFunction_call, i64 ptrtoint (ptr @camlFunction_call__add_5_closure to i64))
      %1 = call i64 @camlFunction_call__add_5(i64 3, i64 5)
      store i64 %1, ptr getelementptr (i8, ptr @camlFunction_call, i64 8), align 4
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

    define i64 @camlFunction_call__add_5(i64 %0, i64 %1) {
      %3 = add i64 %0, %1
      %4 = sub i64 %3, 1
      ret i64 %4
    }

    define ocamlcc { i64, i64, i64 } @camlFunction_call__add_5_abi(i64 %0, i64 %1, i64 %2, i64 %3, i64 %4) {
      %6 = inttoptr i64 %0 to ptr
      %7 = getelementptr i8, ptr %6, i32 8
      store i64 %1, ptr %7, align 4
      %8 = call i64 @camlFunction_call__add_5(i64 %2, i64 %3)
      %9 = load i64, ptr %7, align 4
      %10 = insertvalue { i64, i64, i64 } undef, i64 %0, 0
      %11 = insertvalue { i64, i64, i64 } %10, i64 %9, 1
      %12 = insertvalue { i64, i64, i64 } %11, i64 %8, 2
      ret { i64, i64, i64 } %12
    }

    declare ocamlcc { i64, i64, i64 } @caml_curry2(i64, i64, i64, i64)

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

(* [let f = fun x -> ...] shares its typed tree with [let f x = ...], so it
   lowers to the same ocaml.function. *)
let%expect_test "anonymous function binding" =
  let t =
    test_compile ~name:"function_anon"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    let increment = fun x -> x + 1
    |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc2 = loc("function_anon.ml":3:30)
    ocaml.module @Function_anon {
      ocaml.module_block "camlFunction_anon"(1), "camlFunction_anon__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlFunction_anon__increment_5_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlFunction_anon" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
      } loc(#loc)
      ocaml.function @increment("camlFunction_anon__increment_5") : (!ocaml.int) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.int loc("function_anon.ml":3:30)):
        %0 = ocaml.constant 1 : !ocaml.int loc(#loc3)
        %1 = ocaml.binop "+" %arg0, %0 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc2)
        ocaml.return %1 : !ocaml.int loc(#loc2)
      } loc(#loc2)
      ocaml.static_closure "camlFunction_anon__increment_5_closure" = "camlFunction_anon__increment_5" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("function_anon.ml":3:5)
    #loc3 = loc("function_anon.ml":3:34)
    |}]

(* One parameter, a negative literal argument, and a bool result: the tag
   arithmetic and the result type both differ from the two-int case above. *)
let%expect_test "function single param" =
  let t =
    test_compile ~name:"function_single"
      ~code:
        {|
    external ( < ) : int -> int -> bool = "%lessthan"
    let is_neg x = x < 0
    let res = is_neg (-5)
    |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc5 = loc("function_single.ml":3:20)
    ocaml.module @Function_single {
      ocaml.module_block "camlFunction_single"(2), "camlFunction_single__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlFunction_single__is_neg_5_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlFunction_single" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
        %4 = ocaml.constant -5 : !ocaml.int loc(#loc2)
        %5 = ocaml.call "is_neg"("camlFunction_single__is_neg_5") (%4) : (!ocaml.int) -> !ocaml.bool loc(#loc3)
        %6 = ocaml.global "camlFunction_single" : !ocaml.value loc(#loc4)
        %7 = ocaml.block_set %6[1] = %5 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc4)
      } loc(#loc)
      ocaml.function @is_neg("camlFunction_single__is_neg_5") : (!ocaml.int) -> !ocaml.bool {
      ^bb0(%arg0: !ocaml.int loc("function_single.ml":3:20)):
        %0 = ocaml.constant 0 : !ocaml.int loc(#loc6)
        %1 = ocaml.cmp "lt" %arg0, %0 : !ocaml.int -> !ocaml.bool loc(#loc5)
        ocaml.return %1 : !ocaml.bool loc(#loc5)
      } loc(#loc5)
      ocaml.static_closure "camlFunction_single__is_neg_5_closure" = "camlFunction_single__is_neg_5" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("function_single.ml":3:5)
    #loc2 = loc("function_single.ml":4:22)
    #loc3 = loc("function_single.ml":4:15)
    #loc4 = loc("function_single.ml":4:5)
    #loc6 = loc("function_single.ml":3:24)
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'function_single.ml'
    source_filename = "function_single.ml"

    @camlFunction_single__mlir_block = global [3 x i64] [i64 2816, i64 1, i64 1]
    @camlFunction_single__gc_roots = global [2 x ptr] [ptr @camlFunction_single, ptr null]
    @camlFunction_single__is_neg_5_closure_block = global { i64, ptr, i64 } { i64 3063, ptr @camlFunction_single__is_neg_5_abi, i64 108086391056891909 }
    @camlFunction_single__data_begin = global i64 0
    @camlFunction_single__data_end = global i64 0
    @camlFunction_single__code_begin = global i64 0
    @camlFunction_single__code_end = global i64 0

    @camlFunction_single = alias i64, getelementptr inbounds nuw (i8, ptr @camlFunction_single__mlir_block, i64 8)
    @camlFunction_single__is_neg_5_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlFunction_single__is_neg_5_closure_block, i64 8)

    define i64 @camlFunction_single__entry() {
      call void @caml_initialize(ptr @camlFunction_single, i64 ptrtoint (ptr @camlFunction_single__is_neg_5_closure to i64))
      %1 = call i64 @camlFunction_single__is_neg_5(i64 -9)
      store i64 %1, ptr getelementptr (i8, ptr @camlFunction_single, i64 8), align 4
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

    define i64 @camlFunction_single__is_neg_5(i64 %0) {
      %2 = icmp slt i64 %0, 1
      %3 = select i1 %2, i64 3, i64 1
      ret i64 %3
    }

    define ocamlcc { i64, i64, i64 } @camlFunction_single__is_neg_5_abi(i64 %0, i64 %1, i64 %2, i64 %3) {
      %5 = inttoptr i64 %0 to ptr
      %6 = getelementptr i8, ptr %5, i32 8
      store i64 %1, ptr %6, align 4
      %7 = call i64 @camlFunction_single__is_neg_5(i64 %2)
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
