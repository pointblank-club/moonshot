open Helpers

let%expect_test "module_block_ir" =
  let t =
    test_compile ~name:"module_block_ir"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"

    let a = 1
    let a = a + 1
    module M = struct
      let b = a + 10
      let c = "c"
    end
    let get () = M.b
  |}
  in
  verify_mlir t;
  [%expect {|
    #loc13 = loc("module_block_ir.ml":10:18)
    ocaml.module @Module_block_ir {
      ocaml.module_block "camlModule_block_ir"(3), "camlModule_block_ir__mlir_private"(3) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 1 : !ocaml.int loc(#loc1)
        %1 = ocaml.global "camlModule_block_ir__mlir_private" : !ocaml.value loc(#loc2)
        %2 = ocaml.block_set %1[0] = %0 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc2)
        %3 = ocaml.global "camlModule_block_ir__mlir_private" : !ocaml.value loc(#loc3)
        %4 = ocaml.block_get %3[0] : !ocaml.value -> !ocaml.int loc(#loc3)
        %5 = ocaml.constant 1 : !ocaml.int loc(#loc4)
        %6 = ocaml.binop "+" %4, %5 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc3)
        %7 = ocaml.global "camlModule_block_ir" : !ocaml.value loc(#loc5)
        %8 = ocaml.block_set %7[0] = %6 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc5)
        %9 = ocaml.global "camlModule_block_ir" : !ocaml.value loc(#loc6)
        %10 = ocaml.block_get %9[0] : !ocaml.value -> !ocaml.int loc(#loc6)
        %11 = ocaml.constant 10 : !ocaml.int loc(#loc7)
        %12 = ocaml.binop "+" %10, %11 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc6)
        %13 = ocaml.global "camlModule_block_ir__mlir_private" : !ocaml.value loc(#loc8)
        %14 = ocaml.block_set %13[1] = %12 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc8)
        %15 = ocaml.constant "c" : !ocaml.string loc(#loc9)
        %16 = ocaml.global "camlModule_block_ir__mlir_private" : !ocaml.value loc(#loc10)
        %17 = ocaml.block_set %16[2] = %15 {initialize} : !ocaml.value, !ocaml.string -> !ocaml.unit loc(#loc10)
        %18 = ocaml.global "camlModule_block_ir__mlir_private" : !ocaml.value loc(#loc11)
        %19 = ocaml.block_get %18[1] : !ocaml.value -> !ocaml.value loc(#loc11)
        %20 = ocaml.global "camlModule_block_ir__mlir_private" : !ocaml.value loc(#loc11)
        %21 = ocaml.block_get %20[2] : !ocaml.value -> !ocaml.value loc(#loc11)
        %22 = ocaml.alloc_block 0(%19, %21) : (!ocaml.value, !ocaml.value) -> !ocaml.value loc(#loc11)
        %23 = ocaml.global "camlModule_block_ir" : !ocaml.value loc(#loc11)
        %24 = ocaml.block_set %23[1] = %22 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc11)
        %25 = ocaml.closure_symbol "camlModule_block_ir__get_10_closure" : !ocaml.closure loc(#loc12)
        %26 = ocaml.coerce %25 : !ocaml.closure -> !ocaml.value loc(#loc12)
        %27 = ocaml.global "camlModule_block_ir" : !ocaml.value loc(#loc12)
        %28 = ocaml.block_set %27[2] = %26 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc12)
      } loc(#loc)
      ocaml.function @get("camlModule_block_ir__get_10") : (!ocaml.unit) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.unit loc("module_block_ir.ml":10:18)):
        %0 = ocaml.global "camlModule_block_ir__mlir_private" : !ocaml.value loc(#loc13)
        %1 = ocaml.block_get %0[1] : !ocaml.value -> !ocaml.int loc(#loc13)
        ocaml.return %1 : !ocaml.int loc(#loc13)
      } loc(#loc13)
      ocaml.static_closure "camlModule_block_ir__get_10_closure" = "camlModule_block_ir__get_10" loc(#loc12)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("module_block_ir.ml":4:13)
    #loc2 = loc("module_block_ir.ml":4:5)
    #loc3 = loc("module_block_ir.ml":5:13)
    #loc4 = loc("module_block_ir.ml":5:17)
    #loc5 = loc("module_block_ir.ml":5:5)
    #loc6 = loc("module_block_ir.ml":7:15)
    #loc7 = loc("module_block_ir.ml":7:19)
    #loc8 = loc("module_block_ir.ml":7:7)
    #loc9 = loc("module_block_ir.ml":8:15)
    #loc10 = loc("module_block_ir.ml":8:7)
    #loc11 = loc("module_block_ir.ml":6:5)
    #loc12 = loc("module_block_ir.ml":10:5)
    |}]

let%expect_test "module_block_execution" =
  let t =
    test_compile_and_run ~name:"module_block_execution"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    external print_int : int -> unit = "print_int"

    let base = 40
    module Inner = struct
      let offset = 2
      let value = base + offset
    end
    let read () = Inner.value + base
    let () = print_int (read ())
  |}
  in
  verify_stdout t;
  [%expect {| 82 |}]

let%expect_test "qualified_primitives" =
  let t =
    test_compile_and_run_stdlib ~name:"qualified_primitives"
      ~code:
        {|
    module Prims = struct
      external get : int array -> int -> int = "%array_safe_get"
      external ( + ) : int -> int -> int = "%addint"
      let add = ( + )
    end

    let () =
      let plus = Prims.( + ) in
      print_int (Prims.add (Prims.get [| 5; 6 |] 1) (plus 1 2))
  |}
  in
  verify_stdout t;
  [%expect {| 9 |}]

let%expect_test "functor_diagnostic" =
  let t =
    test_compile ~name:"functor_diagnostic"
      ~code:
        {|
    module F (X : sig end) = struct let v = 1 end
  |}
  in
  verify_build_stdout t;
  [%expect {|
    Compiler exited with status 2
    Compiling module Functor_diagnostic to MLIR
    File "functor_diagnostic.ml", line 2, characters 13-49:
    2 |     module F (X : sig end) = struct let v = 1 end
                     ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    Error: functors are not supported
    |}]
