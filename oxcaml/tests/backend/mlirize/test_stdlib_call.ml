open Helpers

let%expect_test "stdlib call" =
  let t =
    test_compile_stdlib ~name:"stdlib_call"
      ~code:{| let () = print_newline () |}
  in
  Printf.printf "%s\n" t.mlir;
  [%expect
    {| <file stdlib_call.mlir does not exist> |}]
