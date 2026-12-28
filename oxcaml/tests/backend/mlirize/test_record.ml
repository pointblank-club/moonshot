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
    ; ModuleID = 'Record_boxed_ir'
    source_filename = "record_boxed_ir.ml"

    @camlRecord_boxed_ir__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlRecord_boxed_ir__gc_roots = global [2 x ptr] [ptr @camlRecord_boxed_ir, ptr null]
    @camlRecord_boxed_ir__test_9_closure_block = constant { i64, ptr, i64 } { i64 3063, ptr @camlRecord_boxed_ir__test_9, i64 108086391056891909 }
    @camlRecord_boxed_ir__data_begin = global i64 0
    @camlRecord_boxed_ir__data_end = global i64 0
    @camlRecord_boxed_ir__code_begin = global i64 0
    @camlRecord_boxed_ir__code_end = global i64 0

    @camlRecord_boxed_ir = alias i64, getelementptr inbounds nuw (i8, ptr @camlRecord_boxed_ir__mlir_block, i64 8)
    @camlRecord_boxed_ir__test_9_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlRecord_boxed_ir__test_9_closure_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlRecord_boxed_ir__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %6, i64 %5, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlRecord_boxed_ir to ptr addrspace(1)), ptr addrspace(1) addrspacecast (ptr @camlRecord_boxed_ir__test_9_closure to ptr addrspace(1)))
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

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlRecord_boxed_ir__test_9(i64 %0, i64 %1, i64 %2) #0 gc "statepoint-example" {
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
      %28 = getelementptr i64, ptr addrspace(1) %25, i32 0
      %29 = load i64, ptr addrspace(1) %28, align 4
      %30 = getelementptr i64, ptr addrspace(1) %25, i32 1
      store i64 %29, ptr addrspace(1) %30, align 4
      %31 = getelementptr i64, ptr addrspace(1) %25, i32 1
      %32 = load i64, ptr addrspace(1) %31, align 4
      %33 = load i64, ptr %4, align 4
      %34 = load i64, ptr %5, align 4
      %35 = insertvalue { i64, i64, i64 } undef, i64 %34, 0
      %36 = insertvalue { i64, i64, i64 } %35, i64 %33, 1
      %37 = insertvalue { i64, i64, i64 } %36, i64 %32, 2
      ret { i64, i64, i64 } %37
    }

    declare void @caml_alloc_small_dispatch()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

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
