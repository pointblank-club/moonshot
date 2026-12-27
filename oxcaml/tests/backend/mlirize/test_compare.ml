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
      llvm.func cc_10 @camlCompare__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.constant(5 : i64) : i64
        %5 = llvm.mlir.constant(19 : i64) : i64
        %6 = llvm.icmp "slt" %4, %5 : i64
        %7 = llvm.mlir.constant(3 : i64) : i64
        %8 = llvm.mlir.constant(1 : i64) : i64
        %9 = llvm.select %6, %7, %8 : i1, i64
        %10 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %11 = llvm.addrspacecast %10 : !llvm.ptr to !llvm.ptr<1>
        %12 = llvm.getelementptr %11[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %9, %12 : i64, !llvm.ptr<1>
        %13 = llvm.mlir.constant(1 : i64) : i64
        %14 = llvm.mlir.constant(15 : i64) : i64
        %15 = llvm.mlir.constant(7 : i64) : i64
        %16 = llvm.icmp "sgt" %14, %15 : i64
        %17 = llvm.mlir.constant(3 : i64) : i64
        %18 = llvm.mlir.constant(1 : i64) : i64
        %19 = llvm.select %16, %17, %18 : i1, i64
        %20 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %21 = llvm.addrspacecast %20 : !llvm.ptr to !llvm.ptr<1>
        %22 = llvm.getelementptr %21[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %19, %22 : i64, !llvm.ptr<1>
        %23 = llvm.mlir.constant(1 : i64) : i64
        %24 = llvm.mlir.constant(5 : i64) : i64
        %25 = llvm.mlir.constant(19 : i64) : i64
        %26 = llvm.icmp "sle" %24, %25 : i64
        %27 = llvm.mlir.constant(3 : i64) : i64
        %28 = llvm.mlir.constant(1 : i64) : i64
        %29 = llvm.select %26, %27, %28 : i1, i64
        %30 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %31 = llvm.addrspacecast %30 : !llvm.ptr to !llvm.ptr<1>
        %32 = llvm.getelementptr %31[2] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %29, %32 : i64, !llvm.ptr<1>
        %33 = llvm.mlir.constant(1 : i64) : i64
        %34 = llvm.mlir.constant(15 : i64) : i64
        %35 = llvm.mlir.constant(7 : i64) : i64
        %36 = llvm.icmp "sge" %34, %35 : i64
        %37 = llvm.mlir.constant(3 : i64) : i64
        %38 = llvm.mlir.constant(1 : i64) : i64
        %39 = llvm.select %36, %37, %38 : i1, i64
        %40 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %41 = llvm.addrspacecast %40 : !llvm.ptr to !llvm.ptr<1>
        %42 = llvm.getelementptr %41[3] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %39, %42 : i64, !llvm.ptr<1>
        %43 = llvm.mlir.constant(1 : i64) : i64
        %44 = llvm.mlir.constant(9 : i64) : i64
        %45 = llvm.mlir.constant(9 : i64) : i64
        %46 = llvm.icmp "eq" %44, %45 : i64
        %47 = llvm.mlir.constant(3 : i64) : i64
        %48 = llvm.mlir.constant(1 : i64) : i64
        %49 = llvm.select %46, %47, %48 : i1, i64
        %50 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %51 = llvm.addrspacecast %50 : !llvm.ptr to !llvm.ptr<1>
        %52 = llvm.getelementptr %51[4] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %49, %52 : i64, !llvm.ptr<1>
        %53 = llvm.mlir.constant(1 : i64) : i64
        %54 = llvm.mlir.constant(9 : i64) : i64
        %55 = llvm.mlir.constant(19 : i64) : i64
        %56 = llvm.icmp "ne" %54, %55 : i64
        %57 = llvm.mlir.constant(3 : i64) : i64
        %58 = llvm.mlir.constant(1 : i64) : i64
        %59 = llvm.select %56, %57, %58 : i1, i64
        %60 = llvm.mlir.addressof @camlCompare : !llvm.ptr
        %61 = llvm.addrspacecast %60 : !llvm.ptr to !llvm.ptr<1>
        %62 = llvm.getelementptr %61[5] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %59, %62 : i64, !llvm.ptr<1>
        %63 = llvm.mlir.constant(1 : i64) : i64
        %64 = llvm.mlir.constant(1 : i64) : i64
        %65 = llvm.load %1 : !llvm.ptr -> i64
        %66 = llvm.load %3 : !llvm.ptr -> i64
        %67 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %68 = llvm.insertvalue %66, %67[0] : !llvm.struct<(i64, i64, i64)>
        %69 = llvm.insertvalue %65, %68[1] : !llvm.struct<(i64, i64, i64)>
        %70 = llvm.insertvalue %64, %69[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %70 : !llvm.struct<(i64, i64, i64)>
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
    ; ModuleID = 'Compare'
    source_filename = "compare.ml"

    @camlCompare__mlir_block = global [7 x i64] [i64 6912, i64 1, i64 1, i64 1, i64 1, i64 1, i64 1]
    @camlCompare__gc_roots = global [2 x ptr] [ptr @camlCompare, ptr null]
    @camlCompare__data_begin = global i64 0
    @camlCompare__data_end = global i64 0
    @camlCompare__code_begin = global i64 0
    @camlCompare__code_end = global i64 0

    @camlCompare = alias i64, getelementptr inbounds nuw (i8, ptr @camlCompare__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlCompare__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      store i64 3, ptr addrspace(1) addrspacecast (ptr @camlCompare to ptr addrspace(1)), align 4
      store i64 3, ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlCompare to ptr addrspace(1)), i64 8), align 4
      store i64 3, ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlCompare to ptr addrspace(1)), i64 16), align 4
      store i64 3, ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlCompare to ptr addrspace(1)), i64 24), align 4
      store i64 3, ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlCompare to ptr addrspace(1)), i64 32), align 4
      store i64 3, ptr addrspace(1) getelementptr (i8, ptr addrspace(1) addrspacecast (ptr @camlCompare to ptr addrspace(1)), i64 40), align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = insertvalue { i64, i64, i64 } undef, i64 %6, 0
      %8 = insertvalue { i64, i64, i64 } %7, i64 %5, 1
      %9 = insertvalue { i64, i64, i64 } %8, i64 1, 2
      ret { i64, i64, i64 } %9
    }

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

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
      llvm.func cc_10 @camlIf_then_else_basic__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.constant(7 : i64) : i64
        %5 = llvm.mlir.constant(11 : i64) : i64
        %6 = llvm.icmp "slt" %4, %5 : i64
        %7 = llvm.mlir.constant(3 : i64) : i64
        %8 = llvm.mlir.constant(1 : i64) : i64
        %9 = llvm.select %6, %7, %8 : i1, i64
        %10 = llvm.mlir.constant(3 : i64) : i64
        %11 = llvm.icmp "eq" %9, %10 : i64
        llvm.cond_br %11, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        %12 = llvm.mlir.constant(21 : i64) : i64
        llvm.br ^bb3(%12 : i64)
      ^bb2:  // pred: ^bb0
        %13 = llvm.mlir.constant(41 : i64) : i64
        llvm.br ^bb3(%13 : i64)
      ^bb3(%14: i64):  // 2 preds: ^bb1, ^bb2
        %15 = llvm.mlir.addressof @camlIf_then_else_basic : !llvm.ptr
        %16 = llvm.addrspacecast %15 : !llvm.ptr to !llvm.ptr<1>
        %17 = llvm.getelementptr %16[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %14, %17 : i64, !llvm.ptr<1>
        %18 = llvm.mlir.constant(1 : i64) : i64
        %19 = llvm.mlir.constant(1 : i64) : i64
        %20 = llvm.load %1 : !llvm.ptr -> i64
        %21 = llvm.load %3 : !llvm.ptr -> i64
        %22 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %23 = llvm.insertvalue %21, %22[0] : !llvm.struct<(i64, i64, i64)>
        %24 = llvm.insertvalue %20, %23[1] : !llvm.struct<(i64, i64, i64)>
        %25 = llvm.insertvalue %19, %24[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %25 : !llvm.struct<(i64, i64, i64)>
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
    ; ModuleID = 'If_then_else_basic'
    source_filename = "if_then_else_basic.ml"

    @camlIf_then_else_basic__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlIf_then_else_basic__gc_roots = global [2 x ptr] [ptr @camlIf_then_else_basic, ptr null]
    @camlIf_then_else_basic__data_begin = global i64 0
    @camlIf_then_else_basic__data_end = global i64 0
    @camlIf_then_else_basic__code_begin = global i64 0
    @camlIf_then_else_basic__code_end = global i64 0

    @camlIf_then_else_basic = alias i64, getelementptr inbounds nuw (i8, ptr @camlIf_then_else_basic__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlIf_then_else_basic__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      br i1 true, label %5, label %6

    5:                                                ; preds = %2
      br label %7

    6:                                                ; preds = %2
      br label %7

    7:                                                ; preds = %5, %6
      %8 = phi i64 [ 41, %6 ], [ 21, %5 ]
      store i64 %8, ptr addrspace(1) addrspacecast (ptr @camlIf_then_else_basic to ptr addrspace(1)), align 4
      %9 = load i64, ptr %3, align 4
      %10 = load i64, ptr %4, align 4
      %11 = insertvalue { i64, i64, i64 } undef, i64 %10, 0
      %12 = insertvalue { i64, i64, i64 } %11, i64 %9, 1
      %13 = insertvalue { i64, i64, i64 } %12, i64 1, 2
      ret { i64, i64, i64 } %13
    }

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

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
      llvm.func cc_10 @camlIf_then_else_complex__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.constant(3 : i64) : i64
        %5 = llvm.mlir.constant(5 : i64) : i64
        %6 = llvm.icmp "slt" %4, %5 : i64
        %7 = llvm.mlir.constant(3 : i64) : i64
        %8 = llvm.mlir.constant(1 : i64) : i64
        %9 = llvm.select %6, %7, %8 : i1, i64
        %10 = llvm.mlir.constant(3 : i64) : i64
        %11 = llvm.icmp "eq" %9, %10 : i64
        llvm.cond_br %11, ^bb1, ^bb11
      ^bb1:  // pred: ^bb0
        %12 = llvm.mlir.constant(7 : i64) : i64
        %13 = llvm.mlir.constant(9 : i64) : i64
        %14 = llvm.icmp "slt" %12, %13 : i64
        %15 = llvm.mlir.constant(3 : i64) : i64
        %16 = llvm.mlir.constant(1 : i64) : i64
        %17 = llvm.select %14, %15, %16 : i1, i64
        %18 = llvm.mlir.constant(3 : i64) : i64
        %19 = llvm.icmp "eq" %17, %18 : i64
        llvm.cond_br %19, ^bb2, ^bb6
      ^bb2:  // pred: ^bb1
        %20 = llvm.mlir.constant(11 : i64) : i64
        %21 = llvm.mlir.constant(13 : i64) : i64
        %22 = llvm.icmp "slt" %20, %21 : i64
        %23 = llvm.mlir.constant(3 : i64) : i64
        %24 = llvm.mlir.constant(1 : i64) : i64
        %25 = llvm.select %22, %23, %24 : i1, i64
        %26 = llvm.mlir.constant(3 : i64) : i64
        %27 = llvm.icmp "eq" %25, %26 : i64
        llvm.cond_br %27, ^bb3, ^bb4
      ^bb3:  // pred: ^bb2
        %28 = llvm.mlir.constant(21 : i64) : i64
        llvm.br ^bb5(%28 : i64)
      ^bb4:  // pred: ^bb2
        %29 = llvm.mlir.constant(41 : i64) : i64
        llvm.br ^bb5(%29 : i64)
      ^bb5(%30: i64):  // 2 preds: ^bb3, ^bb4
        llvm.br ^bb10(%30 : i64)
      ^bb6:  // pred: ^bb1
        %31 = llvm.mlir.constant(15 : i64) : i64
        %32 = llvm.mlir.constant(17 : i64) : i64
        %33 = llvm.icmp "slt" %31, %32 : i64
        %34 = llvm.mlir.constant(3 : i64) : i64
        %35 = llvm.mlir.constant(1 : i64) : i64
        %36 = llvm.select %33, %34, %35 : i1, i64
        %37 = llvm.mlir.constant(3 : i64) : i64
        %38 = llvm.icmp "eq" %36, %37 : i64
        llvm.cond_br %38, ^bb7, ^bb8
      ^bb7:  // pred: ^bb6
        %39 = llvm.mlir.constant(61 : i64) : i64
        llvm.br ^bb9(%39 : i64)
      ^bb8:  // pred: ^bb6
        %40 = llvm.mlir.constant(81 : i64) : i64
        llvm.br ^bb9(%40 : i64)
      ^bb9(%41: i64):  // 2 preds: ^bb7, ^bb8
        llvm.br ^bb10(%41 : i64)
      ^bb10(%42: i64):  // 2 preds: ^bb5, ^bb9
        llvm.br ^bb15(%42 : i64)
      ^bb11:  // pred: ^bb0
        %43 = llvm.mlir.constant(19 : i64) : i64
        %44 = llvm.mlir.constant(21 : i64) : i64
        %45 = llvm.icmp "slt" %43, %44 : i64
        %46 = llvm.mlir.constant(3 : i64) : i64
        %47 = llvm.mlir.constant(1 : i64) : i64
        %48 = llvm.select %45, %46, %47 : i1, i64
        %49 = llvm.mlir.constant(3 : i64) : i64
        %50 = llvm.icmp "eq" %48, %49 : i64
        llvm.cond_br %50, ^bb12, ^bb13
      ^bb12:  // pred: ^bb11
        %51 = llvm.mlir.constant(101 : i64) : i64
        llvm.br ^bb14(%51 : i64)
      ^bb13:  // pred: ^bb11
        %52 = llvm.mlir.constant(121 : i64) : i64
        llvm.br ^bb14(%52 : i64)
      ^bb14(%53: i64):  // 2 preds: ^bb12, ^bb13
        llvm.br ^bb15(%53 : i64)
      ^bb15(%54: i64):  // 2 preds: ^bb10, ^bb14
        %55 = llvm.mlir.addressof @camlIf_then_else_complex : !llvm.ptr
        %56 = llvm.addrspacecast %55 : !llvm.ptr to !llvm.ptr<1>
        %57 = llvm.getelementptr %56[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %54, %57 : i64, !llvm.ptr<1>
        %58 = llvm.mlir.constant(1 : i64) : i64
        %59 = llvm.mlir.addressof @camlIf_then_else_complex : !llvm.ptr
        %60 = llvm.addrspacecast %59 : !llvm.ptr to !llvm.ptr<1>
        %61 = llvm.getelementptr %60[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %62 = llvm.load %61 : !llvm.ptr<1> -> i64
        %63 = llvm.mlir.addressof @print_int : !llvm.ptr
        %64 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %65 = llvm.load %1 : !llvm.ptr -> i64
        %66 = llvm.load %3 : !llvm.ptr -> i64
        %67 = llvm.mlir.constant(0 : i64) : i64
        %68 = llvm.call cc_11 %64(%66, %65, %63, %67, %62) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64) -> !llvm.struct<(i64, i64, i64)>
        %69 = llvm.extractvalue %68[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %69, %3 : i64, !llvm.ptr
        %70 = llvm.extractvalue %68[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %70, %1 : i64, !llvm.ptr
        %71 = llvm.extractvalue %68[2] : !llvm.struct<(i64, i64, i64)>
        %72 = llvm.mlir.constant(1 : i64) : i64
        %73 = llvm.load %1 : !llvm.ptr -> i64
        %74 = llvm.load %3 : !llvm.ptr -> i64
        %75 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %76 = llvm.insertvalue %74, %75[0] : !llvm.struct<(i64, i64, i64)>
        %77 = llvm.insertvalue %73, %76[1] : !llvm.struct<(i64, i64, i64)>
        %78 = llvm.insertvalue %72, %77[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %78 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.func @print_int()
      llvm.func @caml_c_call()
      llvm.mlir.global external @camlIf_then_else_complex__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_complex__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_complex__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_complex__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'If_then_else_complex'
    source_filename = "if_then_else_complex.ml"

    @camlIf_then_else_complex__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlIf_then_else_complex__gc_roots = global [2 x ptr] [ptr @camlIf_then_else_complex, ptr null]
    @camlIf_then_else_complex__data_begin = global i64 0
    @camlIf_then_else_complex__data_end = global i64 0
    @camlIf_then_else_complex__code_begin = global i64 0
    @camlIf_then_else_complex__code_end = global i64 0

    @camlIf_then_else_complex = alias i64, getelementptr inbounds nuw (i8, ptr @camlIf_then_else_complex__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlIf_then_else_complex__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      br i1 true, label %5, label %18

    5:                                                ; preds = %2
      br i1 true, label %6, label %11

    6:                                                ; preds = %5
      br i1 true, label %7, label %8

    7:                                                ; preds = %6
      br label %9

    8:                                                ; preds = %6
      br label %9

    9:                                                ; preds = %7, %8
      %10 = phi i64 [ 41, %8 ], [ 21, %7 ]
      br label %16

    11:                                               ; preds = %5
      br i1 true, label %12, label %13

    12:                                               ; preds = %11
      br label %14

    13:                                               ; preds = %11
      br label %14

    14:                                               ; preds = %12, %13
      %15 = phi i64 [ 81, %13 ], [ 61, %12 ]
      br label %16

    16:                                               ; preds = %9, %14
      %17 = phi i64 [ %15, %14 ], [ %10, %9 ]
      br label %23

    18:                                               ; preds = %2
      br i1 true, label %19, label %20

    19:                                               ; preds = %18
      br label %21

    20:                                               ; preds = %18
      br label %21

    21:                                               ; preds = %19, %20
      %22 = phi i64 [ 121, %20 ], [ 101, %19 ]
      br label %23

    23:                                               ; preds = %16, %21
      %24 = phi i64 [ %22, %21 ], [ %17, %16 ]
      store i64 %24, ptr addrspace(1) addrspacecast (ptr @camlIf_then_else_complex to ptr addrspace(1)), align 4
      %25 = load i64, ptr addrspace(1) addrspacecast (ptr @camlIf_then_else_complex to ptr addrspace(1)), align 4
      %26 = load i64, ptr %3, align 4
      %27 = load i64, ptr %4, align 4
      %28 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %27, i64 %26, ptr @print_int, i64 0, i64 %25)
      %29 = extractvalue { i64, i64, i64 } %28, 0
      store i64 %29, ptr %4, align 4
      %30 = extractvalue { i64, i64, i64 } %28, 1
      store i64 %30, ptr %3, align 4
      %31 = extractvalue { i64, i64, i64 } %28, 2
      %32 = load i64, ptr %3, align 4
      %33 = load i64, ptr %4, align 4
      %34 = insertvalue { i64, i64, i64 } undef, i64 %33, 0
      %35 = insertvalue { i64, i64, i64 } %34, i64 %32, 1
      %36 = insertvalue { i64, i64, i64 } %35, i64 1, 2
      ret { i64, i64, i64 } %36
    }

    declare void @print_int()

    declare void @caml_c_call()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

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
      llvm.func cc_10 @camlIf_then_else_float__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlIf_then_else_float.1 : !llvm.ptr
        %5 = llvm.getelementptr %4[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.addrspacecast %5 : !llvm.ptr to !llvm.ptr<1>
        %7 = llvm.mlir.addressof @camlIf_then_else_float.2 : !llvm.ptr
        %8 = llvm.getelementptr %7[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %9 = llvm.addrspacecast %8 : !llvm.ptr to !llvm.ptr<1>
        %10 = llvm.load %6 : !llvm.ptr<1> -> f64
        %11 = llvm.load %9 : !llvm.ptr<1> -> f64
        %12 = llvm.fcmp "olt" %10, %11 : f64
        %13 = llvm.mlir.constant(3 : i64) : i64
        %14 = llvm.mlir.constant(1 : i64) : i64
        %15 = llvm.select %12, %13, %14 : i1, i64
        %16 = llvm.mlir.constant(3 : i64) : i64
        %17 = llvm.icmp "eq" %15, %16 : i64
        llvm.cond_br %17, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        %18 = llvm.mlir.addressof @camlIf_then_else_float.3 : !llvm.ptr
        %19 = llvm.getelementptr %18[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %20 = llvm.addrspacecast %19 : !llvm.ptr to !llvm.ptr<1>
        llvm.br ^bb3(%20 : !llvm.ptr<1>)
      ^bb2:  // pred: ^bb0
        %21 = llvm.mlir.addressof @camlIf_then_else_float.4 : !llvm.ptr
        %22 = llvm.getelementptr %21[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %23 = llvm.addrspacecast %22 : !llvm.ptr to !llvm.ptr<1>
        llvm.br ^bb3(%23 : !llvm.ptr<1>)
      ^bb3(%24: !llvm.ptr<1>):  // 2 preds: ^bb1, ^bb2
        %25 = llvm.mlir.addressof @camlIf_then_else_float : !llvm.ptr
        %26 = llvm.addrspacecast %25 : !llvm.ptr to !llvm.ptr<1>
        %27 = llvm.getelementptr %26[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %28 = llvm.mlir.addressof @caml_initialize : !llvm.ptr
        %29 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %30 = llvm.load %1 : !llvm.ptr -> i64
        %31 = llvm.load %3 : !llvm.ptr -> i64
        %32 = llvm.mlir.constant(0 : i64) : i64
        %33 = llvm.call cc_11 %29(%31, %30, %28, %32, %27, %24) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %34 = llvm.extractvalue %33[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %34, %3 : i64, !llvm.ptr
        %35 = llvm.extractvalue %33[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %35, %1 : i64, !llvm.ptr
        %36 = llvm.extractvalue %33[2] : !llvm.struct<(i64, i64, i64)>
        %37 = llvm.mlir.constant(1 : i64) : i64
        %38 = llvm.mlir.constant(1 : i64) : i64
        %39 = llvm.load %1 : !llvm.ptr -> i64
        %40 = llvm.load %3 : !llvm.ptr -> i64
        %41 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %42 = llvm.insertvalue %40, %41[0] : !llvm.struct<(i64, i64, i64)>
        %43 = llvm.insertvalue %39, %42[1] : !llvm.struct<(i64, i64, i64)>
        %44 = llvm.insertvalue %38, %43[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %44 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlIf_then_else_float.1("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\08@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlIf_then_else_float.2("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00\14@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlIf_then_else_float.3("\FD\07\00\00\00\00\00\00\00\00\00\00\00\00$@") {addr_space = 0 : i32}
      llvm.mlir.global external constant @camlIf_then_else_float.4("\FD\07\00\00\00\00\00\00\00\00\00\00\00\004@") {addr_space = 0 : i32}
      llvm.func @caml_initialize()
      llvm.func @caml_c_call()
      llvm.mlir.global external @camlIf_then_else_float__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_float__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_float__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlIf_then_else_float__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'If_then_else_float'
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

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlIf_then_else_float__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlIf_then_else_float.1, i64 8) to ptr addrspace(1)), align 8
      %6 = load double, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlIf_then_else_float.2, i64 8) to ptr addrspace(1)), align 8
      %7 = fcmp olt double %5, %6
      %8 = select i1 %7, i64 3, i64 1
      %9 = icmp eq i64 %8, 3
      br i1 %9, label %10, label %11

    10:                                               ; preds = %2
      br label %12

    11:                                               ; preds = %2
      br label %12

    12:                                               ; preds = %10, %11
      %13 = phi ptr addrspace(1) [ addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlIf_then_else_float.4, i64 8) to ptr addrspace(1)), %11 ], [ addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlIf_then_else_float.3, i64 8) to ptr addrspace(1)), %10 ]
      %14 = load i64, ptr %3, align 4
      %15 = load i64, ptr %4, align 4
      %16 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %15, i64 %14, ptr @caml_initialize, i64 0, ptr addrspace(1) addrspacecast (ptr @camlIf_then_else_float to ptr addrspace(1)), ptr addrspace(1) %13)
      %17 = extractvalue { i64, i64, i64 } %16, 0
      store i64 %17, ptr %4, align 4
      %18 = extractvalue { i64, i64, i64 } %16, 1
      store i64 %18, ptr %3, align 4
      %19 = extractvalue { i64, i64, i64 } %16, 2
      %20 = load i64, ptr %3, align 4
      %21 = load i64, ptr %4, align 4
      %22 = insertvalue { i64, i64, i64 } undef, i64 %21, 0
      %23 = insertvalue { i64, i64, i64 } %22, i64 %20, 1
      %24 = insertvalue { i64, i64, i64 } %23, i64 1, 2
      ret { i64, i64, i64 } %24
    }

    declare void @caml_initialize()

    declare void @caml_c_call()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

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
      llvm.func cc_10 @camlIf_then_basic__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.constant(7 : i64) : i64
        %5 = llvm.mlir.constant(11 : i64) : i64
        %6 = llvm.icmp "slt" %4, %5 : i64
        %7 = llvm.mlir.constant(3 : i64) : i64
        %8 = llvm.mlir.constant(1 : i64) : i64
        %9 = llvm.select %6, %7, %8 : i1, i64
        %10 = llvm.mlir.constant(3 : i64) : i64
        %11 = llvm.icmp "eq" %9, %10 : i64
        llvm.cond_br %11, ^bb1, ^bb2
      ^bb1:  // pred: ^bb0
        %12 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb3(%12 : i64)
      ^bb2:  // pred: ^bb0
        %13 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb3(%13 : i64)
      ^bb3(%14: i64):  // 2 preds: ^bb1, ^bb2
        %15 = llvm.mlir.addressof @camlIf_then_basic : !llvm.ptr
        %16 = llvm.addrspacecast %15 : !llvm.ptr to !llvm.ptr<1>
        %17 = llvm.getelementptr %16[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %14, %17 : i64, !llvm.ptr<1>
        %18 = llvm.mlir.constant(1 : i64) : i64
        %19 = llvm.mlir.constant(1 : i64) : i64
        %20 = llvm.load %1 : !llvm.ptr -> i64
        %21 = llvm.load %3 : !llvm.ptr -> i64
        %22 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %23 = llvm.insertvalue %21, %22[0] : !llvm.struct<(i64, i64, i64)>
        %24 = llvm.insertvalue %20, %23[1] : !llvm.struct<(i64, i64, i64)>
        %25 = llvm.insertvalue %19, %24[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %25 : !llvm.struct<(i64, i64, i64)>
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
    ; ModuleID = 'If_then_basic'
    source_filename = "if_then_basic.ml"

    @camlIf_then_basic__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlIf_then_basic__gc_roots = global [2 x ptr] [ptr @camlIf_then_basic, ptr null]
    @camlIf_then_basic__data_begin = global i64 0
    @camlIf_then_basic__data_end = global i64 0
    @camlIf_then_basic__code_begin = global i64 0
    @camlIf_then_basic__code_end = global i64 0

    @camlIf_then_basic = alias i64, getelementptr inbounds nuw (i8, ptr @camlIf_then_basic__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlIf_then_basic__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      br i1 true, label %5, label %6

    5:                                                ; preds = %2
      br label %7

    6:                                                ; preds = %2
      br label %7

    7:                                                ; preds = %5, %6
      %8 = phi i64 [ 1, %6 ], [ 1, %5 ]
      store i64 %8, ptr addrspace(1) addrspacecast (ptr @camlIf_then_basic to ptr addrspace(1)), align 4
      %9 = load i64, ptr %3, align 4
      %10 = load i64, ptr %4, align 4
      %11 = insertvalue { i64, i64, i64 } undef, i64 %10, 0
      %12 = insertvalue { i64, i64, i64 } %11, i64 %9, 1
      %13 = insertvalue { i64, i64, i64 } %12, i64 1, 2
      ret { i64, i64, i64 } %13
    }

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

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
