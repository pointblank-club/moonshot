open Helpers

let%expect_test "record_boxed_ir" =
  let t =
    test_compile ~name:"record_boxed_ir"
      ~code:
        {|
    type t = { x : int; mutable y : int }

    let test () =
      let r = { x = 10; y = 20 } in
      r.y <- r.x;
      r.y
  |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc2 = loc("record_boxed_ir.ml":5:7)
    ocaml.module @Record_boxed_ir {
      ocaml.module_block "camlRecord_boxed_ir"(1), "camlRecord_boxed_ir__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlRecord_boxed_ir__test_9_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlRecord_boxed_ir" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
      } loc(#loc)
      ocaml.function @test("camlRecord_boxed_ir__test_9") : (!ocaml.unit) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.unit loc("record_boxed_ir.ml":5:7)):
        %0 = ocaml.constant 10 : !ocaml.int loc(#loc3)
        %1 = ocaml.constant 20 : !ocaml.int loc(#loc4)
        %2 = ocaml.alloc_record(%0, %1) : (!ocaml.int, !ocaml.int) -> !ocaml.record loc(#loc5)
        %3 = ocaml.record_get %2[0] : !ocaml.record -> !ocaml.int loc(#loc6)
        %4 = ocaml.record_set %2[1] = %3 : !ocaml.record, !ocaml.int -> !ocaml.unit loc(#loc7)
        %5 = ocaml.record_get %2[1] : !ocaml.record -> !ocaml.int loc(#loc8)
        ocaml.return %5 : !ocaml.int loc(#loc2)
      } loc(#loc2)
      ocaml.static_closure "camlRecord_boxed_ir__test_9_closure" = "camlRecord_boxed_ir__test_9" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("record_boxed_ir.ml":4:5)
    #loc3 = loc("record_boxed_ir.ml":5:21)
    #loc4 = loc("record_boxed_ir.ml":5:29)
    #loc5 = loc("record_boxed_ir.ml":5:15)
    #loc6 = loc("record_boxed_ir.ml":6:14)
    #loc7 = loc("record_boxed_ir.ml":6:7)
    #loc8 = loc("record_boxed_ir.ml":7:7)
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'record_boxed_ir.ml'
    source_filename = "record_boxed_ir.ml"

    @camlRecord_boxed_ir__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlRecord_boxed_ir__gc_roots = global [2 x ptr] [ptr @camlRecord_boxed_ir, ptr null]
    @camlRecord_boxed_ir__test_9_closure_block = global { i64, ptr, i64 } { i64 3063, ptr @camlRecord_boxed_ir__test_9_abi, i64 108086391056891909 }
    @camlRecord_boxed_ir__data_begin = global i64 0
    @camlRecord_boxed_ir__data_end = global i64 0
    @camlRecord_boxed_ir__code_begin = global i64 0
    @camlRecord_boxed_ir__code_end = global i64 0

    @camlRecord_boxed_ir = alias i64, getelementptr inbounds nuw (i8, ptr @camlRecord_boxed_ir__mlir_block, i64 8)
    @camlRecord_boxed_ir__test_9_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlRecord_boxed_ir__test_9_closure_block, i64 8)

    define i64 @camlRecord_boxed_ir__entry() {
      call void @caml_initialize(ptr @camlRecord_boxed_ir, i64 ptrtoint (ptr @camlRecord_boxed_ir__test_9_closure to i64))
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

    define i64 @camlRecord_boxed_ir__test_9(i64 %0) {
      %2 = call ptr @caml_alloc(i64 2, i32 0)
      %3 = getelementptr i64, ptr %2, i32 0
      store i64 21, ptr %3, align 4
      %4 = getelementptr i64, ptr %2, i32 1
      store i64 41, ptr %4, align 4
      %5 = getelementptr i64, ptr %2, i32 0
      %6 = load i64, ptr %5, align 4
      %7 = getelementptr i64, ptr %2, i32 1
      store i64 %6, ptr %7, align 4
      %8 = getelementptr i64, ptr %2, i32 1
      %9 = load i64, ptr %8, align 4
      ret i64 %9
    }

    declare ptr @caml_alloc(i64, i32)

    define ocamlcc { i64, i64, i64 } @camlRecord_boxed_ir__test_9_abi(i64 %0, i64 %1, i64 %2, i64 %3) {
      %5 = inttoptr i64 %0 to ptr
      %6 = getelementptr i8, ptr %5, i32 8
      store i64 %1, ptr %6, align 4
      %7 = call i64 @camlRecord_boxed_ir__test_9(i64 %2)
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

let%expect_test "record_execution" =
  let t =
    test_compile_and_run ~name:"record_execution"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    external print_int : int -> unit = "print_int"

    type t = { x : int; mutable y : int }

    let sum_t r = r.x + r.y

    let () =
      let r = { x = 10; y = 20 } in
      print_int (sum_t r);
      r.y <- 30;
      print_int r.y;
      let r2 = { r with x = 5 } in
      print_int (sum_t r2)
  |}
  in
  verify_stdout t;
  [%expect {|
    30
    30
    35
    |}]
