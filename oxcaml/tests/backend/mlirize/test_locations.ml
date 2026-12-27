open Helpers

(* Each emitted op should carry the source file:line:col of the expression it
   came from, rather than loc(unknown). *)
let%expect_test "source locations" =
  let t =
    test_compile ~name:"locations"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    let a = 10
    let b = a + 20
    |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Locations {
      ocaml.module_block "camlLocations"(2), "camlLocations__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 10 : !ocaml.int loc(#loc1)
        %1 = ocaml.global "camlLocations" : !ocaml.value loc(#loc2)
        %2 = ocaml.block_set %1[0] = %0 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc2)
        %3 = ocaml.global "camlLocations" : !ocaml.value loc(#loc3)
        %4 = ocaml.block_get %3[0] : !ocaml.value -> !ocaml.int loc(#loc3)
        %5 = ocaml.constant 20 : !ocaml.int loc(#loc4)
        %6 = ocaml.binop "+" %4, %5 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc3)
        %7 = ocaml.global "camlLocations" : !ocaml.value loc(#loc5)
        %8 = ocaml.block_set %7[1] = %6 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc5)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("locations.ml":3:13)
    #loc2 = loc("locations.ml":3:5)
    #loc3 = loc("locations.ml":4:13)
    #loc4 = loc("locations.ml":4:17)
    #loc5 = loc("locations.ml":4:5)
    |}]

(* Constants on different lines/columns get distinct locations. *)
let%expect_test "distinct locations" =
  let t =
    test_compile ~name:"multiloc"
      ~code:{|
    let x = 1
    let y = 22
    let z = "s"
    |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Multiloc {
      ocaml.module_block "camlMultiloc"(3), "camlMultiloc__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 1 : !ocaml.int loc(#loc1)
        %1 = ocaml.global "camlMultiloc" : !ocaml.value loc(#loc2)
        %2 = ocaml.block_set %1[0] = %0 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc2)
        %3 = ocaml.constant 22 : !ocaml.int loc(#loc3)
        %4 = ocaml.global "camlMultiloc" : !ocaml.value loc(#loc4)
        %5 = ocaml.block_set %4[1] = %3 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc4)
        %6 = ocaml.constant "s" : !ocaml.string loc(#loc5)
        %7 = ocaml.global "camlMultiloc" : !ocaml.value loc(#loc6)
        %8 = ocaml.block_set %7[2] = %6 {initialize} : !ocaml.value, !ocaml.string -> !ocaml.unit loc(#loc6)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("multiloc.ml":2:13)
    #loc2 = loc("multiloc.ml":2:5)
    #loc3 = loc("multiloc.ml":3:13)
    #loc4 = loc("multiloc.ml":3:5)
    #loc5 = loc("multiloc.ml":4:13)
    #loc6 = loc("multiloc.ml":4:5)
    |}]

(* ocamlformat: disable test for unimplemented expresssions*)
let%expect_test "unsupported expression diagnostic" =
  let t =
    test_compile ~name:"unsupported"
      ~code:
        {|
    (* This is a long comment to force the formatter to keep the string multiline *)
    let x = object end
    |}
  in
  verify_build_stdout t;
  [%expect
    {|
    Compiler exited with status 2
    Compiling module Unsupported to MLIR
    File "unsupported.ml", line 3, characters 12-22:
    3 |     let x = object end
                    ^^^^^^^^^^
    Error: objects are not supported
    |}]
