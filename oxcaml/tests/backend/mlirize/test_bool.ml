open Helpers

let%expect_test "boolean constants" =
  let t = test_compile ~name:"bool_const" ~code:"let a = true\nlet b = false" in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Bool_const {
      ocaml.module_block "camlBool_const"(2), "camlBool_const__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 1 : !ocaml.bool loc(#loc1)
        %1 = ocaml.global "camlBool_const" : !ocaml.value loc(#loc2)
        %2 = ocaml.block_set %1[0] = %0 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc2)
        %3 = ocaml.constant 0 : !ocaml.bool loc(#loc3)
        %4 = ocaml.global "camlBool_const" : !ocaml.value loc(#loc4)
        %5 = ocaml.block_set %4[1] = %3 {initialize} : !ocaml.value, !ocaml.bool -> !ocaml.unit loc(#loc4)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("bool_const.ml":1:9)
    #loc2 = loc("bool_const.ml":1:1)
    #loc3 = loc("bool_const.ml":2:9)
    #loc4 = loc("bool_const.ml":2:1)
    |}]
