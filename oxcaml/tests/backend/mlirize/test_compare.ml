open Helpers

let%expect_test "int comparison" =
  let t =
    test_compile ~name:"compare"
      ~code:
        {|
    external ( < ) : int -> int -> bool = "%lessthan"
    external ( > ) : int -> int -> bool = "%greaterthan"
    external ( <= ) : int -> int -> bool = "%lessequal"
    external ( >= ) : int -> int -> bool = "%greaterequal"
    external ( = ) : int -> int -> bool = "%equal"
    external ( <> ) : int -> int -> bool = "%notequal"
    let lt = 2 < 9
    let gt = 7 > 3
    let le = 2 <= 9
    let ge = 7 >= 3
    let eq = 4 = 4
    let ne = 4 <> 9
    |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Compare {
      ocaml.module_block "camlCompare"(6), "camlCompare__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 2 : !ocaml.int loc(#loc1)
        %1 = ocaml.constant 9 : !ocaml.int loc(#loc2)
        %2 = ocaml.cmp "lt" %0, %1 : !ocaml.int -> !ocaml.bool loc(#loc1)
        %3 = ocaml.global "camlCompare" : !ocaml.value loc(#loc3)
        %4 = ocaml.block_set %3[0] = %2 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc3)
        %5 = ocaml.constant 7 : !ocaml.int loc(#loc4)
        %6 = ocaml.constant 3 : !ocaml.int loc(#loc5)
        %7 = ocaml.cmp "gt" %5, %6 : !ocaml.int -> !ocaml.bool loc(#loc4)
        %8 = ocaml.global "camlCompare" : !ocaml.value loc(#loc6)
        %9 = ocaml.block_set %8[1] = %7 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc6)
        %10 = ocaml.constant 2 : !ocaml.int loc(#loc7)
        %11 = ocaml.constant 9 : !ocaml.int loc(#loc8)
        %12 = ocaml.cmp "le" %10, %11 : !ocaml.int -> !ocaml.bool loc(#loc7)
        %13 = ocaml.global "camlCompare" : !ocaml.value loc(#loc9)
        %14 = ocaml.block_set %13[2] = %12 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc9)
        %15 = ocaml.constant 7 : !ocaml.int loc(#loc10)
        %16 = ocaml.constant 3 : !ocaml.int loc(#loc11)
        %17 = ocaml.cmp "ge" %15, %16 : !ocaml.int -> !ocaml.bool loc(#loc10)
        %18 = ocaml.global "camlCompare" : !ocaml.value loc(#loc12)
        %19 = ocaml.block_set %18[3] = %17 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc12)
        %20 = ocaml.constant 4 : !ocaml.int loc(#loc13)
        %21 = ocaml.constant 4 : !ocaml.int loc(#loc14)
        %22 = ocaml.cmp "eq" %20, %21 : !ocaml.int -> !ocaml.bool loc(#loc13)
        %23 = ocaml.global "camlCompare" : !ocaml.value loc(#loc15)
        %24 = ocaml.block_set %23[4] = %22 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc15)
        %25 = ocaml.constant 4 : !ocaml.int loc(#loc16)
        %26 = ocaml.constant 9 : !ocaml.int loc(#loc17)
        %27 = ocaml.cmp "ne" %25, %26 : !ocaml.int -> !ocaml.bool loc(#loc16)
        %28 = ocaml.global "camlCompare" : !ocaml.value loc(#loc18)
        %29 = ocaml.block_set %28[5] = %27 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc18)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("compare.ml":8:14)
    #loc2 = loc("compare.ml":8:18)
    #loc3 = loc("compare.ml":8:5)
    #loc4 = loc("compare.ml":9:14)
    #loc5 = loc("compare.ml":9:18)
    #loc6 = loc("compare.ml":9:5)
    #loc7 = loc("compare.ml":10:14)
    #loc8 = loc("compare.ml":10:19)
    #loc9 = loc("compare.ml":10:5)
    #loc10 = loc("compare.ml":11:14)
    #loc11 = loc("compare.ml":11:19)
    #loc12 = loc("compare.ml":11:5)
    #loc13 = loc("compare.ml":12:14)
    #loc14 = loc("compare.ml":12:18)
    #loc15 = loc("compare.ml":12:5)
    #loc16 = loc("compare.ml":13:14)
    #loc17 = loc("compare.ml":13:19)
    #loc18 = loc("compare.ml":13:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlCompare__mlir_block(dense<[6912, 1, 1, 1, 1, 1, 1]> : tensor<7xi64>) {addr_space = 0 : i32} : !llvm.array<7 x i64>
      llvm.mlir.alias external @camlCompare : i64 {
        %0 = llvm.mlir.addressof @camlCompare__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlCompare__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func @camlCompare__entry() -> i64 {
        %0 = llvm.mlir.constant(5 : i64) : i64
        %1 = llvm.mlir.constant(19 : i64) : i64
        %2 = llvm.icmp "slt" %0, %1 : i64
        %3 = llvm.mlir.constant(3 : i64) : i64
        %4 = llvm.mlir.constant(1 : i64) : i64
        %5 = llvm.select %2, %3, %4 : i1, i64
        %6 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %7 = llvm.getelementptr %6[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %5, %7 : i64, !llvm.ptr
        %8 = llvm.mlir.constant(1 : i64) : i64
        %9 = llvm.mlir.constant(15 : i64) : i64
        %10 = llvm.mlir.constant(7 : i64) : i64
        %11 = llvm.icmp "sgt" %9, %10 : i64
        %12 = llvm.mlir.constant(3 : i64) : i64
        %13 = llvm.mlir.constant(1 : i64) : i64
        %14 = llvm.select %11, %12, %13 : i1, i64
        %15 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %16 = llvm.getelementptr %15[1] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %14, %16 : i64, !llvm.ptr
        %17 = llvm.mlir.constant(1 : i64) : i64
        %18 = llvm.mlir.constant(5 : i64) : i64
        %19 = llvm.mlir.constant(19 : i64) : i64
        %20 = llvm.icmp "sle" %18, %19 : i64
        %21 = llvm.mlir.constant(3 : i64) : i64
        %22 = llvm.mlir.constant(1 : i64) : i64
        %23 = llvm.select %20, %21, %22 : i1, i64
        %24 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %25 = llvm.getelementptr %24[2] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %23, %25 : i64, !llvm.ptr
        %26 = llvm.mlir.constant(1 : i64) : i64
        %27 = llvm.mlir.constant(15 : i64) : i64
        %28 = llvm.mlir.constant(7 : i64) : i64
        %29 = llvm.icmp "sge" %27, %28 : i64
        %30 = llvm.mlir.constant(3 : i64) : i64
        %31 = llvm.mlir.constant(1 : i64) : i64
        %32 = llvm.select %29, %30, %31 : i1, i64
        %33 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %34 = llvm.getelementptr %33[3] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %32, %34 : i64, !llvm.ptr
        %35 = llvm.mlir.constant(1 : i64) : i64
        %36 = llvm.mlir.constant(9 : i64) : i64
        %37 = llvm.mlir.constant(9 : i64) : i64
        %38 = llvm.icmp "eq" %36, %37 : i64
        %39 = llvm.mlir.constant(3 : i64) : i64
        %40 = llvm.mlir.constant(1 : i64) : i64
        %41 = llvm.select %38, %39, %40 : i1, i64
        %42 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %43 = llvm.getelementptr %42[4] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %41, %43 : i64, !llvm.ptr
        %44 = llvm.mlir.constant(1 : i64) : i64
        %45 = llvm.mlir.constant(9 : i64) : i64
        %46 = llvm.mlir.constant(19 : i64) : i64
        %47 = llvm.icmp "ne" %45, %46 : i64
        %48 = llvm.mlir.constant(3 : i64) : i64
        %49 = llvm.mlir.constant(1 : i64) : i64
        %50 = llvm.select %47, %48, %49 : i1, i64
        %51 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %52 = llvm.getelementptr %51[5] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %50, %52 : i64, !llvm.ptr
        %53 = llvm.mlir.constant(1 : i64) : i64
        %54 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %54 : i64
      }
      llvm.mlir.global external @camlCompare__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlCompare__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlCompare__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlCompare__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'compare.ml'
    source_filename = "compare.ml"

    @camlCompare__mlir_block = global [7 x i64] [i64 6912, i64 1, i64 1, i64 1, i64 1, i64 1, i64 1]
    @camlCompare__gc_roots = global [2 x ptr] [ptr @camlCompare, ptr null]
    @camlCompare__data_begin = global i64 0
    @camlCompare__data_end = global i64 0
    @camlCompare__code_begin = global i64 0
    @camlCompare__code_end = global i64 0

    @camlCompare = alias i64, getelementptr inbounds nuw (i8, ptr @camlCompare__mlir_block, i64 8)

    define i64 @camlCompare__entry() {
      store i64 3, ptr @camlCompare, align 4
      store i64 3, ptr getelementptr (i8, ptr @camlCompare, i64 8), align 4
      store i64 3, ptr getelementptr (i8, ptr @camlCompare, i64 16), align 4
      store i64 3, ptr getelementptr (i8, ptr @camlCompare, i64 24), align 4
      store i64 3, ptr getelementptr (i8, ptr @camlCompare, i64 32), align 4
      store i64 3, ptr getelementptr (i8, ptr @camlCompare, i64 40), align 4
      ret i64 1
    }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "if-then-else basic" =
  let t =
    test_compile ~name:"if_then_else_basic"
      ~code:
        "\n\
        \    external ( < ) : int -> int -> bool = \"%lessthan\"\n\
        \    let x = if 3 < 5 then 10 else 20\n\
        \  "
  in
  verify_build_stdout t;
  verify_mlir t;
  [%expect
    {|
    Compiling module If_then_else_basic to MLIR
    Generated object file: <path_to_object_file>
    ocaml.module @If_then_else_basic {
      ocaml.module_block "camlIf_then_else_basic"(1), "camlIf_then_else_basic__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 3 : !ocaml.int loc(#loc1)
        %1 = ocaml.constant 5 : !ocaml.int loc(#loc2)
        %2 = ocaml.cmp "lt" %0, %1 : !ocaml.int -> !ocaml.bool loc(#loc1)
        %3 = ocaml.if_then_else %2 : !ocaml.bool -> !ocaml.int then {
          %6 = ocaml.constant 10 : !ocaml.int loc(#loc4)
          ocaml.yield %6 : !ocaml.int loc(#loc3)
        } else {
          %6 = ocaml.constant 20 : !ocaml.int loc(#loc5)
          ocaml.yield %6 : !ocaml.int loc(#loc3)
        } loc(#loc3)
        %4 = ocaml.global "camlIf_then_else_basic" : !ocaml.value loc(#loc6)
        %5 = ocaml.block_set %4[0] = %3 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc6)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("if_then_else_basic.ml":3:16)
    #loc2 = loc("if_then_else_basic.ml":3:20)
    #loc3 = loc("if_then_else_basic.ml":3:13)
    #loc4 = loc("if_then_else_basic.ml":3:27)
    #loc5 = loc("if_then_else_basic.ml":3:35)
    #loc6 = loc("if_then_else_basic.ml":3:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlIf_then_else_basic__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlIf_then_else_basic : i64 {
        %0 = llvm.mlir.addressof @camlIf_then_else_basic__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlIf_then_else_basic__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlIf_then_else_basic : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func @camlIf_then_else_basic__entry() -> i64 {
        %0 = llvm.mlir.constant(7 : i64) : i64
        %1 = llvm.mlir.constant(11 : i64) : i64
        %2 = llvm.icmp "slt" %0, %1 : i64
        %3 = llvm.mlir.constant(3 : i64) : i64
        %4 = llvm.mlir.constant(1 : i64) : i64
        %5 = llvm.select %2, %3, %4 : i1, i64
        %6 = llvm.mlir.constant(3 : i64) : i64
        %7 = llvm.icmp "eq" %5, %6 : i64
        llvm.cond_br %7, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        %8 = llvm.mlir.constant(21 : i64) : i64
        llvm.br ^bb3(%8 : i64)
      ^bb2:  // pred: ^bb0
        %9 = llvm.mlir.constant(41 : i64) : i64
        llvm.br ^bb3(%9 : i64)
      ^bb3(%10: i64):  // 2 preds: ^bb1, ^bb2
        %11 = llvm.mlir.addressof @camlIf_then_else_basic : !llvm.ptr
        %12 = llvm.getelementptr %11[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %10, %12 : i64, !llvm.ptr
        %13 = llvm.mlir.constant(1 : i64) : i64
        %14 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %14 : i64
      }
      llvm.mlir.global external @camlIf_then_else_basic__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_basic__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_basic__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_basic__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'if_then_else_basic.ml'
    source_filename = "if_then_else_basic.ml"

    @camlIf_then_else_basic__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlIf_then_else_basic__gc_roots = global [2 x ptr] [ptr @camlIf_then_else_basic, ptr null]
    @camlIf_then_else_basic__data_begin = global i64 0
    @camlIf_then_else_basic__data_end = global i64 0
    @camlIf_then_else_basic__code_begin = global i64 0
    @camlIf_then_else_basic__code_end = global i64 0

    @camlIf_then_else_basic = alias i64, getelementptr inbounds nuw (i8, ptr @camlIf_then_else_basic__mlir_block, i64 8)

    define i64 @camlIf_then_else_basic__entry() {
      br i1 true, label %1, label %2

    1:                                                ; preds = %0
      br label %3

    2:                                                ; preds = %0
      br label %3

    3:                                                ; preds = %1, %2
      %4 = phi i64 [ 41, %2 ], [ 21, %1 ]
      store i64 %4, ptr @camlIf_then_else_basic, align 4
      ret i64 1
    }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "if-then-else nested complex" =
  let t =
    test_compile_and_run ~name:"if_then_else_complex"
      ~code:
        "\n\
        \    external ( < ) : int -> int -> bool = \"%lessthan\"\n\
        \    external print_int : int -> unit = \"print_int\"\n\
        \    let x = \n\
        \      if 1 < 2 then\n\
        \        if 3 < 4 then\n\
        \          if 5 < 6 then 10 else 20\n\
        \        else if 7 < 8 then\n\
        \          30\n\
        \        else\n\
        \          40\n\
        \      else\n\
        \        if 9 < 10 then 50 else 60\n\
        \    let () = print_int x\n\
        \  "
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @If_then_else_complex {
      ocaml.module_block "camlIf_then_else_complex"(1), "camlIf_then_else_complex__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 1 : !ocaml.int loc(#loc1)
        %1 = ocaml.constant 2 : !ocaml.int loc(#loc2)
        %2 = ocaml.cmp "lt" %0, %1 : !ocaml.int -> !ocaml.bool loc(#loc1)
        %3 = ocaml.if_then_else %2 : !ocaml.bool -> !ocaml.int then {
          %9 = ocaml.constant 3 : !ocaml.int loc(#loc4)
          %10 = ocaml.constant 4 : !ocaml.int loc(#loc5)
          %11 = ocaml.cmp "lt" %9, %10 : !ocaml.int -> !ocaml.bool loc(#loc4)
          %12 = ocaml.if_then_else %11 : !ocaml.bool -> !ocaml.int then {
            %13 = ocaml.constant 5 : !ocaml.int loc(#loc7)
            %14 = ocaml.constant 6 : !ocaml.int loc(#loc8)
            %15 = ocaml.cmp "lt" %13, %14 : !ocaml.int -> !ocaml.bool loc(#loc7)
            %16 = ocaml.if_then_else %15 : !ocaml.bool -> !ocaml.int then {
              %17 = ocaml.constant 10 : !ocaml.int loc(#loc10)
              ocaml.yield %17 : !ocaml.int loc(#loc9)
            } else {
              %17 = ocaml.constant 20 : !ocaml.int loc(#loc11)
              ocaml.yield %17 : !ocaml.int loc(#loc9)
            } loc(#loc9)
            ocaml.yield %16 : !ocaml.int loc(#loc6)
          } else {
            %13 = ocaml.constant 7 : !ocaml.int loc(#loc12)
            %14 = ocaml.constant 8 : !ocaml.int loc(#loc13)
            %15 = ocaml.cmp "lt" %13, %14 : !ocaml.int -> !ocaml.bool loc(#loc12)
            %16 = ocaml.if_then_else %15 : !ocaml.bool -> !ocaml.int then {
              %17 = ocaml.constant 30 : !ocaml.int loc(#loc15)
              ocaml.yield %17 : !ocaml.int loc(#loc14)
            } else {
              %17 = ocaml.constant 40 : !ocaml.int loc(#loc16)
              ocaml.yield %17 : !ocaml.int loc(#loc14)
            } loc(#loc14)
            ocaml.yield %16 : !ocaml.int loc(#loc6)
          } loc(#loc6)
          ocaml.yield %12 : !ocaml.int loc(#loc3)
        } else {
          %9 = ocaml.constant 9 : !ocaml.int loc(#loc17)
          %10 = ocaml.constant 10 : !ocaml.int loc(#loc18)
          %11 = ocaml.cmp "lt" %9, %10 : !ocaml.int -> !ocaml.bool loc(#loc17)
          %12 = ocaml.if_then_else %11 : !ocaml.bool -> !ocaml.int then {
            %13 = ocaml.constant 50 : !ocaml.int loc(#loc20)
            ocaml.yield %13 : !ocaml.int loc(#loc19)
          } else {
            %13 = ocaml.constant 60 : !ocaml.int loc(#loc21)
            ocaml.yield %13 : !ocaml.int loc(#loc19)
          } loc(#loc19)
          ocaml.yield %12 : !ocaml.int loc(#loc3)
        } loc(#loc3)
        %4 = ocaml.global "camlIf_then_else_complex" : !ocaml.value loc(#loc22)
        %5 = ocaml.block_set %4[0] = %3 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc22)
        %6 = ocaml.global "camlIf_then_else_complex" : !ocaml.value loc(#loc23)
        %7 = ocaml.block_get %6[0] : !ocaml.value -> !ocaml.int loc(#loc23)
        %8 = ocaml.extern_call @print_int(%7) : (!ocaml.int) -> !ocaml.unit loc(#loc24)
      } loc(#loc)
      ocaml.extern @print_int {target = "print_int"} : (!ocaml.int) -> !ocaml.unit loc(#loc24)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("if_then_else_complex.ml":5:10)
    #loc2 = loc("if_then_else_complex.ml":5:14)
    #loc3 = loc("if_then_else_complex.ml":5:7)
    #loc4 = loc("if_then_else_complex.ml":6:12)
    #loc5 = loc("if_then_else_complex.ml":6:16)
    #loc6 = loc("if_then_else_complex.ml":6:9)
    #loc7 = loc("if_then_else_complex.ml":7:14)
    #loc8 = loc("if_then_else_complex.ml":7:18)
    #loc9 = loc("if_then_else_complex.ml":7:11)
    #loc10 = loc("if_then_else_complex.ml":7:25)
    #loc11 = loc("if_then_else_complex.ml":7:33)
    #loc12 = loc("if_then_else_complex.ml":8:17)
    #loc13 = loc("if_then_else_complex.ml":8:21)
    #loc14 = loc("if_then_else_complex.ml":8:14)
    #loc15 = loc("if_then_else_complex.ml":9:11)
    #loc16 = loc("if_then_else_complex.ml":11:11)
    #loc17 = loc("if_then_else_complex.ml":13:12)
    #loc18 = loc("if_then_else_complex.ml":13:16)
    #loc19 = loc("if_then_else_complex.ml":13:9)
    #loc20 = loc("if_then_else_complex.ml":13:24)
    #loc21 = loc("if_then_else_complex.ml":13:32)
    #loc22 = loc("if_then_else_complex.ml":4:5)
    #loc23 = loc("if_then_else_complex.ml":14:24)
    #loc24 = loc("if_then_else_complex.ml":14:14)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlIf_then_else_complex__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlIf_then_else_complex : i64 {
        %0 = llvm.mlir.addressof @camlIf_then_else_complex__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlIf_then_else_complex__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlIf_then_else_complex : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func @camlIf_then_else_complex__entry() -> i64 {
        %0 = llvm.mlir.constant(3 : i64) : i64
        %1 = llvm.mlir.constant(5 : i64) : i64
        %2 = llvm.icmp "slt" %0, %1 : i64
        %3 = llvm.mlir.constant(3 : i64) : i64
        %4 = llvm.mlir.constant(1 : i64) : i64
        %5 = llvm.select %2, %3, %4 : i1, i64
        %6 = llvm.mlir.constant(3 : i64) : i64
        %7 = llvm.icmp "eq" %5, %6 : i64
        llvm.cond_br %7, ^bb1, ^bb11
      ^bb1:  // pred: ^bb0
        %8 = llvm.mlir.constant(7 : i64) : i64
        %9 = llvm.mlir.constant(9 : i64) : i64
        %10 = llvm.icmp "slt" %8, %9 : i64
        %11 = llvm.mlir.constant(3 : i64) : i64
        %12 = llvm.mlir.constant(1 : i64) : i64
        %13 = llvm.select %10, %11, %12 : i1, i64
        %14 = llvm.mlir.constant(3 : i64) : i64
        %15 = llvm.icmp "eq" %13, %14 : i64
        llvm.cond_br %15, ^bb2, ^bb6
      ^bb2:  // pred: ^bb1
        %16 = llvm.mlir.constant(11 : i64) : i64
        %17 = llvm.mlir.constant(13 : i64) : i64
        %18 = llvm.icmp "slt" %16, %17 : i64
        %19 = llvm.mlir.constant(3 : i64) : i64
        %20 = llvm.mlir.constant(1 : i64) : i64
        %21 = llvm.select %18, %19, %20 : i1, i64
        %22 = llvm.mlir.constant(3 : i64) : i64
        %23 = llvm.icmp "eq" %21, %22 : i64
        llvm.cond_br %23, ^bb3, ^bb4
      ^bb3:  // pred: ^bb2
        %24 = llvm.mlir.constant(21 : i64) : i64
        llvm.br ^bb5(%24 : i64)
      ^bb4:  // pred: ^bb2
        %25 = llvm.mlir.constant(41 : i64) : i64
        llvm.br ^bb5(%25 : i64)
      ^bb5(%26: i64):  // 2 preds: ^bb3, ^bb4
        llvm.br ^bb10(%26 : i64)
      ^bb6:  // pred: ^bb1
        %27 = llvm.mlir.constant(15 : i64) : i64
        %28 = llvm.mlir.constant(17 : i64) : i64
        %29 = llvm.icmp "slt" %27, %28 : i64
        %30 = llvm.mlir.constant(3 : i64) : i64
        %31 = llvm.mlir.constant(1 : i64) : i64
        %32 = llvm.select %29, %30, %31 : i1, i64
        %33 = llvm.mlir.constant(3 : i64) : i64
        %34 = llvm.icmp "eq" %32, %33 : i64
        llvm.cond_br %34, ^bb7, ^bb8
      ^bb7:  // pred: ^bb6
        %35 = llvm.mlir.constant(61 : i64) : i64
        llvm.br ^bb9(%35 : i64)
      ^bb8:  // pred: ^bb6
        %36 = llvm.mlir.constant(81 : i64) : i64
        llvm.br ^bb9(%36 : i64)
      ^bb9(%37: i64):  // 2 preds: ^bb7, ^bb8
        llvm.br ^bb10(%37 : i64)
      ^bb10(%38: i64):  // 2 preds: ^bb5, ^bb9
        llvm.br ^bb15(%38 : i64)
      ^bb11:  // pred: ^bb0
        %39 = llvm.mlir.constant(19 : i64) : i64
        %40 = llvm.mlir.constant(21 : i64) : i64
        %41 = llvm.icmp "slt" %39, %40 : i64
        %42 = llvm.mlir.constant(3 : i64) : i64
        %43 = llvm.mlir.constant(1 : i64) : i64
        %44 = llvm.select %41, %42, %43 : i1, i64
        %45 = llvm.mlir.constant(3 : i64) : i64
        %46 = llvm.icmp "eq" %44, %45 : i64
        llvm.cond_br %46, ^bb12, ^bb13
      ^bb12:  // pred: ^bb11
        %47 = llvm.mlir.constant(101 : i64) : i64
        llvm.br ^bb14(%47 : i64)
      ^bb13:  // pred: ^bb11
        %48 = llvm.mlir.constant(121 : i64) : i64
        llvm.br ^bb14(%48 : i64)
      ^bb14(%49: i64):  // 2 preds: ^bb12, ^bb13
        llvm.br ^bb15(%49 : i64)
      ^bb15(%50: i64):  // 2 preds: ^bb10, ^bb14
        %51 = llvm.mlir.addressof @camlIf_then_else_complex : !llvm.ptr
        %52 = llvm.getelementptr %51[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %50, %52 : i64, !llvm.ptr
        %53 = llvm.mlir.constant(1 : i64) : i64
        %54 = llvm.mlir.addressof @camlIf_then_else_complex : !llvm.ptr
        %55 = llvm.getelementptr %54[0] : (!llvm.ptr) -> !llvm.ptr, i64
        %56 = llvm.load %55 : !llvm.ptr -> i64
        %57 = llvm.mlir.addressof @caml_state : !llvm.ptr
        %58 = llvm.load %57 : !llvm.ptr -> !llvm.ptr
        %59 = llvm.ptrtoint %58 : !llvm.ptr to i64
        %60 = llvm.getelementptr %58[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %61 = llvm.load %60 : !llvm.ptr -> !llvm.ptr
        %62 = llvm.ptrtoint %61 : !llvm.ptr to i64
        %63 = llvm.mlir.addressof @print_int : !llvm.ptr
        %64 = llvm.mlir.constant(0 : i64) : i64
        %65 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %66 = llvm.call %65(%59, %62, %63, %64, %56) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64) -> i64
        %67 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %67 : i64
      }
      llvm.func @print_int(i64) -> i64
      llvm.mlir.global external thread_local @caml_state() {addr_space = 0 : i32} : !llvm.ptr
      llvm.func @caml_c_call(i64, i64, !llvm.ptr, i64) -> i64
      llvm.mlir.global external @camlIf_then_else_complex__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_complex__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_complex__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_complex__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'if_then_else_complex.ml'
    source_filename = "if_then_else_complex.ml"

    @camlIf_then_else_complex__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlIf_then_else_complex__gc_roots = global [2 x ptr] [ptr @camlIf_then_else_complex, ptr null]
    @caml_state = external thread_local global ptr
    @camlIf_then_else_complex__data_begin = global i64 0
    @camlIf_then_else_complex__data_end = global i64 0
    @camlIf_then_else_complex__code_begin = global i64 0
    @camlIf_then_else_complex__code_end = global i64 0

    @camlIf_then_else_complex = alias i64, getelementptr inbounds nuw (i8, ptr @camlIf_then_else_complex__mlir_block, i64 8)

    define i64 @camlIf_then_else_complex__entry() {
      br i1 true, label %1, label %14

    1:                                                ; preds = %0
      br i1 true, label %2, label %7

    2:                                                ; preds = %1
      br i1 true, label %3, label %4

    3:                                                ; preds = %2
      br label %5

    4:                                                ; preds = %2
      br label %5

    5:                                                ; preds = %3, %4
      %6 = phi i64 [ 41, %4 ], [ 21, %3 ]
      br label %12

    7:                                                ; preds = %1
      br i1 true, label %8, label %9

    8:                                                ; preds = %7
      br label %10

    9:                                                ; preds = %7
      br label %10

    10:                                               ; preds = %8, %9
      %11 = phi i64 [ 81, %9 ], [ 61, %8 ]
      br label %12

    12:                                               ; preds = %5, %10
      %13 = phi i64 [ %11, %10 ], [ %6, %5 ]
      br label %19

    14:                                               ; preds = %0
      br i1 true, label %15, label %16

    15:                                               ; preds = %14
      br label %17

    16:                                               ; preds = %14
      br label %17

    17:                                               ; preds = %15, %16
      %18 = phi i64 [ 121, %16 ], [ 101, %15 ]
      br label %19

    19:                                               ; preds = %12, %17
      %20 = phi i64 [ %18, %17 ], [ %13, %12 ]
      store i64 %20, ptr @camlIf_then_else_complex, align 4
      %21 = load i64, ptr @camlIf_then_else_complex, align 4
      %22 = load ptr, ptr @caml_state, align 8
      %23 = ptrtoint ptr %22 to i64
      %24 = getelementptr i8, ptr %22, i32 8
      %25 = load ptr, ptr %24, align 8
      %26 = ptrtoint ptr %25 to i64
      %27 = call cc129 i64 @caml_c_call(i64 %23, i64 %26, ptr @print_int, i64 0, i64 %21)
      ret i64 1
    }

    declare i64 @print_int(i64)

    declare cc129 i64 @caml_c_call(i64, i64, ptr, i64)

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}];
  verify_stdout t;
  [%expect {| 10 |}]

let%expect_test "if-then-else float" =
  let t =
    test_compile ~name:"if_then_else_float"
      ~code:
        "\n\
        \    external ( < ) : float -> float -> bool = \"%lessthan\"\n\
        \    let x = if 3.0 < 5.0 then 10.0 else 20.0\n\
        \  "
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @If_then_else_float {
      ocaml.module_block "camlIf_then_else_float"(1), "camlIf_then_else_float__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 3.000000e+00 : f64 : !ocaml.float loc(#loc1)
        %1 = ocaml.constant 5.000000e+00 : f64 : !ocaml.float loc(#loc2)
        %2 = ocaml.cmp "lt" %0, %1 : !ocaml.float -> !ocaml.bool loc(#loc1)
        %3 = ocaml.if_then_else %2 : !ocaml.bool -> !ocaml.float then {
          %6 = ocaml.constant 1.000000e+01 : f64 : !ocaml.float loc(#loc4)
          ocaml.yield %6 : !ocaml.float loc(#loc3)
        } else {
          %6 = ocaml.constant 2.000000e+01 : f64 : !ocaml.float loc(#loc5)
          ocaml.yield %6 : !ocaml.float loc(#loc3)
        } loc(#loc3)
        %4 = ocaml.global "camlIf_then_else_float" : !ocaml.value loc(#loc6)
        %5 = ocaml.block_set %4[0] = %3 {initialize} : !ocaml.value, !ocaml.float -> !ocaml.unit loc(#loc6)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("if_then_else_float.ml":3:16)
    #loc2 = loc("if_then_else_float.ml":3:22)
    #loc3 = loc("if_then_else_float.ml":3:13)
    #loc4 = loc("if_then_else_float.ml":3:31)
    #loc5 = loc("if_then_else_float.ml":3:41)
    #loc6 = loc("if_then_else_float.ml":3:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlIf_then_else_float__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlIf_then_else_float : i64 {
        %0 = llvm.mlir.addressof @camlIf_then_else_float__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlIf_then_else_float__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlIf_then_else_float : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func @camlIf_then_else_float__entry() -> i64 {
        %0 = llvm.mlir.addressof @camlIf_then_else_float.1 : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %2 = llvm.mlir.addressof @camlIf_then_else_float.2 : !llvm.ptr
        %3 = llvm.getelementptr %2[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %4 = llvm.load %1 : !llvm.ptr -> f64
        %5 = llvm.load %3 : !llvm.ptr -> f64
        %6 = llvm.fcmp "olt" %4, %5 : f64
        %7 = llvm.mlir.constant(3 : i64) : i64
        %8 = llvm.mlir.constant(1 : i64) : i64
        %9 = llvm.select %6, %7, %8 : i1, i64
        %10 = llvm.mlir.constant(3 : i64) : i64
        %11 = llvm.icmp "eq" %9, %10 : i64
        llvm.cond_br %11, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        %12 = llvm.mlir.addressof @camlIf_then_else_float.3 : !llvm.ptr
        %13 = llvm.getelementptr %12[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.br ^bb3(%13 : !llvm.ptr)
      ^bb2:  // pred: ^bb0
        %14 = llvm.mlir.addressof @camlIf_then_else_float.4 : !llvm.ptr
        %15 = llvm.getelementptr %14[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.br ^bb3(%15 : !llvm.ptr)
      ^bb3(%16: !llvm.ptr):  // 2 preds: ^bb1, ^bb2
        %17 = llvm.mlir.addressof @camlIf_then_else_float : !llvm.ptr
        %18 = llvm.getelementptr %17[0] : (!llvm.ptr) -> !llvm.ptr, i64
        %19 = llvm.ptrtoint %16 : !llvm.ptr to i64
        llvm.call @caml_initialize(%18, %19) : (!llvm.ptr, i64) -> ()
        %20 = llvm.mlir.constant(1 : i64) : i64
        %21 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %21 : i64
      }
      llvm.mlir.global external constant @camlIf_then_else_float.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\08@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlIf_then_else_float.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\14@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlIf_then_else_float.3("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00$@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlIf_then_else_float.4("\FD\07\00\00\00\00\00\00\00\00\00\00\00\004@") {addr_space = 0 : i32}
      llvm.func @caml_initialize(!llvm.ptr, i64)
      llvm.mlir.global external @camlIf_then_else_float__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_float__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_float__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_float__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'if_then_else_float.ml'
    source_filename = "if_then_else_float.ml"

    @camlIf_then_else_float__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlIf_then_else_float__gc_roots = global [2 x ptr] [ptr @camlIf_then_else_float, ptr null]
    @camlIf_then_else_float.1 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\08@"
    @camlIf_then_else_float.2 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\14@"
    @camlIf_then_else_float.3 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\00$@"
    @camlIf_then_else_float.4 = constant [16 x i8] c"\FD\07\00\00\00\00\00\00\00\00\00\00\00\004@"
    @camlIf_then_else_float__data_begin = global i64 0
    @camlIf_then_else_float__data_end = global i64 0
    @camlIf_then_else_float__code_begin = global i64 0
    @camlIf_then_else_float__code_end = global i64 0

    @camlIf_then_else_float = alias i64, getelementptr inbounds nuw (i8, ptr @camlIf_then_else_float__mlir_block, i64 8)

    define i64 @camlIf_then_else_float__entry() {
      %1 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlIf_then_else_float.1, i64 8), align 8
      %2 = load double, ptr getelementptr inbounds nuw (i8, ptr @camlIf_then_else_float.2, i64 8), align 8
      %3 = fcmp olt double %1, %2
      %4 = select i1 %3, i64 3, i64 1
      %5 = icmp eq i64 %4, 3
      br i1 %5, label %6, label %7

    6:                                                ; preds = %0
      br label %8

    7:                                                ; preds = %0
      br label %8

    8:                                                ; preds = %6, %7
      %9 = phi ptr [ getelementptr inbounds nuw (i8, ptr @camlIf_then_else_float.4, i64 8), %7 ], [ getelementptr inbounds nuw (i8, ptr @camlIf_then_else_float.3, i64 8), %6 ]
      %10 = ptrtoint ptr %9 to i64
      call void @caml_initialize(ptr @camlIf_then_else_float, i64 %10)
      ret i64 1
    }

    declare void @caml_initialize(ptr, i64)

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "if-then basic" =
  let t =
    test_compile ~name:"if_then_basic"
      ~code:
        "\n\
        \    external ( < ) : int -> int -> bool = \"%lessthan\"\n\
        \    let x = if 3 < 5 then ()\n\
        \  "
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @If_then_basic {
      ocaml.module_block "camlIf_then_basic"(1), "camlIf_then_basic__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 3 : !ocaml.int loc(#loc1)
        %1 = ocaml.constant 5 : !ocaml.int loc(#loc2)
        %2 = ocaml.cmp "lt" %0, %1 : !ocaml.int -> !ocaml.bool loc(#loc1)
        %3 = ocaml.if_then_else %2 : !ocaml.bool -> !ocaml.unit then {
          %6 = ocaml.constant unit : !ocaml.unit loc(#loc4)
          ocaml.yield %6 : !ocaml.unit loc(#loc3)
        } else {
          %6 = ocaml.constant unit : !ocaml.unit loc(#loc3)
          ocaml.yield %6 : !ocaml.unit loc(#loc3)
        } loc(#loc3)
        %4 = ocaml.global "camlIf_then_basic" : !ocaml.value loc(#loc5)
        %5 = ocaml.block_set %4[0] = %3 {initialize} : !ocaml.value, !ocaml.unit -> !ocaml.unit loc(#loc5)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("if_then_basic.ml":3:16)
    #loc2 = loc("if_then_basic.ml":3:20)
    #loc3 = loc("if_then_basic.ml":3:13)
    #loc4 = loc("if_then_basic.ml":3:27)
    #loc5 = loc("if_then_basic.ml":3:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlIf_then_basic__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlIf_then_basic : i64 {
        %0 = llvm.mlir.addressof @camlIf_then_basic__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlIf_then_basic__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlIf_then_basic : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func @camlIf_then_basic__entry() -> i64 {
        %0 = llvm.mlir.constant(7 : i64) : i64
        %1 = llvm.mlir.constant(11 : i64) : i64
        %2 = llvm.icmp "slt" %0, %1 : i64
        %3 = llvm.mlir.constant(3 : i64) : i64
        %4 = llvm.mlir.constant(1 : i64) : i64
        %5 = llvm.select %2, %3, %4 : i1, i64
        %6 = llvm.mlir.constant(3 : i64) : i64
        %7 = llvm.icmp "eq" %5, %6 : i64
        llvm.cond_br %7, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        %8 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb3(%8 : i64)
      ^bb2:  // pred: ^bb0
        %9 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb3(%9 : i64)
      ^bb3(%10: i64):  // 2 preds: ^bb1, ^bb2
        %11 = llvm.mlir.addressof @camlIf_then_basic : !llvm.ptr
        %12 = llvm.getelementptr %11[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %10, %12 : i64, !llvm.ptr
        %13 = llvm.mlir.constant(1 : i64) : i64
        %14 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %14 : i64
      }
      llvm.mlir.global external @camlIf_then_basic__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_basic__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_basic__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_basic__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'if_then_basic.ml'
    source_filename = "if_then_basic.ml"

    @camlIf_then_basic__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlIf_then_basic__gc_roots = global [2 x ptr] [ptr @camlIf_then_basic, ptr null]
    @camlIf_then_basic__data_begin = global i64 0
    @camlIf_then_basic__data_end = global i64 0
    @camlIf_then_basic__code_begin = global i64 0
    @camlIf_then_basic__code_end = global i64 0

    @camlIf_then_basic = alias i64, getelementptr inbounds nuw (i8, ptr @camlIf_then_basic__mlir_block, i64 8)

    define i64 @camlIf_then_basic__entry() {
      br i1 true, label %1, label %2

    1:                                                ; preds = %0
      br label %3

    2:                                                ; preds = %0
      br label %3

    3:                                                ; preds = %1, %2
      %4 = phi i64 [ 1, %2 ], [ 1, %1 ]
      store i64 %4, ptr @camlIf_then_basic, align 4
      ret i64 1
    }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "if-then-else execution" =
  let t =
    test_compile_and_run ~name:"if_then_else_exec"
      ~code:
        "\n\
        \    external ( < ) : int -> int -> bool = \"%lessthan\"\n\
        \    external print_int : int -> unit = \"print_int\"\n\
        \    let () = \n\
        \      if 3 < 5 then \n\
        \        print_int 10\n\
        \      else \n\
        \        print_int 20\n\
        \    let () = \n\
        \      if 5 < 3 then \n\
        \        print_int 30\n\
        \      else \n\
        \        print_int 40\n\
        \    let () = \n\
        \      if 3 < 5 then \n\
        \        print_int 50\n\
        \  "
  in
  verify_stdout t;
  [%expect {|
    10
    40
    50
    |}]

let%expect_test "if-then-else float execution" =
  let t =
    test_compile_and_run ~name:"if_then_else_float_exec"
      ~code:
        "\n\
        \    external ( < ) : float -> float -> bool = \"%lessthan\"\n\
        \    external print_float : float -> unit = \"print_float\"\n\
        \    let () = \n\
        \      if 3.0 < 5.0 then \n\
        \        print_float 10.5\n\
        \      else \n\
        \        print_float 20.5\n\
        \    let () = \n\
        \      if 5.0 < 3.0 then \n\
        \        print_float 30.5\n\
        \      else \n\
        \        print_float 40.5\n\
        \  "
  in
  verify_stdout t;
  [%expect {|
    10.5
    40.5
    |}]
