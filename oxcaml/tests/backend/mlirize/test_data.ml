open Helpers

let%expect_test "data_ir" =
  let t =
    test_compile ~name:"data_ir"
      ~code:
        {|
    type r = { x : float; y : float }
    type v = Leaf | Node of { left : v; value : int; right : v }

    let pair = (1, "one")
    let point = { x = 1.0; y = 2.0 }
    let tree = Node { left = Leaf; value = 3; right = Leaf }
    let poly = `Tag 5
    let chars = ['a'; 'b']
  |}
  in
  verify_mlir t;
  [%expect
    {|
    ocaml.module @Data_ir {
      ocaml.module_block "camlData_ir"(5), "camlData_ir__mlir_private"(0) loc(#loc)
      ocaml.entry {
        %0 = ocaml.constant 1 : !ocaml.int loc(#loc1)
        %1 = ocaml.constant "one" : !ocaml.string loc(#loc2)
        %2 = ocaml.alloc_block 0(%0, %1) : (!ocaml.int, !ocaml.string) -> !ocaml.value loc(#loc3)
        %3 = ocaml.global "camlData_ir" : !ocaml.value loc(#loc4)
        %4 = ocaml.block_set %3[0] = %2 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc4)
        %5 = ocaml.constant 1.000000e+00 : f64 : !ocaml.float loc(#loc5)
        %6 = ocaml.constant 2.000000e+00 : f64 : !ocaml.float loc(#loc6)
        %7 = ocaml.alloc_float_array(%5, %6) : (!ocaml.float, !ocaml.float) -> !ocaml.float_array loc(#loc7)
        %8 = ocaml.global "camlData_ir" : !ocaml.value loc(#loc8)
        %9 = ocaml.block_set %8[1] = %7 {initialize} : !ocaml.value, !ocaml.float_array -> !ocaml.unit loc(#loc8)
        %10 = ocaml.constant 0 : !ocaml.int loc(#loc9)
        %11 = ocaml.coerce %10 : !ocaml.int -> !ocaml.value loc(#loc9)
        %12 = ocaml.constant 3 : !ocaml.int loc(#loc10)
        %13 = ocaml.constant 0 : !ocaml.int loc(#loc11)
        %14 = ocaml.coerce %13 : !ocaml.int -> !ocaml.value loc(#loc11)
        %15 = ocaml.alloc_block 0(%11, %12, %14) : (!ocaml.value, !ocaml.int, !ocaml.value) -> !ocaml.value loc(#loc12)
        %16 = ocaml.global "camlData_ir" : !ocaml.value loc(#loc13)
        %17 = ocaml.block_set %16[2] = %15 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc13)
        %18 = ocaml.constant 4198970 : !ocaml.int loc(#loc14)
        %19 = ocaml.constant 5 : !ocaml.int loc(#loc15)
        %20 = ocaml.alloc_block 0(%18, %19) : (!ocaml.int, !ocaml.int) -> !ocaml.value loc(#loc14)
        %21 = ocaml.global "camlData_ir" : !ocaml.value loc(#loc16)
        %22 = ocaml.block_set %21[3] = %20 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc16)
        %23 = ocaml.constant 97 : !ocaml.int loc(#loc17)
        %24 = ocaml.constant 98 : !ocaml.int loc(#loc18)
        %25 = ocaml.constant 0 : !ocaml.int loc(#loc19)
        %26 = ocaml.coerce %25 : !ocaml.int -> !ocaml.value loc(#loc19)
        %27 = ocaml.alloc_block 0(%24, %26) : (!ocaml.int, !ocaml.value) -> !ocaml.value loc(#loc18)
        %28 = ocaml.alloc_block 0(%23, %27) : (!ocaml.int, !ocaml.value) -> !ocaml.value loc(#loc20)
        %29 = ocaml.global "camlData_ir" : !ocaml.value loc(#loc21)
        %30 = ocaml.block_set %29[4] = %28 {initialize} : !ocaml.value, !ocaml.value -> !ocaml.unit loc(#loc21)
      } loc(#loc)
    } loc(#loc)
    #loc = loc(unknown)
    #loc1 = loc("data_ir.ml":5:17)
    #loc2 = loc("data_ir.ml":5:20)
    #loc3 = loc("data_ir.ml":5:16)
    #loc4 = loc("data_ir.ml":5:5)
    #loc5 = loc("data_ir.ml":6:23)
    #loc6 = loc("data_ir.ml":6:32)
    #loc7 = loc("data_ir.ml":6:17)
    #loc8 = loc("data_ir.ml":6:5)
    #loc9 = loc("data_ir.ml":7:30)
    #loc10 = loc("data_ir.ml":7:44)
    #loc11 = loc("data_ir.ml":7:55)
    #loc12 = loc("data_ir.ml":7:21)
    #loc13 = loc("data_ir.ml":7:5)
    #loc14 = loc("data_ir.ml":8:16)
    #loc15 = loc("data_ir.ml":8:21)
    #loc16 = loc("data_ir.ml":8:5)
    #loc17 = loc("data_ir.ml":9:18)
    #loc18 = loc("data_ir.ml":9:23)
    #loc19 = loc("data_ir.ml":9:26)
    #loc20 = loc("data_ir.ml":9:17)
    #loc21 = loc("data_ir.ml":9:5)
    |}]

let%expect_test "data_execution" =
  let t =
    test_compile_and_run ~name:"data_execution"
      ~code:
        {|
    external ( + ) : int -> int -> int = "%addint"
    external ( +. ) : float -> float -> float = "%addfloat"
    external fst : 'a * 'b -> 'a = "%field0"
    external snd : 'a * 'b -> 'b = "%field1"
    external code : char -> int = "%identity"
    external print_int : int -> unit = "print_int"
    external print_float : float -> unit = "print_float"

    type r = { x : float; mutable y : float }
    type v = Leaf | Node of { left : v; value : int; mutable right : v }

    let rec total t =
      match t with
      | Leaf -> 0
      | Node { left; value; right } -> total left + value + total right

    let swap (a, b) = (b, a)

    let tag v = match v with `A -> 1 | `B n -> n | `C (a, b) -> a + b

    let () =
      let p = swap (1, 2) in
      print_int (fst p);
      print_int (snd p);
      let r = { x = 1.5; y = 2.0 } in
      r.y <- r.y +. 1.0;
      print_float (r.x +. r.y);
      let t = Node { left = Node { left = Leaf; value = 1; right = Leaf };
                     value = 2; right = Leaf } in
      (match t with
       | Node n -> n.right <- Node { left = Leaf; value = 4; right = Leaf }
       | Leaf -> ());
      print_int (total t);
      print_int (tag `A + tag (`B 10) + tag (`C (100, 1000)));
      print_int (code 'A');
      let (a, (b, c)) = (1, (2, 3)) in
      print_int (a + b + c)
  |}
  in
  verify_stdout t;
  [%expect {|
    2
    1
    4.5
    7
    1111
    65
    6
    |}]

let%expect_test "tail_mod_cons constructor argument order" =
  let t =
    test_compile_and_run_stdlib ~name:"data_tmc_order"
      ~code:
        {|
    let[@tail_mod_cons] rec map n f = function
      | [] -> []
      | x :: xs ->
        (print_string "hd "; print_int n; print_newline (); f x)
        :: (print_string "tl "; print_int n; print_newline ();
            map (n + 1) f xs)
    let () = ignore (map 0 succ [1; 2])
    |}
  in
  verify_stdout t;
  [%expect {|
    hd 0
    tl 0
    hd 1
    tl 1
    |}]
