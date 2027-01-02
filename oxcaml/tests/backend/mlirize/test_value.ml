open Helpers

let%expect_test "value_type_ir" =
  let t =
    test_compile ~name:"value_type_ir"
      ~code:{|
    let dup x = (x, x)
    let use () = dup 3
  |}
  in
  verify_mlir t;
  [%expect
    {|
    #loc3 = loc("value_type_ir.ml":2:17)
    #loc4 = loc("value_type_ir.ml":3:18)
    ocaml.module @Value_type_ir {
      ocaml.module_block "camlValue_type_ir"(2), "camlValue_type_ir__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlValue_type_ir__dup_4_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlValue_type_ir" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
        %4 = ocaml.closure_symbol "camlValue_type_ir__use_7_closure" : !ocaml.closure loc(#loc2)
        %5 = ocaml.coerce %4 : !ocaml.closure -> !ocaml.value loc(#loc2)
        %6 = ocaml.global "camlValue_type_ir" : !ocaml.value loc(#loc2)
        %7 = ocaml.block_set %6[1] = %5 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc2)
      } loc(#loc)
      ocaml.function @dup("camlValue_type_ir__dup_4") : (!ocaml.value) -> !ocaml.value {
      ^bb0(%arg0: !ocaml.value loc("value_type_ir.ml":2:17)):
        %0 = ocaml.alloc_block 0(%arg0, %arg0) : (!ocaml.value, !ocaml.value) -> !ocaml.value loc(#loc3)
        ocaml.return %0 : !ocaml.value loc(#loc3)
      } loc(#loc3)
      ocaml.static_closure "camlValue_type_ir__dup_4_closure" = "camlValue_type_ir__dup_4" loc(#loc1)
      ocaml.function @use("camlValue_type_ir__use_7") : (!ocaml.unit) -> !ocaml.value {
      ^bb0(%arg0: !ocaml.unit loc("value_type_ir.ml":3:18)):
        %0 = ocaml.constant 3 : !ocaml.int loc(#loc5)
        %1 = ocaml.coerce %0 : !ocaml.int -> !ocaml.value loc(#loc4)
        %2 = ocaml.call "dup"("camlValue_type_ir__dup_4") (%1) : (!ocaml.value) -> !ocaml.value loc(#loc4)
        ocaml.return %2 : !ocaml.value loc(#loc4)
      } loc(#loc4)
      ocaml.static_closure "camlValue_type_ir__use_7_closure" = "camlValue_type_ir__use_7" loc(#loc2)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("value_type_ir.ml":2:5)
    #loc2 = loc("value_type_ir.ml":3:5)
    #loc5 = loc("value_type_ir.ml":3:22)
    |}]

let%expect_test "boxed_integer_ir" =
  let t =
    test_compile ~name:"boxed_integer_ir"
      ~code:
        {|
    external add : int64 -> int64 -> int64 = "%int64_add"
    external length : string -> int = "%string_length"
    let big = add 1L 2L
    let len = length "four"
  |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Boxed_integer_ir {
      ocaml.module_block "camlBoxed_integer_ir"(2), "camlBoxed_integer_ir__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant "1" : !ocaml.string loc(#loc1)
        %1 = ocaml.extern_call @caml_int64_of_string(%0) : (!ocaml.string) -> !ocaml.value loc(#loc1)
        %2 = ocaml.constant "2" : !ocaml.string loc(#loc2)
        %3 = ocaml.extern_call @caml_int64_of_string(%2) : (!ocaml.string) -> !ocaml.value loc(#loc2)
        %4 = ocaml.coerce %1 : !ocaml.value -> !ocaml.boxed_int<64, "int64"> loc(#loc3)
        %5 = ocaml.coerce %3 : !ocaml.value -> !ocaml.boxed_int<64, "int64"> loc(#loc3)
        %6 = ocaml.binop "+" %4, %5 : !ocaml.boxed_int<64, "int64">, !ocaml.boxed_int<64, "int64"> -> !ocaml.boxed_int<64, "int64"> loc(#loc3)
        %7 = ocaml.coerce %6 : !ocaml.boxed_int<64, "int64"> -> !ocaml.value loc(#loc3)
        %8 = ocaml.global "camlBoxed_integer_ir" : !ocaml.value loc(#loc4)
        %9 = ocaml.block_set %8[0] = %7 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc4)
        %10 = ocaml.constant "four" : !ocaml.string loc(#loc5)
        %11 = ocaml.bytes_length %10 : !ocaml.string -> !ocaml.int loc(#loc6)
        %12 = ocaml.global "camlBoxed_integer_ir" : !ocaml.value loc(#loc7)
        %13 = ocaml.block_set %12[1] = %11 {initialize} : !ocaml.value, !ocaml.int -> !ocaml.unit loc(#loc7)
      } loc(#loc)
      ocaml.extern @caml_int64_of_string {target = "caml_int64_of_string"} : (!ocaml.string) -> !ocaml.value loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("boxed_integer_ir.ml":4:19)
    #loc2 = loc("boxed_integer_ir.ml":4:22)
    #loc3 = loc("boxed_integer_ir.ml":4:15)
    #loc4 = loc("boxed_integer_ir.ml":4:5)
    #loc5 = loc("boxed_integer_ir.ml":5:22)
    #loc6 = loc("boxed_integer_ir.ml":5:15)
    #loc7 = loc("boxed_integer_ir.ml":5:5)
    |}]
