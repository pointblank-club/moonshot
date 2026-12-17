open Helpers

let%expect_test "stdlib call" =
  let t =
    test_compile_stdlib ~name:"stdlib_call"
      ~code:{| let () = print_newline () |}
  in
  Printf.printf "%s\n" t.mlir;
  [%expect
    {|
    ocaml.module @Stdlib_call {
      ocaml.module_block "camlStdlib_call"(0), "camlStdlib_call__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant unit : !ocaml.unit loc(#loc1)
        %1 = ocaml.global "camlStdlib" : !ocaml.value loc(#loc2)
        %2 = ocaml.block_get %1[46] : !ocaml.value -> !ocaml.value loc(#loc2)
        %3 = ocaml.coerce %2 : !ocaml.value -> !ocaml.closure loc(#loc2)
        %4 = ocaml.apply %3(%0) : !ocaml.closure, (!ocaml.unit) -> !ocaml.unit loc(#loc2)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("stdlib_call.ml":1:25)
    #loc2 = loc("stdlib_call.ml":1:11)
    |}]
