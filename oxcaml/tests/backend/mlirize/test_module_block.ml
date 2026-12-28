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
  [%expect
    {|
    #loc14 = loc("module_block_ir.ml":10:18)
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
        %23 = ocaml.global "camlModule_block_ir" : !ocaml.value loc(#loc12)
        %24 = ocaml.block_set %23[1] = %22 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc12)
        %25 = ocaml.closure_symbol "camlModule_block_ir__get_10_closure" : !ocaml.closure loc(#loc13)
        %26 = ocaml.coerce %25 : !ocaml.closure -> !ocaml.value loc(#loc13)
        %27 = ocaml.global "camlModule_block_ir" : !ocaml.value loc(#loc13)
        %28 = ocaml.block_set %27[2] = %26 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc13)
      } loc(#loc)
      ocaml.function @get("camlModule_block_ir__get_10") : (!ocaml.unit) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.unit loc("module_block_ir.ml":10:18)):
        %0 = ocaml.global "camlModule_block_ir__mlir_private" : !ocaml.value loc(#loc14)
        %1 = ocaml.block_get %0[1] : !ocaml.value -> !ocaml.int loc(#loc14)
        ocaml.return %1 : !ocaml.int loc(#loc14)
      } loc(#loc14)
      ocaml.static_closure "camlModule_block_ir__get_10_closure" = "camlModule_block_ir__get_10" loc(#loc13)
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
    #loc11 = loc("module_block_ir.ml":6:16)
    #loc12 = loc("module_block_ir.ml":6:5)
    #loc13 = loc("module_block_ir.ml":10:5)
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

let%expect_test "exported_primitives" =
  let name = "exported_primitives" in
  let ocamlopt = find_ocamlopt () in
  let oc = open_out (name ^ ".mli") in
  output_string oc
    {|
    val add : int -> int -> int
    val make : int -> 'a -> 'a array
  |};
  close_out oc;
  let oc = open_out (name ^ ".ml") in
  output_string oc
    {|
    external add : int -> int -> int = "%addint"
    external make : int -> 'a -> 'a array = "caml_array_make"
  |};
  close_out oc;
  let cmd =
    Printf.sprintf
      "env OCAML_COLOR=never OXCAML_TEST=1 %s -nostdlib -nopervasives \
       -mlir-backend -c %s.mli %s.ml > %s.stdout 2>&1"
      ocamlopt name name name
  in
  let exit_status = Sys.command cmd in
  assert (exit_status = 0);
  print_string (read_file (name ^ ".mlir"));
  Sys.remove (name ^ ".mli");
  clean_temp_files name;
  [%expect
    {|
    #loc1 = loc("exported_primitives.ml":2:5)
    #loc2 = loc("exported_primitives.ml":3:5)
    ocaml.module @Exported_primitives {
      ocaml.module_block "camlExported_primitives"(2), "camlExported_primitives__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlExported_primitives__%addint_10_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlExported_primitives" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
        %4 = ocaml.closure_symbol "camlExported_primitives__caml_array_make_14_closure" : !ocaml.closure loc(#loc2)
        %5 = ocaml.coerce %4 : !ocaml.closure -> !ocaml.value loc(#loc2)
        %6 = ocaml.global "camlExported_primitives" : !ocaml.value loc(#loc2)
        %7 = ocaml.block_set %6[1] = %5 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc2)
      } loc(#loc)
      ocaml.function @"camlExported_primitives__%addint_10"("camlExported_primitives__%addint_10") : (!ocaml.int, !ocaml.int) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.int loc("exported_primitives.ml":2:5), %arg1: !ocaml.int loc("exported_primitives.ml":2:5)):
        %0 = ocaml.binop "+" %arg0, %arg1 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc1)
        ocaml.return %0 : !ocaml.int loc(#loc1)
      } loc(#loc1)
      ocaml.static_closure "camlExported_primitives__%addint_10_closure" = "camlExported_primitives__%addint_10" loc(#loc1)
      ocaml.function @camlExported_primitives__caml_array_make_14("camlExported_primitives__caml_array_make_14") : (!ocaml.int, !ocaml.value) -> !ocaml.array {
      ^bb0(%arg0: !ocaml.int loc("exported_primitives.ml":3:5), %arg1: !ocaml.value loc("exported_primitives.ml":3:5)):
        %0 = ocaml.extern_call @caml_array_make(%arg0, %arg1) : (!ocaml.int, !ocaml.value) -> !ocaml.array loc(#loc2)
        ocaml.return %0 : !ocaml.array loc(#loc2)
      } loc(#loc2)
      ocaml.extern @caml_array_make {target = "caml_array_make"} : (!ocaml.int, !ocaml.value) -> !ocaml.array loc(#loc2)
      ocaml.static_closure "camlExported_primitives__caml_array_make_14_closure" = "camlExported_primitives__caml_array_make_14" loc(#loc2)
    } loc(#loc)
    #loc = loc(unknown)
    |}]

let%expect_test "reexported_module_alias" =
  let t =
    test_compile_mli ~name:"reexported_module_alias"
      ~mli:
        {|
    module Alias : sig
      val f : int -> int
    end
  |}
      ~code:
        {|
    module Target = struct
      let f x = x
    end
    module Alias = Target
  |}
  in
  verify_mlir t;
  [%expect {|
    #loc6 = loc("reexported_module_alias.ml":3:17)
    ocaml.module @Reexported_module_alias {
      ocaml.module_block "camlReexported_module_alias"(1), "camlReexported_module_alias__mlir_private"(2) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlReexported_module_alias__f_4_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlReexported_module_alias__mlir_private" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[1] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
        %4 = ocaml.closure_symbol "camlReexported_module_alias__f_4_closure" : !ocaml.closure loc(#loc2)
        %5 = ocaml.coerce %4 : !ocaml.closure -> !ocaml.value loc(#loc2)
        %6 = ocaml.alloc_block 0(%5) : (!ocaml.value) -> !ocaml.value loc(#loc2)
        %7 = ocaml.global "camlReexported_module_alias__mlir_private" : !ocaml.value loc(#loc3)
        %8 = ocaml.block_set %7[0] = %6 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc3)
        %9 = ocaml.global "camlReexported_module_alias__mlir_private" : !ocaml.value loc(#loc4)
        %10 = ocaml.block_get %9[0] : !ocaml.value -> !ocaml.value loc(#loc4)
        %11 = ocaml.global "camlReexported_module_alias" : !ocaml.value loc(#loc5)
        %12 = ocaml.block_set %11[0] = %10 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc5)
      } loc(#loc)
      ocaml.function @f("camlReexported_module_alias__f_4") : (!ocaml.value) -> !ocaml.value {
      ^bb0(%arg0: !ocaml.value loc("reexported_module_alias.ml":3:17)):
        ocaml.return %arg0 : !ocaml.value loc(#loc6)
      } loc(#loc6)
      ocaml.static_closure "camlReexported_module_alias__f_4_closure" = "camlReexported_module_alias__f_4" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("reexported_module_alias.ml":3:7)
    #loc2 = loc("reexported_module_alias.ml":2:21)
    #loc3 = loc("reexported_module_alias.ml":2:5)
    #loc4 = loc("reexported_module_alias.ml":5:20)
    #loc5 = loc("reexported_module_alias.ml":5:5)
    |}]

let%expect_test "included_primitive" =
  let t =
    test_compile_mli ~name:"included_primitive"
      ~mli:
        {|
    val add : int -> int -> int
    val make : int -> 'a -> 'a array
  |}
      ~code:
        {|
    module Inner = struct
      external add : int -> int -> int = "%addint"
      external make : int -> 'a -> 'a array = "caml_array_make"
    end
    include Inner
  |}
  in
  verify_mlir t;
  [%expect {|
    #loc4 = loc("included_primitive.ml":6:5)
    ocaml.module @Included_primitive {
      ocaml.module_block "camlIncluded_primitive"(2), "camlIncluded_primitive__mlir_private"(1) loc(#loc)
      ocaml.entry {
        %0 = ocaml.empty_block : !ocaml.value loc(#loc1)
        %1 = ocaml.global "camlIncluded_primitive__mlir_private" : !ocaml.value loc(#loc2)
        %2 = ocaml.block_set %1[0] = %0 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc2)
        %3 = ocaml.global "camlIncluded_primitive__mlir_private" : !ocaml.value loc(#loc3)
        %4 = ocaml.block_get %3[0] : !ocaml.value -> !ocaml.value loc(#loc3)
        %5 = ocaml.closure_symbol "camlIncluded_primitive__%addint_13_closure" : !ocaml.closure loc(#loc4)
        %6 = ocaml.coerce %5 : !ocaml.closure -> !ocaml.value loc(#loc4)
        %7 = ocaml.global "camlIncluded_primitive" : !ocaml.value loc(#loc4)
        %8 = ocaml.block_set %7[0] = %6 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc4)
        %9 = ocaml.closure_symbol "camlIncluded_primitive__caml_array_make_17_closure" : !ocaml.closure loc(#loc4)
        %10 = ocaml.coerce %9 : !ocaml.closure -> !ocaml.value loc(#loc4)
        %11 = ocaml.global "camlIncluded_primitive" : !ocaml.value loc(#loc4)
        %12 = ocaml.block_set %11[1] = %10 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc4)
      } loc(#loc)
      ocaml.function @"camlIncluded_primitive__%addint_13"("camlIncluded_primitive__%addint_13") : (!ocaml.int, !ocaml.int) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.int loc("included_primitive.ml":6:5), %arg1: !ocaml.int loc("included_primitive.ml":6:5)):
        %0 = ocaml.binop "+" %arg0, %arg1 : !ocaml.int, !ocaml.int -> !ocaml.int loc(#loc4)
        ocaml.return %0 : !ocaml.int loc(#loc4)
      } loc(#loc4)
      ocaml.static_closure "camlIncluded_primitive__%addint_13_closure" = "camlIncluded_primitive__%addint_13" loc(#loc4)
      ocaml.function @camlIncluded_primitive__caml_array_make_17("camlIncluded_primitive__caml_array_make_17") : (!ocaml.int, !ocaml.value) -> !ocaml.array {
      ^bb0(%arg0: !ocaml.int loc("included_primitive.ml":6:5), %arg1: !ocaml.value loc("included_primitive.ml":6:5)):
        %0 = ocaml.extern_call @caml_array_make(%arg0, %arg1) : (!ocaml.int, !ocaml.value) -> !ocaml.array loc(#loc4)
        ocaml.return %0 : !ocaml.array loc(#loc4)
      } loc(#loc4)
      ocaml.extern @caml_array_make {target = "caml_array_make"} : (!ocaml.int, !ocaml.value) -> !ocaml.array loc(#loc4)
      ocaml.static_closure "camlIncluded_primitive__caml_array_make_17_closure" = "camlIncluded_primitive__caml_array_make_17" loc(#loc4)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("included_primitive.ml":2:20)
    #loc2 = loc("included_primitive.ml":2:5)
    #loc3 = loc("included_primitive.ml":6:13)
    |}]
