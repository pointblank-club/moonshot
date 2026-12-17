open Helpers

let%expect_test "logical operators" =
  let t =
    test_compile ~name:"logical"
      ~code:
        {|
    external ( < ) : int -> int -> bool = "%lessthan"
    external ( && ) : bool -> bool -> bool = "%sequand"
    external ( || ) : bool -> bool -> bool = "%sequor"
    external not : bool -> bool = "%boolnot"
    let conj = 3 < 5 && 2 < 1
    let disj = 1 < 2 || 5 < 4
    let neg = not (1 < 2)
    |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Logical {
      ocaml.module_block "camlLogical"(3), "camlLogical__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 3 : !ocaml.int loc(#loc1)
        %1 = ocaml.constant 5 : !ocaml.int loc(#loc2)
        %2 = ocaml.cmp "lt" %0, %1 : !ocaml.int -> !ocaml.bool loc(#loc1)
        %3 = ocaml.if_then_else %2 : !ocaml.bool -> !ocaml.bool then {
          %18 = ocaml.constant 2 : !ocaml.int loc(#loc3)
          %19 = ocaml.constant 1 : !ocaml.int loc(#loc4)
          %20 = ocaml.cmp "lt" %18, %19 : !ocaml.int -> !ocaml.bool loc(#loc3)
          ocaml.yield %20 : !ocaml.bool loc(#loc1)
        } else {
          %18 = ocaml.constant 0 : !ocaml.bool loc(#loc1)
          ocaml.yield %18 : !ocaml.bool loc(#loc1)
        } loc(#loc1)
        %4 = ocaml.global "camlLogical" : !ocaml.value loc(#loc5)
        %5 = ocaml.block_set %4[0] = %3 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc5)
        %6 = ocaml.constant 1 : !ocaml.int loc(#loc6)
        %7 = ocaml.constant 2 : !ocaml.int loc(#loc7)
        %8 = ocaml.cmp "lt" %6, %7 : !ocaml.int -> !ocaml.bool loc(#loc6)
        %9 = ocaml.if_then_else %8 : !ocaml.bool -> !ocaml.bool then {
          %18 = ocaml.constant 1 : !ocaml.bool loc(#loc6)
          ocaml.yield %18 : !ocaml.bool loc(#loc6)
        } else {
          %18 = ocaml.constant 5 : !ocaml.int loc(#loc8)
          %19 = ocaml.constant 4 : !ocaml.int loc(#loc9)
          %20 = ocaml.cmp "lt" %18, %19 : !ocaml.int -> !ocaml.bool loc(#loc8)
          ocaml.yield %20 : !ocaml.bool loc(#loc6)
        } loc(#loc6)
        %10 = ocaml.global "camlLogical" : !ocaml.value loc(#loc10)
        %11 = ocaml.block_set %10[1] = %9 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc10)
        %12 = ocaml.constant 1 : !ocaml.int loc(#loc11)
        %13 = ocaml.constant 2 : !ocaml.int loc(#loc12)
        %14 = ocaml.cmp "lt" %12, %13 : !ocaml.int -> !ocaml.bool loc(#loc13)
        %15 = ocaml.not %14 : !ocaml.bool loc(#loc14)
        %16 = ocaml.global "camlLogical" : !ocaml.value loc(#loc15)
        %17 = ocaml.block_set %16[2] = %15 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc15)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("logical.ml":6:16)
    #loc2 = loc("logical.ml":6:20)
    #loc3 = loc("logical.ml":6:25)
    #loc4 = loc("logical.ml":6:29)
    #loc5 = loc("logical.ml":6:5)
    #loc6 = loc("logical.ml":7:16)
    #loc7 = loc("logical.ml":7:20)
    #loc8 = loc("logical.ml":7:25)
    #loc9 = loc("logical.ml":7:29)
    #loc10 = loc("logical.ml":7:5)
    #loc11 = loc("logical.ml":8:20)
    #loc12 = loc("logical.ml":8:24)
    #loc13 = loc("logical.ml":8:19)
    #loc14 = loc("logical.ml":8:15)
    #loc15 = loc("logical.ml":8:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlLogical__mlir_block(dense<[3840, 1, 1, 1]> : tensor<4xi64>) {addr_space = 0 : i32} : !llvm.array<4 x i64>
      llvm.mlir.alias external @camlLogical : i64 {
        %0 = llvm.mlir.addressof @camlLogical__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlLogical__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlLogical : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func @camlLogical__entry() -> i64 {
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
        %8 = llvm.mlir.constant(5 : i64) : i64
        %9 = llvm.mlir.constant(3 : i64) : i64
        %10 = llvm.icmp "slt" %8, %9 : i64
        %11 = llvm.mlir.constant(3 : i64) : i64
        %12 = llvm.mlir.constant(1 : i64) : i64
        %13 = llvm.select %10, %11, %12 : i1, i64
        llvm.br ^bb3(%13 : i64)
      ^bb2:  // pred: ^bb0
        %14 = llvm.mlir.constant(1 : i64) : i64
        llvm.br ^bb3(%14 : i64)
      ^bb3(%15: i64):  // 2 preds: ^bb1, ^bb2
        %16 = llvm.mlir.addressof @camlLogical : !llvm.ptr
        %17 = llvm.getelementptr %16[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %15, %17 : i64, !llvm.ptr
        %18 = llvm.mlir.constant(1 : i64) : i64
        %19 = llvm.mlir.constant(3 : i64) : i64
        %20 = llvm.mlir.constant(5 : i64) : i64
        %21 = llvm.icmp "slt" %19, %20 : i64
        %22 = llvm.mlir.constant(3 : i64) : i64
        %23 = llvm.mlir.constant(1 : i64) : i64
        %24 = llvm.select %21, %22, %23 : i1, i64
        %25 = llvm.mlir.constant(3 : i64) : i64
        %26 = llvm.icmp "eq" %24, %25 : i64
        llvm.cond_br %26, ^bb4, ^bb5
      ^bb4:  // pred: ^bb3
        %27 = llvm.mlir.constant(3 : i64) : i64
        llvm.br ^bb6(%27 : i64)
      ^bb5:  // pred: ^bb3
        %28 = llvm.mlir.constant(11 : i64) : i64
        %29 = llvm.mlir.constant(9 : i64) : i64
        %30 = llvm.icmp "slt" %28, %29 : i64
        %31 = llvm.mlir.constant(3 : i64) : i64
        %32 = llvm.mlir.constant(1 : i64) : i64
        %33 = llvm.select %30, %31, %32 : i1, i64
        llvm.br ^bb6(%33 : i64)
      ^bb6(%34: i64):  // 2 preds: ^bb4, ^bb5
        %35 = llvm.mlir.addressof @camlLogical : !llvm.ptr
        %36 = llvm.getelementptr %35[1] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %34, %36 : i64, !llvm.ptr
        %37 = llvm.mlir.constant(1 : i64) : i64
        %38 = llvm.mlir.constant(3 : i64) : i64
        %39 = llvm.mlir.constant(5 : i64) : i64
        %40 = llvm.icmp "slt" %38, %39 : i64
        %41 = llvm.mlir.constant(3 : i64) : i64
        %42 = llvm.mlir.constant(1 : i64) : i64
        %43 = llvm.select %40, %41, %42 : i1, i64
        %44 = llvm.mlir.constant(2 : i64) : i64
        %45 = llvm.xor %43, %44 : i64
        %46 = llvm.mlir.addressof @camlLogical : !llvm.ptr
        %47 = llvm.getelementptr %46[2] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %45, %47 : i64, !llvm.ptr
        %48 = llvm.mlir.constant(1 : i64) : i64
        %49 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %49 : i64
      }
      llvm.mlir.global external @camlLogical__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlLogical__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlLogical__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlLogical__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'logical.ml'
    source_filename = "logical.ml"

    @camlLogical__mlir_block = global [4 x i64] [i64 3840, i64 1, i64 1, i64 1]
    @camlLogical__gc_roots = global [2 x ptr] [ptr @camlLogical, ptr null]
    @camlLogical__data_begin = global i64 0
    @camlLogical__data_end = global i64 0
    @camlLogical__code_begin = global i64 0
    @camlLogical__code_end = global i64 0

    @camlLogical = alias i64, getelementptr inbounds nuw (i8, ptr @camlLogical__mlir_block, i64 8)

    define i64 @camlLogical__entry() {
      br i1 true, label %1, label %2

    1:                                                ; preds = %0
      br label %3

    2:                                                ; preds = %0
      br label %3

    3:                                                ; preds = %1, %2
      %4 = phi i64 [ 1, %2 ], [ 1, %1 ]
      store i64 %4, ptr @camlLogical, align 4
      br i1 true, label %5, label %6

    5:                                                ; preds = %3
      br label %7

    6:                                                ; preds = %3
      br label %7

    7:                                                ; preds = %5, %6
      %8 = phi i64 [ 1, %6 ], [ 3, %5 ]
      store i64 %8, ptr getelementptr (i8, ptr @camlLogical, i64 8), align 4
      store i64 1, ptr getelementptr (i8, ptr @camlLogical, i64 16), align 4
      ret i64 1
    }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]
