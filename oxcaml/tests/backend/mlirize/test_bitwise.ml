open Helpers

let%expect_test "bitwise and shift" =
  let t =
    test_compile ~name:"bitwise"
      ~code:
        {|
    external ( land ) : int -> int -> int = "%andint"
    external ( lor ) : int -> int -> int = "%orint"
    external ( lxor ) : int -> int -> int = "%xorint"
    external ( lsl ) : int -> int -> int = "%lslint"
    external ( lsr ) : int -> int -> int = "%lsrint"
    external ( asr ) : int -> int -> int = "%asrint"
    let a = 12 land 10
    let b = 12 lor 10
    let c = 12 lxor 10
    let d = 1 lsl 4
    let e = 64 lsr 2
    let f = -64 asr 2
    |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Bitwise {
      ocaml.module_block "camlBitwise"(6), "camlBitwise__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 12 : !ocaml.int loc(#loc1)
        %1 = ocaml.constant 10 : !ocaml.int loc(#loc2)
        %2 = ocaml.binop land %0, %1 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc1)
        %3 = ocaml.global "camlBitwise" : !ocaml.value loc(#loc3)
        %4 = ocaml.block_set %3[0] = %2 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc3)
        %5 = ocaml.constant 12 : !ocaml.int loc(#loc4)
        %6 = ocaml.constant 10 : !ocaml.int loc(#loc5)
        %7 = ocaml.binop lor %5, %6 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc4)
        %8 = ocaml.global "camlBitwise" : !ocaml.value loc(#loc6)
        %9 = ocaml.block_set %8[1] = %7 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc6)
        %10 = ocaml.constant 12 : !ocaml.int loc(#loc7)
        %11 = ocaml.constant 10 : !ocaml.int loc(#loc8)
        %12 = ocaml.binop lxor %10, %11 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc7)
        %13 = ocaml.global "camlBitwise" : !ocaml.value loc(#loc9)
        %14 = ocaml.block_set %13[2] = %12 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc9)
        %15 = ocaml.constant 1 : !ocaml.int loc(#loc10)
        %16 = ocaml.constant 4 : !ocaml.int loc(#loc11)
        %17 = ocaml.binop lsl %15, %16 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc10)
        %18 = ocaml.global "camlBitwise" : !ocaml.value loc(#loc12)
        %19 = ocaml.block_set %18[3] = %17 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc12)
        %20 = ocaml.constant 64 : !ocaml.int loc(#loc13)
        %21 = ocaml.constant 2 : !ocaml.int loc(#loc14)
        %22 = ocaml.binop lsr %20, %21 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc13)
        %23 = ocaml.global "camlBitwise" : !ocaml.value loc(#loc15)
        %24 = ocaml.block_set %23[4] = %22 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc15)
        %25 = ocaml.constant -64 : !ocaml.int loc(#loc16)
        %26 = ocaml.constant 2 : !ocaml.int loc(#loc17)
        %27 = ocaml.binop asr %25, %26 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc16)
        %28 = ocaml.global "camlBitwise" : !ocaml.value loc(#loc18)
        %29 = ocaml.block_set %28[5] = %27 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc18)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("bitwise.ml":8:13)
    #loc2 = loc("bitwise.ml":8:21)
    #loc3 = loc("bitwise.ml":8:5)
    #loc4 = loc("bitwise.ml":9:13)
    #loc5 = loc("bitwise.ml":9:20)
    #loc6 = loc("bitwise.ml":9:5)
    #loc7 = loc("bitwise.ml":10:13)
    #loc8 = loc("bitwise.ml":10:21)
    #loc9 = loc("bitwise.ml":10:5)
    #loc10 = loc("bitwise.ml":11:13)
    #loc11 = loc("bitwise.ml":11:19)
    #loc12 = loc("bitwise.ml":11:5)
    #loc13 = loc("bitwise.ml":12:13)
    #loc14 = loc("bitwise.ml":12:20)
    #loc15 = loc("bitwise.ml":12:5)
    #loc16 = loc("bitwise.ml":13:13)
    #loc17 = loc("bitwise.ml":13:21)
    #loc18 = loc("bitwise.ml":13:5)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlBitwise__mlir_block(dense<[6912, 1, 1, 1, 1, 1, 1]> : tensor<7xi64>) {addr_space = 0 : i32} : !llvm.array<7 x i64>
      llvm.mlir.alias external @camlBitwise : i64 {
        %0 = llvm.mlir.addressof @camlBitwise__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlBitwise__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func @camlBitwise__entry() -> i64 {
        %0 = llvm.mlir.constant(25 : i64) : i64
        %1 = llvm.mlir.constant(21 : i64) : i64
        %2 = llvm.and %0, %1 : i64
        %3 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %4 = llvm.getelementptr %3[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %2, %4 : i64, !llvm.ptr
        %5 = llvm.mlir.constant(1 : i64) : i64
        %6 = llvm.mlir.constant(25 : i64) : i64
        %7 = llvm.mlir.constant(21 : i64) : i64
        %8 = llvm.or %6, %7 : i64
        %9 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %10 = llvm.getelementptr %9[1] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %8, %10 : i64, !llvm.ptr
        %11 = llvm.mlir.constant(1 : i64) : i64
        %12 = llvm.mlir.constant(25 : i64) : i64
        %13 = llvm.mlir.constant(21 : i64) : i64
        %14 = llvm.mlir.constant(1 : i64) : i64
        %15 = llvm.xor %12, %13 : i64
        %16 = llvm.or %15, %14 : i64
        %17 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %18 = llvm.getelementptr %17[2] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %16, %18 : i64, !llvm.ptr
        %19 = llvm.mlir.constant(1 : i64) : i64
        %20 = llvm.mlir.constant(3 : i64) : i64
        %21 = llvm.mlir.constant(9 : i64) : i64
        %22 = llvm.mlir.constant(1 : i64) : i64
        %23 = llvm.ashr %21, %22 : i64
        %24 = llvm.sub %20, %22 : i64
        %25 = llvm.shl %24, %23 : i64
        %26 = llvm.or %25, %22 : i64
        %27 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %28 = llvm.getelementptr %27[3] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %26, %28 : i64, !llvm.ptr
        %29 = llvm.mlir.constant(1 : i64) : i64
        %30 = llvm.mlir.constant(129 : i64) : i64
        %31 = llvm.mlir.constant(5 : i64) : i64
        %32 = llvm.mlir.constant(1 : i64) : i64
        %33 = llvm.ashr %31, %32 : i64
        %34 = llvm.lshr %30, %32 : i64
        %35 = llvm.lshr %34, %33 : i64
        %36 = llvm.shl %35, %32 : i64
        %37 = llvm.or %36, %32 : i64
        %38 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %39 = llvm.getelementptr %38[4] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %37, %39 : i64, !llvm.ptr
        %40 = llvm.mlir.constant(1 : i64) : i64
        %41 = llvm.mlir.constant(-127 : i64) : i64
        %42 = llvm.mlir.constant(5 : i64) : i64
        %43 = llvm.mlir.constant(1 : i64) : i64
        %44 = llvm.ashr %42, %43 : i64
        %45 = llvm.ashr %41, %43 : i64
        %46 = llvm.ashr %45, %44 : i64
        %47 = llvm.shl %46, %43 : i64
        %48 = llvm.or %47, %43 : i64
        %49 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %50 = llvm.getelementptr %49[5] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %48, %50 : i64, !llvm.ptr
        %51 = llvm.mlir.constant(1 : i64) : i64
        %52 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %52 : i64
      }
      llvm.mlir.global external @camlBitwise__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlBitwise__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlBitwise__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlBitwise__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}]
