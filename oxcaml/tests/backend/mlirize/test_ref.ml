open Helpers

let%expect_test "ref_basic_ir" =
  let t =
    test_compile ~name:"ref_basic_ir"
      ~code:
        {|
    type 'a ref = { mutable contents : 'a }
    external ref : 'a -> 'a ref = "%makemutable"
    external ( ! ) : 'a ref -> 'a = "%field0"
    external ( := ) : 'a ref -> 'a -> unit = "%setfield0"

    let test () =
      let r = ref 10 in
      let v = !r in
      r := v;
      !r
  |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc2 = loc("ref_basic_ir.ml":8:7)
    ocaml.module @Ref_basic_ir {
      ocaml.module_block "camlRef_basic_ir"(1), "camlRef_basic_ir__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlRef_basic_ir__test_10_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlRef_basic_ir" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
      } loc(#loc)
      ocaml.function @test("camlRef_basic_ir__test_10") : (!ocaml.unit) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.unit loc("ref_basic_ir.ml":8:7)):
        %0 = ocaml.constant 10 : !ocaml.int loc(#loc3)
        %1 = ocaml.alloc_record(%0) : (!ocaml.int) -> !ocaml.record loc(#loc4)
        %2 = ocaml.record_get %1[0] : !ocaml.record -> !ocaml.int loc(#loc5)
        %3 = ocaml.record_set %1[0] = %2 : !ocaml.record, !ocaml.int -> !ocaml.unit loc(#loc6)
        %4 = ocaml.record_get %1[0] : !ocaml.record -> !ocaml.int loc(#loc7)
        ocaml.return %4 : !ocaml.int loc(#loc2)
      } loc(#loc2)
      ocaml.static_closure "camlRef_basic_ir__test_10_closure" = "camlRef_basic_ir__test_10" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("ref_basic_ir.ml":7:5)
    #loc3 = loc("ref_basic_ir.ml":8:19)
    #loc4 = loc("ref_basic_ir.ml":8:15)
    #loc5 = loc("ref_basic_ir.ml":9:15)
    #loc6 = loc("ref_basic_ir.ml":10:7)
    #loc7 = loc("ref_basic_ir.ml":11:7)
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'ref_basic_ir.ml'
    source_filename = "ref_basic_ir.ml"

    @camlRef_basic_ir__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlRef_basic_ir__gc_roots = global [2 x ptr] [ptr @camlRef_basic_ir, ptr null]
    @camlRef_basic_ir__test_10_closure_block = global { i64, ptr, i64 } { i64 3063, ptr @camlRef_basic_ir__test_10_abi, i64 108086391056891909 }
    @camlRef_basic_ir__data_begin = global i64 0
    @camlRef_basic_ir__data_end = global i64 0
    @camlRef_basic_ir__code_begin = global i64 0
    @camlRef_basic_ir__code_end = global i64 0

    @camlRef_basic_ir = alias i64, getelementptr inbounds nuw (i8, ptr @camlRef_basic_ir__mlir_block, i64 8)
    @camlRef_basic_ir__test_10_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlRef_basic_ir__test_10_closure_block, i64 8)

    define i64 @camlRef_basic_ir__entry() {
      call void @caml_initialize(ptr @camlRef_basic_ir, i64 ptrtoint (ptr @camlRef_basic_ir__test_10_closure to i64))
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

    define i64 @camlRef_basic_ir__test_10(i64 %0) {
      %2 = call ptr @caml_alloc(i64 1, i32 0)
      %3 = getelementptr i64, ptr %2, i32 0
      store i64 21, ptr %3, align 4
      %4 = getelementptr i64, ptr %2, i32 0
      %5 = load i64, ptr %4, align 4
      %6 = getelementptr i64, ptr %2, i32 0
      store i64 %5, ptr %6, align 4
      %7 = getelementptr i64, ptr %2, i32 0
      %8 = load i64, ptr %7, align 4
      ret i64 %8
    }

    declare ptr @caml_alloc(i64, i32)

    define ocamlcc { i64, i64, i64 } @camlRef_basic_ir__test_10_abi(i64 %0, i64 %1, i64 %2, i64 %3) {
      %5 = inttoptr i64 %0 to ptr
      %6 = getelementptr i8, ptr %5, i32 8
      store i64 %1, ptr %6, align 4
      %7 = call i64 @camlRef_basic_ir__test_10(i64 %2)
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

let%expect_test "ref_execution" =
  let t =
    test_compile_and_run ~name:"ref_execution"
      ~code:
        {|
    type 'a ref = { mutable contents : 'a }
    external ( + ) : int -> int -> int = "%addint"
    external ( +. ) : float -> float -> float = "%addfloat"
    external ref : 'a -> 'a ref = "%makemutable"
    external ( ! ) : 'a ref -> 'a = "%field0"
    external ( := ) : 'a ref -> 'a -> unit = "%setfield0"
    external incr : int ref -> unit = "%incr"
    external decr : int ref -> unit = "%decr"
    external print_int : int -> unit = "print_int"
    external print_float : float -> unit = "print_float"

    let () =
      let r = ref 10 in
      print_int !r;
      incr r;
      print_int !r;
      decr r;
      decr r;
      print_int !r;
      r := !r + 5;
      print_int !r;
      let rf = ref 1.5 in
      rf := !rf +. 2.0;
      print_float !rf
  |}
  in
  verify_stdout t;
  [%expect {|
    10
    11
    9
    14
    3.5
    |}]
