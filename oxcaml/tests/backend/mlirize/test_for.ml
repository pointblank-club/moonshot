open Helpers

let%expect_test "for_upto_ir" =
  let t =
    test_compile ~name:"for_upto_ir"
      ~code:
        {|
    external print_int : int -> unit = "print_int"

    let test () =
      for i = 0 to 3 do
        print_int i
      done
  |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc2 = loc("for_upto_ir.ml":5:7)
    ocaml.module @For_upto_ir {
      ocaml.module_block "camlFor_upto_ir"(1), "camlFor_upto_ir__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlFor_upto_ir__test_5_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlFor_upto_ir" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
      } loc(#loc)
      ocaml.function @test("camlFor_upto_ir__test_5") : (!ocaml.unit) -> !ocaml.unit {
      ^bb0(%arg0: !ocaml.unit loc("for_upto_ir.ml":5:7)):
        %0 = ocaml.constant 3 : !ocaml.int loc(#loc3)
        %1 = ocaml.constant 0 : !ocaml.int loc(#loc4)
        %2 = ocaml.for %1 to %0 dir "upto" : !ocaml.int, !ocaml.int -> !ocaml.unit {
        ^bb0(%arg1: !ocaml.int loc("for_upto_ir.ml":5:7)):
          %3 = ocaml.extern_call @print_int(%arg1) : (!ocaml.int) -> !ocaml.unit loc(#loc5)
        } loc(#loc2)
        ocaml.return %2 : !ocaml.unit loc(#loc2)
      } loc(#loc2)
      ocaml.extern @print_int {target = "print_int"} : (!ocaml.int) -> !ocaml.unit loc(#loc5)
      ocaml.static_closure "camlFor_upto_ir__test_5_closure" = "camlFor_upto_ir__test_5" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("for_upto_ir.ml":4:5)
    #loc3 = loc("for_upto_ir.ml":5:20)
    #loc4 = loc("for_upto_ir.ml":5:15)
    #loc5 = loc("for_upto_ir.ml":6:9)
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'for_upto_ir.ml'
    source_filename = "for_upto_ir.ml"

    @camlFor_upto_ir__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlFor_upto_ir__gc_roots = global [2 x ptr] [ptr @camlFor_upto_ir, ptr null]
    @caml_state = external thread_local global ptr
    @camlFor_upto_ir__test_5_closure_block = global { i64, ptr, i64 } { i64 3063, ptr @camlFor_upto_ir__test_5_abi, i64 108086391056891909 }
    @camlFor_upto_ir__data_begin = global i64 0
    @camlFor_upto_ir__data_end = global i64 0
    @camlFor_upto_ir__code_begin = global i64 0
    @camlFor_upto_ir__code_end = global i64 0

    @camlFor_upto_ir = alias i64, getelementptr inbounds nuw (i8, ptr @camlFor_upto_ir__mlir_block, i64 8)
    @camlFor_upto_ir__test_5_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlFor_upto_ir__test_5_closure_block, i64 8)

    define i64 @camlFor_upto_ir__entry() {
      call void @caml_initialize(ptr @camlFor_upto_ir, i64 ptrtoint (ptr @camlFor_upto_ir__test_5_closure to i64))
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

    define i64 @camlFor_upto_ir__test_5(i64 %0) {
      br i1 true, label %2, label %13

    2:                                                ; preds = %11, %1
      %3 = phi i64 [ %12, %11 ], [ 1, %1 ]
      %4 = load ptr, ptr @caml_state, align 8
      %5 = ptrtoint ptr %4 to i64
      %6 = getelementptr i8, ptr %4, i32 8
      %7 = load ptr, ptr %6, align 8
      %8 = ptrtoint ptr %7 to i64
      %9 = call cc129 i64 @caml_c_call(i64 %5, i64 %8, ptr @print_int, i64 0, i64 %3)
      %10 = icmp eq i64 %3, 7
      br i1 %10, label %13, label %11

    11:                                               ; preds = %2
      %12 = add i64 %3, 2
      br label %2

    13:                                               ; preds = %2, %1
      ret i64 1
    }

    declare i64 @print_int(i64)

    declare cc129 i64 @caml_c_call(i64, i64, ptr, i64)

    define ocamlcc { i64, i64, i64 } @camlFor_upto_ir__test_5_abi(i64 %0, i64 %1, i64 %2, i64 %3) {
      %5 = inttoptr i64 %0 to ptr
      %6 = getelementptr i8, ptr %5, i32 8
      store i64 %1, ptr %6, align 4
      %7 = call i64 @camlFor_upto_ir__test_5(i64 %2)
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

let%expect_test "for_upto_downto_empty_execution" =
  let t =
    test_compile_and_run ~name:"for_upto_downto_empty_execution"
      ~code:
        {|
    external print_int : int -> unit = "print_int"

    let () =
      for i = 1 to 3 do
        print_int i
      done;
      for j = 3 downto 1 do
        print_int j
      done;
      for k = 5 to 2 do
        print_int k
      done;
      for m = 1 downto 5 do
        print_int m
      done;
      print_int 99
  |}
  in
  verify_stdout t;
  [%expect {|
    1
    2
    3
    3
    2
    1
    99
    |}]

let%expect_test "for_nested_with_if" =
  let t =
    test_compile_and_run ~name:"for_nested_with_if"
      ~code:
        {|
    external ( = ) : int -> int -> bool = "%equal"
    external print_int : int -> unit = "print_int"

    let () =
      for i = 1 to 2 do
        for j = 1 to 3 do
          if j = 2 then print_int (i) else ()
        done
      done
  |}
  in
  verify_stdout t;
  [%expect {|
    1
    2
    |}]

let%expect_test "for_update_ref" =
  let t =
    test_compile_and_run ~name:"for_update_ref"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    external print_int : int -> unit = "print_int"

    type 'a ref = { mutable contents : 'a }
    external ref : 'a -> 'a ref = "%makemutable"
    external ( ! ) : 'a ref -> 'a = "%field0"
    external ( := ) : 'a ref -> 'a -> unit = "%setfield0"

    let () =
      let sum = ref 0 in
      for i = 1 to 5 do
        sum := !sum + i
      done;
      print_int !sum
  |}
  in
  verify_stdout t;
  [%expect {|
    15
    |}]
