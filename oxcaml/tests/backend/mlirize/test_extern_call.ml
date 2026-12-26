open Helpers

let%expect_test "extern call assignment" =
  let t =
    test_compile ~name:"extern_call_assign"
      ~code:
        {|
    external puts : string -> int = "caml_puts"
    external puts_int : int -> unit = "caml_puts_int"
    let a = puts "Hello from C puts!"
    let () = puts_int a
    |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Extern_call_assign {
      ocaml.module_block "camlExtern_call_assign"(1), "camlExtern_call_assign__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant "Hello from C puts!" : !ocaml.string loc(#loc1)
        %1 = ocaml.extern_call @caml_puts(%0) : (!ocaml.string) -> !ocaml.int loc(#loc2)
        %2 = ocaml.global "camlExtern_call_assign" : !ocaml.value loc(#loc3)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc3)
        %4 = ocaml.global "camlExtern_call_assign" : !ocaml.value loc(#loc4)
        %5 = ocaml.block_get %4[0] : !ocaml.value -> !ocaml.int loc(#loc4)
        %6 = ocaml.extern_call @caml_puts_int(%5) : (!ocaml.int) -> !ocaml.unit loc(#loc5)
      } loc(#loc)
      ocaml.extern @caml_puts {target = "caml_puts"} : (!ocaml.string) -> !ocaml.int loc(#loc2)
      ocaml.extern @caml_puts_int {target = "caml_puts_int"} : (!ocaml.int) -> !ocaml.unit loc(#loc5)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("extern_call_assign.ml":4:18)
    #loc2 = loc("extern_call_assign.ml":4:13)
    #loc3 = loc("extern_call_assign.ml":4:5)
    #loc4 = loc("extern_call_assign.ml":5:23)
    #loc5 = loc("extern_call_assign.ml":5:14)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlExtern_call_assign__mlir_block(dense<[1792, 1]> : tensor<2xi64>) {addr_space = 0 : i32} : !llvm.array<2 x i64>
      llvm.mlir.alias external @camlExtern_call_assign : i64 {
        %0 = llvm.mlir.addressof @camlExtern_call_assign__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlExtern_call_assign__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlExtern_call_assign : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func cc_10 @camlExtern_call_assign__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlExtern_call_assign.1 : !llvm.ptr
        %5 = llvm.getelementptr %4[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.addrspacecast %5 : !llvm.ptr to !llvm.ptr<1>
        %7 = llvm.mlir.addressof @caml_puts : !llvm.ptr
        %8 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %9 = llvm.load %1 : !llvm.ptr -> i64
        %10 = llvm.load %3 : !llvm.ptr -> i64
        %11 = llvm.mlir.constant(0 : i64) : i64
        %12 = llvm.call cc_11 %8(%10, %9, %7, %11, %6) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %13 = llvm.extractvalue %12[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %13, %3 : i64, !llvm.ptr
        %14 = llvm.extractvalue %12[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %14, %1 : i64, !llvm.ptr
        %15 = llvm.extractvalue %12[2] : !llvm.struct<(i64, i64, i64)>
        %16 = llvm.mlir.addressof @camlExtern_call_assign : !llvm.ptr
        %17 = llvm.addrspacecast %16 : !llvm.ptr to !llvm.ptr<1>
        %18 = llvm.getelementptr %17[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        llvm.store %15, %18 : i64, !llvm.ptr<1>
        %19 = llvm.mlir.constant(1 : i64) : i64
        %20 = llvm.mlir.addressof @camlExtern_call_assign : !llvm.ptr
        %21 = llvm.addrspacecast %20 : !llvm.ptr to !llvm.ptr<1>
        %22 = llvm.getelementptr %21[0] : (!llvm.ptr<1>) -> !llvm.ptr<1>, i64
        %23 = llvm.load %22 : !llvm.ptr<1> -> i64
        %24 = llvm.mlir.addressof @caml_puts_int : !llvm.ptr
        %25 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %26 = llvm.load %1 : !llvm.ptr -> i64
        %27 = llvm.load %3 : !llvm.ptr -> i64
        %28 = llvm.mlir.constant(0 : i64) : i64
        %29 = llvm.call cc_11 %25(%27, %26, %24, %28, %23) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64) -> !llvm.struct<(i64, i64, i64)>
        %30 = llvm.extractvalue %29[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %30, %3 : i64, !llvm.ptr
        %31 = llvm.extractvalue %29[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %31, %1 : i64, !llvm.ptr
        %32 = llvm.extractvalue %29[2] : !llvm.struct<(i64, i64, i64)>
        %33 = llvm.mlir.constant(1 : i64) : i64
        %34 = llvm.load %1 : !llvm.ptr -> i64
        %35 = llvm.load %3 : !llvm.ptr -> i64
        %36 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %37 = llvm.insertvalue %35, %36[0] : !llvm.struct<(i64, i64, i64)>
        %38 = llvm.insertvalue %34, %37[1] : !llvm.struct<(i64, i64, i64)>
        %39 = llvm.insertvalue %33, %38[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %39 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlExtern_call_assign.1("\FC\0F\00\00\00\00\00\00Hello from C puts!\00\00\00\00\00\05") {addr_space = 0 : i32}
      llvm.func @caml_puts()
      llvm.func @caml_c_call()
      llvm.func @caml_puts_int()
      llvm.mlir.global external @camlExtern_call_assign__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlExtern_call_assign__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlExtern_call_assign__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlExtern_call_assign__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Extern_call_assign'
    source_filename = "extern_call_assign.ml"

    @camlExtern_call_assign__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlExtern_call_assign__gc_roots = global [2 x ptr] [ptr @camlExtern_call_assign, ptr null]
    @camlExtern_call_assign.1 = constant [32 x i8] c"\FC\0F\00\00\00\00\00\00Hello from C puts!\00\00\00\00\00\05"
    @camlExtern_call_assign__data_begin = global i64 0
    @camlExtern_call_assign__data_end = global i64 0
    @camlExtern_call_assign__code_begin = global i64 0
    @camlExtern_call_assign__code_end = global i64 0

    @camlExtern_call_assign = alias i64, getelementptr inbounds nuw (i8, ptr @camlExtern_call_assign__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlExtern_call_assign__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %6, i64 %5, ptr @caml_puts, i64 0, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlExtern_call_assign.1, i64 8) to ptr addrspace(1)))
      %8 = extractvalue { i64, i64, i64 } %7, 0
      store i64 %8, ptr %4, align 4
      %9 = extractvalue { i64, i64, i64 } %7, 1
      store i64 %9, ptr %3, align 4
      %10 = extractvalue { i64, i64, i64 } %7, 2
      store i64 %10, ptr addrspace(1) addrspacecast (ptr @camlExtern_call_assign to ptr addrspace(1)), align 4
      %11 = load i64, ptr addrspace(1) addrspacecast (ptr @camlExtern_call_assign to ptr addrspace(1)), align 4
      %12 = load i64, ptr %3, align 4
      %13 = load i64, ptr %4, align 4
      %14 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %13, i64 %12, ptr @caml_puts_int, i64 0, i64 %11)
      %15 = extractvalue { i64, i64, i64 } %14, 0
      store i64 %15, ptr %4, align 4
      %16 = extractvalue { i64, i64, i64 } %14, 1
      store i64 %16, ptr %3, align 4
      %17 = extractvalue { i64, i64, i64 } %14, 2
      %18 = load i64, ptr %3, align 4
      %19 = load i64, ptr %4, align 4
      %20 = insertvalue { i64, i64, i64 } undef, i64 %19, 0
      %21 = insertvalue { i64, i64, i64 } %20, i64 %18, 1
      %22 = insertvalue { i64, i64, i64 } %21, i64 1, 2
      ret { i64, i64, i64 } %22
    }

    declare void @caml_puts()

    declare void @caml_c_call()

    declare void @caml_puts_int()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}]

let%expect_test "extern call helpers" =
  let t =
    test_compile_and_run ~name:"extern_call_helpers"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    external print_int : int -> unit = "print_int"
    external print_str : string -> unit = "print_str"
    let () = print_str "Hello, MLIR!"
    let () = print_int (41 + 1)
    |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Extern_call_helpers {
      ocaml.module_block "camlExtern_call_helpers"(0), "camlExtern_call_helpers__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant "Hello, MLIR!" : !ocaml.string loc(#loc1)
        %1 = ocaml.extern_call @print_str(%0) : (!ocaml.string) -> !ocaml.unit loc(#loc2)
        %2 = ocaml.constant 41 : !ocaml.int loc(#loc3)
        %3 = ocaml.constant 1 : !ocaml.int loc(#loc4)
        %4 = ocaml.binop "+" %2, %3 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc5)
        %5 = ocaml.extern_call @print_int(%4) : (!ocaml.int) -> !ocaml.unit loc(#loc6)
      } loc(#loc)
      ocaml.extern @print_str {target = "print_str"} : (!ocaml.string) -> !ocaml.unit loc(#loc2)
      ocaml.extern @print_int {target = "print_int"} : (!ocaml.int) -> !ocaml.unit loc(#loc6)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("extern_call_helpers.ml":5:24)
    #loc2 = loc("extern_call_helpers.ml":5:14)
    #loc3 = loc("extern_call_helpers.ml":6:25)
    #loc4 = loc("extern_call_helpers.ml":6:30)
    #loc5 = loc("extern_call_helpers.ml":6:24)
    #loc6 = loc("extern_call_helpers.ml":6:14)
    |}];
  verify_std_mlir t;
  [%expect
    {|
    module {
      llvm.mlir.global external @camlExtern_call_helpers__mlir_block(dense<768> : tensor<1xi64>) {addr_space = 0 : i32} : !llvm.array<1 x i64>
      llvm.mlir.alias external @camlExtern_call_helpers : i64 {
        %0 = llvm.mlir.addressof @camlExtern_call_helpers__mlir_block : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        llvm.return %1 : !llvm.ptr
      }
      llvm.mlir.global external @camlExtern_call_helpers__gc_roots() {addr_space = 0 : i32} : !llvm.array<2 x ptr> {
        %0 = llvm.mlir.zero : !llvm.ptr
        %1 = llvm.mlir.addressof @camlExtern_call_helpers : !llvm.ptr
        %2 = llvm.mlir.undef : !llvm.array<2 x ptr>
        %3 = llvm.insertvalue %1, %2[0] : !llvm.array<2 x ptr>
        %4 = llvm.insertvalue %0, %3[1] : !llvm.array<2 x ptr>
        llvm.return %4 : !llvm.array<2 x ptr>
      }
      llvm.func cc_10 @camlExtern_call_helpers__entry(%arg0: i64, %arg1: i64) -> !llvm.struct<(i64, i64, i64)> attributes {frame_pointer = #llvm.framePointerKind<reserved>, garbageCollector = "statepoint-example", passthrough = ["noimplicitfloat"]} {
        %0 = llvm.mlir.constant(1 : i64) : i64
        %1 = llvm.alloca %0 x i64 : (i64) -> !llvm.ptr
        %2 = llvm.mlir.constant(1 : i64) : i64
        %3 = llvm.alloca %2 x i64 : (i64) -> !llvm.ptr
        llvm.store %arg0, %3 : i64, !llvm.ptr
        llvm.store %arg1, %1 : i64, !llvm.ptr
        %4 = llvm.mlir.addressof @camlExtern_call_helpers.1 : !llvm.ptr
        %5 = llvm.getelementptr %4[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.addrspacecast %5 : !llvm.ptr to !llvm.ptr<1>
        %7 = llvm.mlir.addressof @print_str : !llvm.ptr
        %8 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %9 = llvm.load %1 : !llvm.ptr -> i64
        %10 = llvm.load %3 : !llvm.ptr -> i64
        %11 = llvm.mlir.constant(0 : i64) : i64
        %12 = llvm.call cc_11 %8(%10, %9, %7, %11, %6) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr<1>) -> !llvm.struct<(i64, i64, i64)>
        %13 = llvm.extractvalue %12[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %13, %3 : i64, !llvm.ptr
        %14 = llvm.extractvalue %12[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %14, %1 : i64, !llvm.ptr
        %15 = llvm.extractvalue %12[2] : !llvm.struct<(i64, i64, i64)>
        %16 = llvm.mlir.constant(83 : i64) : i64
        %17 = llvm.mlir.constant(3 : i64) : i64
        %18 = llvm.add %16, %17 : i64
        %19 = llvm.mlir.constant(1 : i64) : i64
        %20 = llvm.sub %18, %19 : i64
        %21 = llvm.mlir.addressof @print_int : !llvm.ptr
        %22 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %23 = llvm.load %1 : !llvm.ptr -> i64
        %24 = llvm.load %3 : !llvm.ptr -> i64
        %25 = llvm.mlir.constant(0 : i64) : i64
        %26 = llvm.call cc_11 %22(%24, %23, %21, %25, %20) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64) -> !llvm.struct<(i64, i64, i64)>
        %27 = llvm.extractvalue %26[0] : !llvm.struct<(i64, i64, i64)>
        llvm.store %27, %3 : i64, !llvm.ptr
        %28 = llvm.extractvalue %26[1] : !llvm.struct<(i64, i64, i64)>
        llvm.store %28, %1 : i64, !llvm.ptr
        %29 = llvm.extractvalue %26[2] : !llvm.struct<(i64, i64, i64)>
        %30 = llvm.mlir.constant(1 : i64) : i64
        %31 = llvm.load %1 : !llvm.ptr -> i64
        %32 = llvm.load %3 : !llvm.ptr -> i64
        %33 = llvm.mlir.undef : !llvm.struct<(i64, i64, i64)>
        %34 = llvm.insertvalue %32, %33[0] : !llvm.struct<(i64, i64, i64)>
        %35 = llvm.insertvalue %31, %34[1] : !llvm.struct<(i64, i64, i64)>
        %36 = llvm.insertvalue %30, %35[2] : !llvm.struct<(i64, i64, i64)>
        llvm.return %36 : !llvm.struct<(i64, i64, i64)>
      }
      llvm.mlir.global external constant @camlExtern_call_helpers.1("\FC\0B\00\00\00\00\00\00Hello, MLIR!\00\00\00\03") {addr_space = 0 : i32}
      llvm.func @print_str()
      llvm.func @caml_c_call()
      llvm.func @print_int()
      llvm.mlir.global external @camlExtern_call_helpers__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlExtern_call_helpers__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlExtern_call_helpers__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlExtern_call_helpers__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'Extern_call_helpers'
    source_filename = "extern_call_helpers.ml"

    @camlExtern_call_helpers__mlir_block = global [1 x i64] [i64 768]
    @camlExtern_call_helpers__gc_roots = global [2 x ptr] [ptr @camlExtern_call_helpers, ptr null]
    @camlExtern_call_helpers.1 = constant [24 x i8] c"\FC\0B\00\00\00\00\00\00Hello, MLIR!\00\00\00\03"
    @camlExtern_call_helpers__data_begin = global i64 0
    @camlExtern_call_helpers__data_end = global i64 0
    @camlExtern_call_helpers__code_begin = global i64 0
    @camlExtern_call_helpers__code_end = global i64 0

    @camlExtern_call_helpers = alias i64, getelementptr inbounds nuw (i8, ptr @camlExtern_call_helpers__mlir_block, i64 8)

    ; Function Attrs: noimplicitfloat
    define ocamlcc { i64, i64, i64 } @camlExtern_call_helpers__entry(i64 %0, i64 %1) #0 gc "statepoint-example" {
      %3 = alloca i64, i64 1, align 8
      %4 = alloca i64, i64 1, align 8
      store i64 %0, ptr %4, align 4
      store i64 %1, ptr %3, align 4
      %5 = load i64, ptr %3, align 4
      %6 = load i64, ptr %4, align 4
      %7 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %6, i64 %5, ptr @print_str, i64 0, ptr addrspace(1) addrspacecast (ptr getelementptr inbounds nuw (i8, ptr @camlExtern_call_helpers.1, i64 8) to ptr addrspace(1)))
      %8 = extractvalue { i64, i64, i64 } %7, 0
      store i64 %8, ptr %4, align 4
      %9 = extractvalue { i64, i64, i64 } %7, 1
      store i64 %9, ptr %3, align 4
      %10 = extractvalue { i64, i64, i64 } %7, 2
      %11 = load i64, ptr %3, align 4
      %12 = load i64, ptr %4, align 4
      %13 = call cc129 { i64, i64, i64 } @caml_c_call(i64 %12, i64 %11, ptr @print_int, i64 0, i64 85)
      %14 = extractvalue { i64, i64, i64 } %13, 0
      store i64 %14, ptr %4, align 4
      %15 = extractvalue { i64, i64, i64 } %13, 1
      store i64 %15, ptr %3, align 4
      %16 = extractvalue { i64, i64, i64 } %13, 2
      %17 = load i64, ptr %3, align 4
      %18 = load i64, ptr %4, align 4
      %19 = insertvalue { i64, i64, i64 } undef, i64 %18, 0
      %20 = insertvalue { i64, i64, i64 } %19, i64 %17, 1
      %21 = insertvalue { i64, i64, i64 } %20, i64 1, 2
      ret { i64, i64, i64 } %21
    }

    declare void @print_str()

    declare void @caml_c_call()

    declare void @print_int()

    attributes #0 = { noimplicitfloat "frame-pointer"="reserved" }

    !llvm.module.flags = !{!0}
    !llvm.ident = !{!1}

    !0 = !{i32 2, !"Debug Info Version", i32 3}
    !1 = !{!"OCaml MLIR dialect unknown"}
    |}];
  verify_stdout t;
  [%expect {|
    Hello, MLIR!
    42
    |}]
