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
    ; ModuleID = 'While_ir'
    source_filename = "while_ir.ml"

    @camlWhile_ir__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlWhile_ir__gc_roots = global [2 x ptr] [ptr @camlWhile_ir, ptr null]
    @camlWhile_ir__test_12_closure_block = constant { i64, ptr, i64 } { i64 3063, ptr @camlWhile_ir__test_12, i64 108086391056891909 }
    @camlWhile_ir__data_begin = global i64 0
    @camlWhile_ir__data_end = global i64 0
    @camlWhile_ir__code_begin = global i64 0
    @camlWhile_ir__code_end = global i64 0

    @camlWhile_ir = alias i64, getelementptr inbounds nuw (i8, ptr @camlWhile_ir__mlir_block, i64 8)
    @camlWhile_ir__test_12_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlWhile_ir__test_12_closure_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlWhile_ir__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %6, i64 %5, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlWhile_ir to ptr addrspace(1)), ptr addrspace(1) addrspacecast (ptr @camlWhile_ir__test_12_closure to ptr addrspace(1)))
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
    define ocamlcc { i64, i64, i64 } @camlWhile_ir__test_12(i64 %0, i64 %1, i64 %2) #0 gc "statepoint-example" {
      %4 = alloca i64, i64 1, align 8
      %5 = alloca i64, i64 1, align 8
      store i64 %0, ptr %5, align 4
      store i64 %1, ptr %4, align 4
      %6 = load i64, ptr %4, align 4
      %7 = sub i64 %6, 16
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
      %17 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %16, i64 %15, ptr @caml_alloc_small_dispatch, i64 0, i64 %14, i64 1, i32 3, i32 1, i64 0)
      %18 = extractvalue { i64, i64, i64 } %17, 0
      store i64 %18, ptr %5, align 4
      %19 = extractvalue { i64, i64, i64 } %17, 1
      store i64 %19, ptr %4, align 4
      %20 = extractvalue { i64, i64, i64 } %17, 2
      br label %21

    21:                                               ; preds = %13, %3
      %22 = load i64, ptr %4, align 4
      %23 = inttoptr i64 %22 to ptr
      store i64 1024, ptr %23, align 4
      %24 = add i64 %22, 8
      %25 = call ptr addrspace(1) asm "", "=r,0"(i64 %24)
      %26 = getelementptr i64, ptr addrspace(1) %25, i32 0
      store i64 1, ptr addrspace(1) %26, align 4
      br label %27

    27:                                               ; preds = %33, %21
      %28 = getelementptr i64, ptr addrspace(1) %25, i32 0
      %29 = load i64, ptr addrspace(1) %28, align 4
      %30 = icmp slt i64 %29, 7
      %31 = select i1 %30, i64 3, i64 1
      %32 = icmp eq i64 %31, 3
      br i1 %32, label %33, label %39

    33:                                               ; preds = %27
      %34 = getelementptr i64, ptr addrspace(1) %25, i32 0
      %35 = load i64, ptr addrspace(1) %34, align 4
      %36 = add i64 %35, 3
      %37 = sub i64 %36, 1
      %38 = getelementptr i64, ptr addrspace(1) %25, i32 0
      store i64 %37, ptr addrspace(1) %38, align 4
      br label %27

    39:                                               ; preds = %27
      %40 = getelementptr i64, ptr addrspace(1) %25, i32 0
      %41 = load i64, ptr addrspace(1) %40, align 4
      %42 = load i64, ptr %4, align 4
      %43 = load i64, ptr %5, align 4
      %44 = insertvalue { i64, i64, i64 } undef, i64 %43, 0
      %45 = insertvalue { i64, i64, i64 } %44, i64 %42, 1
      %46 = insertvalue { i64, i64, i64 } %45, i64 %41, 2
      ret { i64, i64, i64 } %46
    }

    declare void @caml_alloc_small_dispatch()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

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
