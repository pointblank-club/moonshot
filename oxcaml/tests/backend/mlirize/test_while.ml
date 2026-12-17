open Helpers

let%expect_test "while_ir" =
  let t =
    test_compile ~name:"while_ir"
      ~code:
        {|
    type 'a ref = { mutable contents : 'a }
    external ref : 'a -> 'a ref = "%makemutable"
    external ( ! ) : 'a ref -> 'a = "%field0"
    external ( := ) : 'a ref -> 'a -> unit = "%setfield0"
    external ( < ) : 'a -> 'a -> bool = "%lessthan"
    external ( + ) : int -> int -> int = "%addint"

    let test () =
      let i = ref 0 in
      while !i < 3 do
        i := !i + 1
      done;
      !i
  |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc2 = loc("while_ir.ml":10:7)
    ocaml.module @While_ir {
      ocaml.module_block "camlWhile_ir"(1), "camlWhile_ir__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlWhile_ir__test_12_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlWhile_ir" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
      } loc(#loc)
      ocaml.function @test("camlWhile_ir__test_12") : (!ocaml.unit) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.unit loc("while_ir.ml":10:7)):
        %0 = ocaml.constant 0 : !ocaml.int loc(#loc3)
        %1 = ocaml.alloc_record(%0) : (!ocaml.int) -> !ocaml.record loc(#loc4)
        %2 = ocaml.while : !ocaml.unit cond {
          %4 = ocaml.record_get %1[0] : !ocaml.record -> !ocaml.int loc(#loc6)
          %5 = ocaml.constant 3 : !ocaml.int loc(#loc7)
          %6 = ocaml.cmp "lt" %4, %5 : !ocaml.int -> !ocaml.bool loc(#loc6)
          ocaml.yield %6 : !ocaml.bool loc(#loc5)
        } do {
          %4 = ocaml.record_get %1[0] : !ocaml.record -> !ocaml.int loc(#loc8)
          %5 = ocaml.constant 1 : !ocaml.int loc(#loc9)
          %6 = ocaml.binop "+" %4, %5 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc8)
          %7 = ocaml.record_set %1[0] = %6 : !ocaml.record, !ocaml.int -> !ocaml.unit loc(#loc10)
        } loc(#loc5)
        %3 = ocaml.record_get %1[0] : !ocaml.record -> !ocaml.int loc(#loc11)
        ocaml.return %3 : !ocaml.int loc(#loc2)
      } loc(#loc2)
      ocaml.static_closure "camlWhile_ir__test_12_closure" = "camlWhile_ir__test_12" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("while_ir.ml":9:5)
    #loc3 = loc("while_ir.ml":10:19)
    #loc4 = loc("while_ir.ml":10:15)
    #loc5 = loc("while_ir.ml":11:7)
    #loc6 = loc("while_ir.ml":11:13)
    #loc7 = loc("while_ir.ml":11:18)
    #loc8 = loc("while_ir.ml":12:14)
    #loc9 = loc("while_ir.ml":12:19)
    #loc10 = loc("while_ir.ml":12:9)
    #loc11 = loc("while_ir.ml":14:7)
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'while_ir.ml'
    source_filename = "while_ir.ml"

    @camlWhile_ir__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlWhile_ir__gc_roots = global [2 x ptr] [ptr @camlWhile_ir, ptr null]
    @camlWhile_ir__test_12_closure_block = global { i64, ptr, i64 } { i64 3063, ptr @camlWhile_ir__test_12_abi, i64 108086391056891909 }
    @camlWhile_ir__data_begin = global i64 0
    @camlWhile_ir__data_end = global i64 0
    @camlWhile_ir__code_begin = global i64 0
    @camlWhile_ir__code_end = global i64 0

    @camlWhile_ir = alias i64, getelementptr inbounds nuw (i8, ptr @camlWhile_ir__mlir_block, i64 8)
    @camlWhile_ir__test_12_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlWhile_ir__test_12_closure_block, i64 8)

    define i64 @camlWhile_ir__entry() {
      call void @caml_initialize(ptr @camlWhile_ir, i64 ptrtoint (ptr @camlWhile_ir__test_12_closure to i64))
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

    define i64 @camlWhile_ir__test_12(i64 %0) {
      %2 = call ptr @caml_alloc(i64 1, i32 0)
      %3 = getelementptr i64, ptr %2, i32 0
      store i64 1, ptr %3, align 4
      br label %4

    4:                                                ; preds = %10, %1
      %5 = getelementptr i64, ptr %2, i32 0
      %6 = load i64, ptr %5, align 4
      %7 = icmp slt i64 %6, 7
      %8 = select i1 %7, i64 3, i64 1
      %9 = icmp eq i64 %8, 3
      br i1 %9, label %10, label %16

    10:                                               ; preds = %4
      %11 = getelementptr i64, ptr %2, i32 0
      %12 = load i64, ptr %11, align 4
      %13 = add i64 %12, 3
      %14 = sub i64 %13, 1
      %15 = getelementptr i64, ptr %2, i32 0
      store i64 %14, ptr %15, align 4
      br label %4

    16:                                               ; preds = %4
      %17 = getelementptr i64, ptr %2, i32 0
      %18 = load i64, ptr %17, align 4
      ret i64 %18
    }

    declare ptr @caml_alloc(i64, i32)

    define ocamlcc { i64, i64, i64 } @camlWhile_ir__test_12_abi(i64 %0, i64 %1, i64 %2, i64 %3) {
      %5 = inttoptr i64 %0 to ptr
      %6 = getelementptr i8, ptr %5, i32 8
      store i64 %1, ptr %6, align 4
      %7 = call i64 @camlWhile_ir__test_12(i64 %2)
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

let%expect_test "while_execution" =
  let t =
    test_compile_and_run ~name:"while_exec"
      ~code:
        {|
    type 'a ref = { mutable contents : 'a }
    external ref : 'a -> 'a ref = "%makemutable"
    external ( ! ) : 'a ref -> 'a = "%field0"
    external ( := ) : 'a ref -> 'a -> unit = "%setfield0"
    external ( < ) : 'a -> 'a -> bool = "%lessthan"
    external ( + ) : int -> int -> int = "%addint"
    external print_int : int -> unit = "print_int"

    let () =
      let i = ref 0 in
      let sum = ref 0 in
      while !i < 5 do
        sum := !sum + !i;
        i := !i + 1
      done;
      print_int !sum;
      let skipped = ref 42 in
      while false do
        skipped := 0
      done;
      print_int !skipped
  |}
  in
  verify_stdout t;
  [%expect {|
    10
    42
    |}]
