open Helpers

let%expect_test "stdlib_functors" =
  let t =
    test_compile_and_run_stdlib ~name:"stdlib_functors"
      ~code:
        {|
    module IntMap = Map.Make (Int)
    module Names = Set.Make (String)
    module Table = Hashtbl.Make (struct
      type t = int
      let equal (a : int) b = a = b
      let hash (x : int) = x land max_int
    end)

    let () =
      let m =
        List.fold_left (fun m i -> IntMap.add i (i * i) m) IntMap.empty
          [3; 1; 2]
      in
      IntMap.iter (fun k v -> Printf.printf "%d:%d " k v) m;
      print_newline ();
      print_endline
        (String.concat "," (Names.elements (Names.of_list ["b"; "a"; "b"])));
      let t = Table.create 8 in
      Table.replace t 7 "seven";
      print_endline (Table.find t 7)
  |}
  in
  verify_stdout t;
  [%expect {|
    1:1 2:4 3:9
    a,b
    seven
    |}]

let%expect_test "local_functors" =
  let t =
    test_compile_and_run_stdlib ~name:"local_functors"
      ~code:
        {|
    module type Show = sig
      type t
      val show : t -> string
    end

    module Pair (A : Show) (B : Show) = struct
      type t = A.t * B.t
      exception Bad of string
      let count = ref 0
      let show (a, b) =
        incr count;
        "(" ^ A.show a ^ ", " ^ B.show b ^ ")"
    end

    module Int_show = struct
      let unused = 0
      type t = int
      external id : int -> int = "%identity"
      let show = string_of_int
    end

    module P = Pair (Int_show) (struct type t = string let show s = s end)
    module Q = Pair (Int_show) (Int_show)

    module Constrained : Show with type t = int = struct
      let helper x = x + 1
      type t = int
      let show x = string_of_int (helper x)
    end

    module Extended = struct
      include Pair (Constrained) (Constrained)
      let twice x = show (x, x)
    end

    let () =
      print_endline (P.show (1, "one"));
      print_endline (Q.show (2, 3));
      print_endline (Extended.twice 4);
      Printf.printf "%d %d\n" !P.count !Q.count;
      (try raise (P.Bad "p") with
       | Q.Bad _ -> print_endline "wrong exception"
       | P.Bad s -> print_endline ("caught " ^ s));
      print_endline (Printexc.to_string (P.Bad "name"))
  |}
  in
  verify_stdout t;
  [%expect
    {|
    (1, one)
    (2, 3)
    (5, 5)
    1 1
    caught p
    Local_functors.Pair(A)(B).Bad("name")
    |}]

let%expect_test "primitive_component" =
  let t =
    test_compile_and_run_stdlib ~name:"primitive_component"
      ~code:
        {|
    module Apply (X : sig val combine : int -> int -> int end) = struct
      let fold l = List.fold_left X.combine 0 l
    end

    module Sum = Apply (struct
      external combine : int -> int -> int = "%addint"
    end)

    let () = print_int (Sum.fold [1; 2; 3; 4]); print_newline ()
  |}
  in
  verify_stdout t;
  [%expect {| 10 |}]

let%expect_test "let_module" =
  let t =
    test_compile_and_run_stdlib ~name:"let_module"
      ~code:
        {|
    let scaled factor values =
      let module Scale = struct
        let apply x = x * factor
      end in
      let module S = Set.Make (Int) in
      S.elements (S.of_list (List.map Scale.apply values))

    let () =
      List.iter (Printf.printf "%d ") (scaled 3 [2; 1; 2]);
      print_newline ()
  |}
  in
  verify_stdout t;
  [%expect {| 3 6 |}]

let%expect_test "first_class_module_diagnostic" =
  let t =
    test_compile ~name:"first_class_module"
      ~code:
        {|
    module type S = sig end
    let f (m : (module S)) = let module M = (val m) in ()
  |}
  in
  verify_build_stdout t;
  [%expect
    {|
    Compiler exited with status 2
    Compiling module First_class_module to MLIR
    File "first_class_module.ml", line 3, characters 44-51:
    3 |     let f (m : (module S)) = let module M = (val m) in ()
                                                    ^^^^^^^
    Error: first-class modules are not supported
    |}]
