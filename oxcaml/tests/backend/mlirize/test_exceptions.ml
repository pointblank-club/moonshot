open Helpers

let%expect_test "exn_handlers" =
  let t =
    test_compile_and_run_stdlib ~name:"exn_handlers"
      ~code:
        {|
    exception Found of int
    exception Stop

    let rec search a i n =
      if i = n then -1
      else if a.(i) = 42 then raise (Found i)
      else search a (i + 1) n

    let find a = try search a 0 (Array.length a) with Found i -> i

    let nested x =
      try (try if x > 0 then raise Stop else x with Not_found -> 100)
      with Stop -> 200

    let guard x =
      try raise (Found x) with
      | Found n when n > 10 -> 1
      | Found _ -> 2
      | Stop -> 3

    let exit_test x = try if x = 0 then raise Exit else x with Exit -> 77

    let () =
      print_int (find [| 1; 2; 42; 4 |]); print_newline ();
      print_int (nested 1); print_newline ();
      print_int (nested (-3)); print_newline ();
      print_int (guard 20); print_newline ();
      print_int (guard 5); print_newline ();
      print_int (exit_test 0); print_newline ();
      print_int (try failwith "boom" with Failure _ -> 9); print_newline ()
  |}
  in
  verify_stdout t;
  [%expect {|
    2
    200
    -3
    1
    2
    77
    9
    |}]

let%expect_test "exn_runtime_checks" =
  let t =
    test_compile_and_run_stdlib ~name:"exn_runtime_checks"
      ~code:
        {|
    let safe_div x y = try x / y with Division_by_zero -> -7
    let safe_mod x y = try x mod y with Division_by_zero -> -8
    let get a i = try a.(i) with Invalid_argument s -> print_string s; -1

    let () =
      print_int (safe_div 10 0); print_newline ();
      print_int (safe_div (-7) 2); print_newline ();
      print_int (safe_mod 10 0); print_newline ();
      print_int (safe_mod (-7) 3); print_newline ();
      print_int (get [| 1; 2 |] 5); print_newline ();
      print_int (get [| 1; 2 |] (-1)); print_newline ()
  |}
  in
  verify_stdout t;
  [%expect
    {|
    -7
    -3
    -8
    -1
    index out of bounds-1
    index out of bounds-1
    |}]

let%expect_test "exn_kinds_under_gc" =
  let t =
    test_compile_and_run_stdlib ~name:"exn_kinds_under_gc"
      ~code:
        {|
    exception Pair of string * int
    exception Fl of float
    exception Quiet

    let rec loop n acc =
      if n = 0 then acc
      else
        let v =
          try
            if n mod 3 = 0 then raise (Pair ("x", n))
            else if n mod 3 = 1 then raise_notrace Quiet
            else raise (Fl 1.5)
          with
          | Pair (_, k) -> k
          | Quiet -> 1
          | Fl f -> if f > 1.0 then 2 else 0
        in
        let arr = [| v; v; v |] in
        loop (n - 1) (acc + arr.(1))

    let reraise x =
      try (try raise (Pair ("in", x)) with Quiet -> 0)
      with Pair (_, k) -> k + 1

    let () =
      print_int (loop 1000000 0); print_newline ();
      Gc.full_major ();
      print_int (reraise 41); print_newline ()
  |}
  in
  verify_stdout t;
  [%expect {|
    166667833333
    42
    |}]

let%expect_test "exn_uncaught" =
  let t =
    test_compile_and_run_stdlib ~name:"exn_uncaught"
      ~code:
        {|
    exception Boom of int
    let () = print_int 1; print_newline (); raise (Boom 3)
  |}
  in
  verify_stdout t;
  [%expect
    {|
    <run failed with exit code 2>
    Stdout:
    1
    Fatal error: exception Exn_uncaught.Boom(3)
    |}]
