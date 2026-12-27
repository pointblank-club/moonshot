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
      llvm.func cc_10 @camlBitwise__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.constant(25 : i64) : i64
        %5 = llvm.mlir.constant(21 : i64) : i64
        %6 = llvm.and %4, %5 : i64
        %7 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %8 = llvm.addrspacecast %7 : !llvm.ptr to !llvm.ptr<1>
        %9 = llvm.getelementptr %8[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %6, %9 : i64, !llvm.ptr<1>
        %10 = llvm.mlir.constant(1 : i64) : i64
        %11 = llvm.mlir.constant(25 : i64) : i64
        %12 = llvm.mlir.constant(21 : i64) : i64
        %13 = llvm.or %11, %12 : i64
        %14 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %15 = llvm.addrspacecast %14 : !llvm.ptr to !llvm.ptr<1>
        %16 = llvm.getelementptr %15[1] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %13, %16 : i64, !llvm.ptr<1>
        %17 = llvm.mlir.constant(1 : i64) : i64
        %18 = llvm.mlir.constant(25 : i64) : i64
        %19 = llvm.mlir.constant(21 : i64) : i64
        %20 = llvm.mlir.constant(1 : i64) : i64
        %21 = llvm.xor %18, %19 : i64
        %22 = llvm.or %21, %20 : i64
        %23 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %24 = llvm.addrspacecast %23 : !llvm.ptr to !llvm.ptr<1>
        %25 = llvm.getelementptr %24[2] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %22, %25 : i64, !llvm.ptr<1>
        %26 = llvm.mlir.constant(1 : i64) : i64
        %27 = llvm.mlir.constant(3 : i64) : i64
        %28 = llvm.mlir.constant(9 : i64) : i64
        %29 = llvm.mlir.constant(1 : i64) : i64
        %30 = llvm.ashr %28, %29 : i64
        %31 = llvm.sub %27, %29 : i64
        %32 = llvm.shl %31, %30 : i64
        %33 = llvm.or %32, %29 : i64
        %34 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %35 = llvm.addrspacecast %34 : !llvm.ptr to !llvm.ptr<1>
        %36 = llvm.getelementptr %35[3] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %33, %36 : i64, !llvm.ptr<1>
        %37 = llvm.mlir.constant(1 : i64) : i64
        %38 = llvm.mlir.constant(129 : i64) : i64
        %39 = llvm.mlir.constant(5 : i64) : i64
        %40 = llvm.mlir.constant(1 : i64) : i64
        %41 = llvm.ashr %39, %40 : i64
        %42 = llvm.lshr %38, %40 : i64
        %43 = llvm.lshr %42, %41 : i64
        %44 = llvm.shl %43, %40 : i64
        %45 = llvm.or %44, %40 : i64
        %46 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %47 = llvm.addrspacecast %46 : !llvm.ptr to !llvm.ptr<1>
        %48 = llvm.getelementptr %47[4] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %45, %48 : i64, !llvm.ptr<1>
        %49 = llvm.mlir.constant(1 : i64) : i64
        %50 = llvm.mlir.constant(-127 : i64) : i64
        %51 = llvm.mlir.constant(5 : i64) : i64
        %52 = llvm.mlir.constant(1 : i64) : i64
        %53 = llvm.ashr %51, %52 : i64
        %54 = llvm.ashr %50, %52 : i64
        %55 = llvm.ashr %54, %53 : i64
        %56 = llvm.shl %55, %52 : i64
        %57 = llvm.or %56, %52 : i64
        %58 = llvm.mlir.addressof @camlBitwise : !llvm.ptr
        %59 = llvm.addrspacecast %58 : !llvm.ptr to !llvm.ptr<1>
        %60 = llvm.getelementptr %59[5] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %57, %60 : i64, !llvm.ptr<1>
        %61 = llvm.mlir.constant(1 : i64) : i64
        %62 = llvm.mlir.constant(1 : i64) : i64
        %63 = llvm.load %1 : !llvm.ptr -> i64
        %64 = llvm.load %3 : !llvm.ptr -> i64
        %65 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %66 = llvm.insertvalue %64, %65[0] : !llvm.struct<(i64, i64, i64)>
        %67 = llvm.insertvalue %63, %66[1] : !llvm.struct<(i64, i64, i64)>
        %68 = llvm.insertvalue %62, %67[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %68 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external @camlBitwise__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlBitwise__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlBitwise__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlBitwise__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}]
