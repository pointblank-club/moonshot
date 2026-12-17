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
      llvm.func @camlExtern_call_assign__entry() -> i64 {
        %0 = llvm.mlir.addressof @camlExtern_call_assign.1 : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %2 = llvm.mlir.addressof @caml_state : !llvm.ptr
        %3 = llvm.load %2 : !llvm.ptr -> !llvm.ptr
        %4 = llvm.ptrtoint %3 : !llvm.ptr to i64
        %5 = llvm.getelementptr %3[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.load %5 : !llvm.ptr -> !llvm.ptr
        %7 = llvm.ptrtoint %6 : !llvm.ptr to i64
        %8 = llvm.mlir.addressof @caml_puts : !llvm.ptr
        %9 = llvm.mlir.constant(0 : i64) : i64
        %10 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %11 = llvm.call %10(%4, %7, %8, %9, %1) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr) -> i64
        %12 = llvm.mlir.addressof @camlExtern_call_assign : !llvm.ptr
        %13 = llvm.getelementptr %12[0] : (!llvm.ptr) -> !llvm.ptr, i64
        llvm.store %11, %13 : i64, !llvm.ptr
        %14 = llvm.mlir.constant(1 : i64) : i64
        %15 = llvm.mlir.addressof @camlExtern_call_assign : !llvm.ptr
        %16 = llvm.getelementptr %15[0] : (!llvm.ptr) -> !llvm.ptr, i64
        %17 = llvm.load %16 : !llvm.ptr -> i64
        %18 = llvm.mlir.addressof @caml_state : !llvm.ptr
        %19 = llvm.load %18 : !llvm.ptr -> !llvm.ptr
        %20 = llvm.ptrtoint %19 : !llvm.ptr to i64
        %21 = llvm.getelementptr %19[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %22 = llvm.load %21 : !llvm.ptr -> !llvm.ptr
        %23 = llvm.ptrtoint %22 : !llvm.ptr to i64
        %24 = llvm.mlir.addressof @caml_puts_int : !llvm.ptr
        %25 = llvm.mlir.constant(0 : i64) : i64
        %26 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %27 = llvm.call %26(%20, %23, %24, %25, %17) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64) -> i64
        %28 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %28 : i64
      }
      llvm.mlir.global external constant @camlExtern_call_assign.1("\FC\0F\00\00\00\00\00\00Hello from C puts!\00\00\00\00\00\05") {addr_space = 0 : i32}
      llvm.func @caml_puts(!llvm.ptr) -> i64
      llvm.mlir.global external thread_local @caml_state() {addr_space = 0 : i32} : !llvm.ptr
      llvm.func @caml_c_call(i64, i64, !llvm.ptr, i64) -> i64
      llvm.func @caml_puts_int(i64) -> i64
      llvm.mlir.global external @camlExtern_call_assign__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlExtern_call_assign__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlExtern_call_assign__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlExtern_call_assign__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'extern_call_assign.ml'
    source_filename = "extern_call_assign.ml"

    @camlExtern_call_assign__mlir_block = global [2 x i64] [i64 1792, i64 1]
    @camlExtern_call_assign__gc_roots = global [2 x ptr] [ptr @camlExtern_call_assign, ptr null]
    @camlExtern_call_assign.1 = constant [32 x i8] c"\FC\0F\00\00\00\00\00\00Hello from C puts!\00\00\00\00\00\05"
    @caml_state = external thread_local global ptr
    @camlExtern_call_assign__data_begin = global i64 0
    @camlExtern_call_assign__data_end = global i64 0
    @camlExtern_call_assign__code_begin = global i64 0
    @camlExtern_call_assign__code_end = global i64 0

    @camlExtern_call_assign = alias i64, getelementptr inbounds nuw (i8, ptr @camlExtern_call_assign__mlir_block, i64 8)

    define i64 @camlExtern_call_assign__entry() {
      %1 = load ptr, ptr @caml_state, align 8
      %2 = ptrtoint ptr %1 to i64
      %3 = getelementptr i8, ptr %1, i32 8
      %4 = load ptr, ptr %3, align 8
      %5 = ptrtoint ptr %4 to i64
      %6 = call cc129 i64 @caml_c_call(i64 %2, i64 %5, ptr @caml_puts, i64 0, ptr getelementptr inbounds nuw (i8, ptr @camlExtern_call_assign.1, i64 8))
      store i64 %6, ptr @camlExtern_call_assign, align 4
      %7 = load i64, ptr @camlExtern_call_assign, align 4
      %8 = load ptr, ptr @caml_state, align 8
      %9 = ptrtoint ptr %8 to i64
      %10 = getelementptr i8, ptr %8, i32 8
      %11 = load ptr, ptr %10, align 8
      %12 = ptrtoint ptr %11 to i64
      %13 = call cc129 i64 @caml_c_call(i64 %9, i64 %12, ptr @caml_puts_int, i64 0, i64 %7)
      ret i64 1
    }

    declare i64 @caml_puts(ptr)

    declare cc129 i64 @caml_c_call(i64, i64, ptr, i64)

    declare i64 @caml_puts_int(i64)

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
      llvm.func @camlExtern_call_helpers__entry() -> i64 {
        %0 = llvm.mlir.addressof @camlExtern_call_helpers.1 : !llvm.ptr
        %1 = llvm.getelementptr %0[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %2 = llvm.mlir.addressof @caml_state : !llvm.ptr
        %3 = llvm.load %2 : !llvm.ptr -> !llvm.ptr
        %4 = llvm.ptrtoint %3 : !llvm.ptr to i64
        %5 = llvm.getelementptr %3[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %6 = llvm.load %5 : !llvm.ptr -> !llvm.ptr
        %7 = llvm.ptrtoint %6 : !llvm.ptr to i64
        %8 = llvm.mlir.addressof @print_str : !llvm.ptr
        %9 = llvm.mlir.constant(0 : i64) : i64
        %10 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %11 = llvm.call %10(%4, %7, %8, %9, %1) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, !llvm.ptr) -> i64
        %12 = llvm.mlir.constant(83 : i64) : i64
        %13 = llvm.mlir.constant(3 : i64) : i64
        %14 = llvm.add %12, %13 : i64
        %15 = llvm.mlir.constant(1 : i64) : i64
        %16 = llvm.sub %14, %15 : i64
        %17 = llvm.mlir.addressof @caml_state : !llvm.ptr
        %18 = llvm.load %17 : !llvm.ptr -> !llvm.ptr
        %19 = llvm.ptrtoint %18 : !llvm.ptr to i64
        %20 = llvm.getelementptr %18[8] : (!llvm.ptr) -> !llvm.ptr, i8
        %21 = llvm.load %20 : !llvm.ptr -> !llvm.ptr
        %22 = llvm.ptrtoint %21 : !llvm.ptr to i64
        %23 = llvm.mlir.addressof @print_int : !llvm.ptr
        %24 = llvm.mlir.constant(0 : i64) : i64
        %25 = llvm.mlir.addressof @caml_c_call : !llvm.ptr
        %26 = llvm.call %25(%19, %22, %23, %24, %16) : !llvm.ptr, (i64, i64, !llvm.ptr, i64, i64) -> i64
        %27 = llvm.mlir.constant(1 : i64) : i64
        llvm.return %27 : i64
      }
      llvm.mlir.global external constant @camlExtern_call_helpers.1("\FC\0B\00\00\00\00\00\00Hello, MLIR!\00\00\00\03") {addr_space = 0 : i32}
      llvm.func @print_str(!llvm.ptr) -> i64
      llvm.mlir.global external thread_local @caml_state() {addr_space = 0 : i32} : !llvm.ptr
      llvm.func @caml_c_call(i64, i64, !llvm.ptr, i64) -> i64
      llvm.func @print_int(i64) -> i64
      llvm.mlir.global external @camlExtern_call_helpers__data_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlExtern_call_helpers__data_end(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlExtern_call_helpers__code_begin(0 : i64) {addr_space = 0 : i32} : i64
      llvm.mlir.global external @camlExtern_call_helpers__code_end(0 : i64) {addr_space = 0 : i32} : i64
    }
    |}];
  verify_llvm t;
  [%expect
    {|
    ; ModuleID = 'extern_call_helpers.ml'
    source_filename = "extern_call_helpers.ml"

    @camlExtern_call_helpers__mlir_block = global [1 x i64] [i64 768]
    @camlExtern_call_helpers__gc_roots = global [2 x ptr] [ptr @camlExtern_call_helpers, ptr null]
    @camlExtern_call_helpers.1 = constant [24 x i8] c"\FC\0B\00\00\00\00\00\00Hello, MLIR!\00\00\00\03"
    @caml_state = external thread_local global ptr
    @camlExtern_call_helpers__data_begin = global i64 0
    @camlExtern_call_helpers__data_end = global i64 0
    @camlExtern_call_helpers__code_begin = global i64 0
    @camlExtern_call_helpers__code_end = global i64 0

    @camlExtern_call_helpers = alias i64, getelementptr inbounds nuw (i8, ptr @camlExtern_call_helpers__mlir_block, i64 8)

    define i64 @camlExtern_call_helpers__entry() {
      %1 = load ptr, ptr @caml_state, align 8
      %2 = ptrtoint ptr %1 to i64
      %3 = getelementptr i8, ptr %1, i32 8
      %4 = load ptr, ptr %3, align 8
      %5 = ptrtoint ptr %4 to i64
      %6 = call cc129 i64 @caml_c_call(i64 %2, i64 %5, ptr @print_str, i64 0, ptr getelementptr inbounds nuw (i8, ptr @camlExtern_call_helpers.1, i64 8))
      %7 = load ptr, ptr @caml_state, align 8
      %8 = ptrtoint ptr %7 to i64
      %9 = getelementptr i8, ptr %7, i32 8
      %10 = load ptr, ptr %9, align 8
      %11 = ptrtoint ptr %10 to i64
      %12 = call cc129 i64 @caml_c_call(i64 %8, i64 %11, ptr @print_int, i64 0, i64 85)
      ret i64 1
    }

    declare i64 @print_str(ptr)

    declare cc129 i64 @caml_c_call(i64, i64, ptr, i64)

    declare i64 @print_int(i64)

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
