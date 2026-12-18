open Helpers

let%expect_test "gc_minor_survivors" =
  let t =
    test_compile_and_run_stdlib ~name:"gc_minor_survivors"
      ~code:
        {|
    type cell = { mutable v : int; mutable s : string; mutable f : float }

    let rec build n keep =
      if n = 0 then keep
      else begin
        let c = { v = n; s = "abc"; f = 1.5 } in
        let junk = [| n; n; n; n |] in
        if n mod 1000 = 0 then keep.(n / 1000 mod 10) <- c;
        c.f <- c.f +. (if junk.(2) > 0 then 2.0 else 1.0);
        build (n - 1) keep
      end

    let () =
      let keep = Array.make 10 { v = 0; s = ""; f = 0.0 } in
      let keep = build 2000000 keep in
      Gc.full_major ();
      for i = 0 to 9 do
        print_int keep.(i).v; print_string " ";
        print_string keep.(i).s; print_string " ";
        print_float keep.(i).f; print_newline ()
      done
  |}
  in
  verify_stdout t;
  [%expect
    {|
    10000 abc 3.5
    1000 abc 3.5
    2000 abc 3.5
    3000 abc 3.5
    4000 abc 3.5
    5000 abc 3.5
    6000 abc 3.5
    7000 abc 3.5
    8000 abc 3.5
    9000 abc 3.5
    |}]

let%expect_test "gc_major_and_compact" =
  let t =
    test_compile_and_run_stdlib ~name:"gc_major_and_compact"
      ~code:
        {|
    let big = Array.make 100000 0

    let rec sum a i acc =
      if i = Array.length a then acc else sum a (i + 1) (acc + a.(i))

    let () =
      for i = 0 to Array.length big - 1 do big.(i) <- i done;
      Gc.compact ();
      print_int (sum big 0 0); print_newline ();
      let fa = Array.make 300 0.5 in
      Gc.minor ();
      fa.(299) <- fa.(1) +. 2.0;
      print_float fa.(299); print_newline ();
      let r = ref "start" in
      for i = 0 to 100000 do
        if i mod 50000 = 0 then (r := string_of_int i; Gc.minor ())
      done;
      print_string !r; print_newline ()
  |}
  in
  verify_stdout t;
  [%expect {|
    4999950000
    2.5
    100000
    |}]

let%expect_test "gc_deep_tail_recursion" =
  let t =
    test_compile_and_run_stdlib ~name:"gc_deep_tail_recursion"
      ~code:
        {|
    let rec count n acc =
      if n = 0 then acc
      else
        let pair = [| n; acc |] in
        count (n - 1) (pair.(1) + 1)

    let () = print_int (count 10_000_000 0); print_newline ()
  |}
  in
  verify_stdout t;
  [%expect {| 10000000 |}]
