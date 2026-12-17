open Helpers

let%expect_test "match_ir" =
  let t =
    test_compile ~name:"match_ir"
      ~code:
        {|
    type t = A | B of int | C of int * int

    let f x = match x with A -> 0 | B n -> n | C (a, _) -> a
  |}
  in
  verify_mlir t;
  [%expect {|
    #loc2 = loc("match_ir.ml":4:15)
    ocaml.module @Match_ir {
      ocaml.module_block "camlMatch_ir"(1), "camlMatch_ir__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.closure_symbol "camlMatch_ir__f_8_closure" : !ocaml.closure loc(#loc1)
        %1 = ocaml.coerce %0 : !ocaml.closure -> !ocaml.value loc(#loc1)
        %2 = ocaml.global "camlMatch_ir" : !ocaml.value loc(#loc1)
        %3 = ocaml.block_set %2[0] = %1 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc1)
      } loc(#loc)
      ocaml.function @f("camlMatch_ir__f_8") : (!ocaml.value) -> !ocaml.int {
      ^bb0(%arg0: !ocaml.value loc("match_ir.ml":4:15)):
        %0 = ocaml.constant 0 : !ocaml.int loc(#loc3)
        %1 = ocaml.coerce %arg0 : !ocaml.value -> !ocaml.int loc(#loc3)
        %2 = ocaml.cmp "eq" %1, %0 : !ocaml.int -> !ocaml.bool loc(#loc3)
        %3 = ocaml.if_then_else %2 : !ocaml.bool -> !ocaml.bool then {
          %5 = ocaml.constant 1 : !ocaml.bool loc(#loc2)
          ocaml.yield %5 : !ocaml.bool loc(#loc2)
        } else {
          %5 = ocaml.constant 0 : !ocaml.bool loc(#loc2)
          ocaml.yield %5 : !ocaml.bool loc(#loc2)
        } loc(#loc2)
        %4 = ocaml.if_then_else %3 : !ocaml.bool -> !ocaml.int then {
          %5 = ocaml.constant 0 : !ocaml.int loc(#loc4)
          ocaml.yield %5 : !ocaml.int loc(#loc2)
        } else {
          %5 = ocaml.is_int %arg0 : !ocaml.value -> !ocaml.bool loc(#loc5)
          %6 = ocaml.not %5 : !ocaml.bool loc(#loc5)
          %7 = ocaml.if_then_else %6 : !ocaml.bool -> !ocaml.bool then {
            %10 = ocaml.get_tag %arg0 : !ocaml.value -> !ocaml.int loc(#loc5)
            %11 = ocaml.constant 0 : !ocaml.int loc(#loc5)
            %12 = ocaml.cmp "eq" %10, %11 : !ocaml.int -> !ocaml.bool loc(#loc5)
            ocaml.yield %12 : !ocaml.bool loc(#loc5)
          } else {
            %10 = ocaml.constant 0 : !ocaml.bool loc(#loc5)
            ocaml.yield %10 : !ocaml.bool loc(#loc5)
          } loc(#loc5)
          %8 = ocaml.if_then_else %7 : !ocaml.bool -> !ocaml.bool then {
            %10 = ocaml.constant 1 : !ocaml.bool loc(#loc2)
            ocaml.yield %10 : !ocaml.bool loc(#loc2)
          } else {
            %10 = ocaml.constant 0 : !ocaml.bool loc(#loc2)
            ocaml.yield %10 : !ocaml.bool loc(#loc2)
          } loc(#loc2)
          %9 = ocaml.if_then_else %8 : !ocaml.bool -> !ocaml.int then {
            %10 = ocaml.block_get %arg0[0] : !ocaml.value -> !ocaml.value loc(#loc5)
            %11 = ocaml.coerce %10 : !ocaml.value -> !ocaml.int loc(#loc6)
            ocaml.yield %11 : !ocaml.int loc(#loc2)
          } else {
            %10 = ocaml.block_get %arg0[0] : !ocaml.value -> !ocaml.value loc(#loc7)
            %11 = ocaml.coerce %10 : !ocaml.value -> !ocaml.int loc(#loc8)
            ocaml.yield %11 : !ocaml.int loc(#loc2)
          } loc(#loc2)
          ocaml.yield %9 : !ocaml.int loc(#loc2)
        } loc(#loc2)
        ocaml.return %4 : !ocaml.int loc(#loc2)
      } loc(#loc2)
      ocaml.static_closure "camlMatch_ir__f_8_closure" = "camlMatch_ir__f_8" loc(#loc1)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("match_ir.ml":4:5)
    #loc3 = loc("match_ir.ml":4:28)
    #loc4 = loc("match_ir.ml":4:33)
    #loc5 = loc("match_ir.ml":4:37)
    #loc6 = loc("match_ir.ml":4:39)
    #loc7 = loc("match_ir.ml":4:48)
    #loc8 = loc("match_ir.ml":4:51)
    |}]

let%expect_test "match_execution" =
  let t =
    test_compile_and_run ~name:"match_execution"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    external ( * ) : int -> int -> int = "%mulint"
    external ( = ) : int -> int -> bool = "%equal"
    external ( > ) : int -> int -> bool = "%greaterthan"
    external print_int : int -> unit = "print_int"

    type shape = Empty | Square of int | Rect of int * int | Tagged of shape

    let rec area s =
      match s with
      | Empty -> 0
      | Square n -> n * n
      | Rect (w, h) when w = h -> 1000 + (w * h)
      | Rect (w, h) -> w * h
      | Tagged inner -> area inner + 1

    let classify n =
      match n with 0 -> 10 | 1 | 2 | 3 -> 20 | n when n > 100 -> 30 | _ -> 40

    let rec sum l = match l with [] -> 0 | x :: rest -> x + sum rest

    let first_two l = match l with x :: (y :: _ as rest) -> x + y + sum rest
                                | [x] -> x | [] -> 0

    let opt o = match o with Some (Some v) -> v | Some None -> 1 | None -> 2

    let chr c = match c with 'a' .. 'z' -> 1 | 'A' .. 'Z' -> 2 | _ -> 3

    let () =
      print_int (area Empty);
      print_int (area (Square 4));
      print_int (area (Rect (3, 3)));
      print_int (area (Rect (2, 5)));
      print_int (area (Tagged (Tagged (Square 2))));
      print_int (classify 0);
      print_int (classify 2);
      print_int (classify 500);
      print_int (classify 7);
      print_int (sum [1; 2; 3; 4]);
      print_int (first_two [5; 6; 7]);
      print_int (first_two [9]);
      print_int (opt (Some (Some 42)));
      print_int (opt (Some None));
      print_int (opt None);
      print_int (chr 'q');
      print_int (chr 'Q');
      print_int (chr '!')
  |}
  in
  verify_stdout t;
  [%expect {|
    0
    16
    1009
    10
    6
    10
    20
    30
    40
    10
    24
    9
    42
    1
    2
    1
    2
    3
    |}]

let%expect_test "partial_match_diagnostic" =
  let t =
    test_compile ~name:"partial_match"
      ~code:
        {|
    let f x = match x with 0 -> 1 | 1 -> 2
  |}
  in
  verify_build_stdout t;
  [%expect {|
    Compiler exited with status 2
    File "partial_match.ml", line 2, characters 14-42:
    2 |     let f x = match x with 0 -> 1 | 1 -> 2
                      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    Warning 8 [partial-match]: this pattern-matching is not exhaustive.
    Here is an example of a case that is not matched:
    2
    Compiling module Partial_match to MLIR

    File "partial_match.ml", line 2, characters 14-42:
    2 |     let f x = match x with 0 -> 1 | 1 -> 2
                      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    Error: raising Match_failure is not supported yet
    |}]
