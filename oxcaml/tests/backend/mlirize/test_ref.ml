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
    ; ModuleID = 'Ref_basic_ir'
    source_filename = "ref_basic_ir.ml"

    @camlRef_basic_ir__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlRef_basic_ir__gc_roots = global [2 x ptr] [ptr @camlRef_basic_ir, ptr null]
    @camlRef_basic_ir__test_10_closure_block = constant { i64, ptr, i64 } { i64 3063, ptr @camlRef_basic_ir__test_10, i64 108086391056891909 }
    @camlRef_basic_ir__data_begin = global i64 0
    @camlRef_basic_ir__data_end = global i64 0
    @camlRef_basic_ir__code_begin = global i64 0
    @camlRef_basic_ir__code_end = global i64 0

    @camlRef_basic_ir = alias i64, getelementptr inbounds nuw (i8, ptr @camlRef_basic_ir__mlir_block, i64 8)
    @camlRef_basic_ir__test_10_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlRef_basic_ir__test_10_closure_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlRef_basic_ir__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %6, i64 %5, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlRef_basic_ir to ptr addrspace(1)), ptr addrspace(1) addrspacecast (ptr @camlRef_basic_ir__test_10_closure to ptr addrspace(1)))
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
    define ocamlcc { i64, i64, i64 } @camlRef_basic_ir__test_10(i64 %0, i64 %1, i64 %2) #0 gc "statepoint-example" {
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
      store i64 21, ptr addrspace(1) %26, align 4
      %27 = getelementptr i64, ptr addrspace(1) %25, i32 0
      %28 = load i64, ptr addrspace(1) %27, align 4
      %29 = getelementptr i64, ptr addrspace(1) %25, i32 0
      store i64 %28, ptr addrspace(1) %29, align 4
      %30 = getelementptr i64, ptr addrspace(1) %25, i32 0
      %31 = load i64, ptr addrspace(1) %30, align 4
      %32 = load i64, ptr %4, align 4
      %33 = load i64, ptr %5, align 4
      %34 = insertvalue { i64, i64, i64 } undef, i64 %33, 0
      %35 = insertvalue { i64, i64, i64 } %34, i64 %32, 1
      %36 = insertvalue { i64, i64, i64 } %35, i64 %31, 2
      ret { i64, i64, i64 } %36
    }

    declare void @caml_alloc_small_dispatch()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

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

let%expect_test "ref_poly_modify_fast_path_ir" =
  let t =
    test_compile ~name:"ref_poly_modify_fast_path_ir"
      ~code:
        {|
    type 'a ref = { mutable contents : 'a }
    external ( := ) : 'a ref -> 'a -> unit = "%setfield0"

    let set r x = r := x
  |}
  in
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Ref_poly_modify_fast_path_ir'
    source_filename = "ref_poly_modify_fast_path_ir.ml"

    @camlRef_poly_modify_fast_path_ir__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlRef_poly_modify_fast_path_ir__gc_roots = global [2 x ptr] [ptr @camlRef_poly_modify_fast_path_ir, ptr null]
    @camlRef_poly_modify_fast_path_ir__set_8_closure_block = constant { i64, ptr, i64, ptr } { i64 4087, ptr @caml_curry2, i64 180143985094819847, ptr @camlRef_poly_modify_fast_path_ir__set_8 }
    @camlRef_poly_modify_fast_path_ir__data_begin = global i64 0
    @camlRef_poly_modify_fast_path_ir__data_end = global i64 0
    @camlRef_poly_modify_fast_path_ir__code_begin = global i64 0
    @camlRef_poly_modify_fast_path_ir__code_end = global i64 0

    @camlRef_poly_modify_fast_path_ir = alias i64, getelementptr inbounds nuw (i8, ptr @camlRef_poly_modify_fast_path_ir__mlir_block, i64 8)
    @camlRef_poly_modify_fast_path_ir__set_8_closure = alias i64, getelementptr inbounds nuw (i8, ptr @camlRef_poly_modify_fast_path_ir__set_8_closure_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlRef_poly_modify_fast_path_ir__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %6, i64 %5, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlRef_poly_modify_fast_path_ir to ptr addrspace(1)), ptr addrspace(1) addrspacecast (ptr @camlRef_poly_modify_fast_path_ir__set_8_closure to ptr addrspace(1)))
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
    define ocamlcc { i64, i64, i64 } @camlRef_poly_modify_fast_path_ir__set_8(i64 %0, i64 %1, ptr addrspace(1) %2, ptr addrspace(1) %3) #0 gc "statepoint-example" {
      %5 = alloca i64, i64 1, align 8
      %6 = alloca i64, i64 1, align 8
      store i64 %0, ptr %6, align 4
      store i64 %1, ptr %5, align 4
      %7 = getelementptr i64, ptr addrspace(1) %2, i32 0
      %8 = ptrtoint ptr addrspace(1) %3 to i64
      %9 = and i64 %8, 1
      %10 = icmp ne i64 %9, 0
      br i1 %10, label %11, label %12

    11:                                               ; preds = %4
      store ptr addrspace(1) %3, ptr addrspace(1) %7, align 8
      br label %19

    12:                                               ; preds = %4
      %13 = load i64, ptr %5, align 4
      %14 = load i64, ptr %6, align 4
      %15 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %14, i64 %13, ptr @caml_modify, i64 0, ptr addrspace(1) %7, ptr addrspace(1) %3)
      %16 = extractvalue { i64, i64, i64 } %15, 0
      store i64 %16, ptr %6, align 4
      %17 = extractvalue { i64, i64, i64 } %15, 1
      store i64 %17, ptr %5, align 4
      %18 = extractvalue { i64, i64, i64 } %15, 2
      br label %19

    19:                                               ; preds = %11, %12
      %20 = load i64, ptr %5, align 4
      %21 = load i64, ptr %6, align 4
      %22 = insertvalue { i64, i64, i64 } undef, i64 %21, 0
      %23 = insertvalue { i64, i64, i64 } %22, i64 %20, 1
      %24 = insertvalue { i64, i64, i64 } %23, i64 1, 2
      ret { i64, i64, i64 } %24
    }

    declare void @caml_modify()

    declare void @caml_curry2()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "ref_poly_execution" =
  let t =
    test_compile_and_run ~name:"ref_poly_execution"
      ~code:
        {|
    type 'a ref = { mutable contents : 'a }
    external ref : 'a -> 'a ref = "%makemutable"
    external ( ! ) : 'a ref -> 'a = "%field0"
    external ( := ) : 'a ref -> 'a -> unit = "%setfield0"
    external print_int : int -> unit = "print_int"

    let set r x = r := x

    let () =
      let ri = ref 1 in
      set ri 42;
      print_int !ri;
      let a = ref 10 in
      let b = ref 20 in
      let rr = ref a in
      set rr b;
      print_int !(!rr)
  |}
  in
  verify_stdout t;
  [%expect {|
    42
    20
    |}]
