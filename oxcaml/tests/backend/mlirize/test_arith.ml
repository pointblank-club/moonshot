open Helpers

let%expect_test "arithmetic" =
  let t =
    test_compile ~name:"arith"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    external ( * ) : int -> int -> int = "%mulint"
    let res = 1 + 2 * 3
    |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Arith {
      ocaml.module_block "camlArith"(1), "camlArith__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 1 : !ocaml.int loc(#loc1)
        %1 = ocaml.constant 2 : !ocaml.int loc(#loc2)
        %2 = ocaml.constant 3 : !ocaml.int loc(#loc3)
        %3 = ocaml.binop "*" %1, %2 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc2)
        %4 = ocaml.binop "+" %0, %3 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc1)
        %5 = ocaml.global "camlArith" : !ocaml.value loc(#loc4)
        %6 = ocaml.block_set %5[0] = %4 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc4)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("arith.ml":4:15)
    #loc2 = loc("arith.ml":4:19)
    #loc3 = loc("arith.ml":4:23)
    #loc4 = loc("arith.ml":4:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlArith__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlArith : i64 {
        %0 = llvm.mlir.addressof @camlArith__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlArith__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlArith : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func @camlArith__entry() -> i64 {
        %0 = llvm.mlir.constant(3 : i64) : i64
        %1 = llvm.mlir.constant(5 : i64) : i64
        %2 = llvm.mlir.constant(7 : i64) : i64
        %3 = llvm.mlir.constant(1 : i64) : i64
        %4 = llvm.sub %1, %3 : i64
        %5 = llvm.ashr %2, %3 : i64
        %6 = llvm.mul %4, %5 : i64
        %7 = llvm.add %6, %3 : i64
        %8 = llvm.add %0, %7 : i64
        %9 = llvm.mlir.constant(1 : i64) : i64
        %10 = llvm.sub %8, %9 : i64
        %11 = llvm.mlir.addressof @camlArith : !llvm.ptr
        %12 = llvm.getelementptr %11[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %10, %12 : i64, !llvm.ptr
        %13 = llvm.mlir.constant(1 : i64) : i64
        %14 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %14 : i64
      }
      llvm.mlir.global external @camlArith__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlArith__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlArith__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlArith__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'arith.ml'
    source_filename = "arith.ml"

    @camlArith__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlArith__gc_roots = global [2 x ptr] [ptr @camlArith, ptr null]
    @camlArith__data_begin = global i64 0
    @camlArith__data_end = global i64 0
    @camlArith__code_begin = global i64 0
    @camlArith__code_end = global i64 0

    @camlArith = alias i64, getelementptr inbounds nuw (i8, ptr @camlArith__mlir_block, i64 8)

    define i64 @camlArith__entry() {
      store i64 15, ptr @camlArith, align 4
      ret i64 1
    }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]
