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

let%expect_test "gc_rbp_across_native_calls" =
  let t =
    test_compile_and_run_stdlib ~name:"gc_rbp_across_native_calls"
      ~code:
        {|
    let rec run n acc =
      let a = Array.map (fun x -> x + n) [| 1; 2; 3 |] in
      if n > 1 then run (n - 1) (acc + a.(0)) else acc + a.(2)

    let () = print_int (run 100000 0); print_newline ()
  |}
  in
  verify_stdout t;
  [%expect {| 5000150002 |}]

let%expect_test "gc_pointer_in_call_result_across_allocation" =
  let t =
    test_compile_and_run_stdlib ~name:"gc_pointer_in_call_result"
      ~code:
        {|
    let () = Gc.set { (Gc.get ()) with minor_heap_size = 4096 }

    type term = Var of int | Term of string * term list

    let rec subst s = function
      | Term (f, l) -> Term (f, List.map (subst s) l)
      | Var n as t -> (try List.assoc n s with Not_found -> t)

    let compose s1 s2 = List.map (fun (v, t) -> (v, subst s1 t)) s2 @ s1

    let rec size = function
      | Var _ -> 1
      | Term (_, l) -> List.fold_left (fun a t -> a + size t) 1 l

    let () =
      let s = ref [] in
      for i = 1 to 3000 do
        s := compose [ (i, Term ("f", [ Var (i + 1); Term ("c", []) ])) ]
               (List.filteri (fun k _ -> k < 20) !s)
      done;
      print_int (List.fold_left (fun a (v, t) -> a + v + size t) 0 !s);
      print_newline ()
  |}
  in
  verify_stdout t;
  [%expect {| 122853 |}]

let%expect_test "gc_adjacent_fields_across_allocation" =
  let t =
    test_compile_and_run_stdlib ~name:"gc_adjacent_fields"
      ~code:
        {|
    let () = Gc.set { (Gc.get ()) with minor_heap_size = 4096 }

    type r = { a : int list; b : int list; c : int }

    let rebuild r = { a = r.a; b = r.b; c = r.c + 1 }
    let rebuild = Sys.opaque_identity rebuild

    let () =
      let bad = ref 0 in
      for i = 1 to 300000 do
        let r = rebuild { a = [ i ]; b = [ -i ]; c = i } in
        if List.hd r.a + List.hd r.b <> 0 || r.c <> i + 1 then incr bad
      done;
      print_int !bad; print_newline ()
  |}
  in
  verify_stdout t;
  [%expect {| 0 |}]

let%expect_test "gc_finaliser_runs_at_allocation" =
  let t =
    test_compile_and_run_stdlib ~name:"gc_finaliser_at_allocation"
      ~code:
        {|
    let pending = ref true
    let z = ref (0, 0)

    let () =
      Gc.finalise (fun _ -> pending := false) (Sys.opaque_identity (ref 0));
      let x = ref 0 in
      while !pending && !x < 100_000_000 do
        z := (!x, !x); incr x
      done;
      print_endline (if !pending then "never finalised" else "finalised")
  |}
  in
  verify_stdout t;
  [%expect {| finalised |}]

let%expect_test "gc_empty_array_is_static" =
  let t =
    test_compile_and_run_stdlib ~name:"gc_empty_array_is_static"
      ~code:
        {|
    let make n = if n = 0 then [||] else Array.make n n

    let () =
      let total = ref 0 in
      for j = 1 to 1000 do
        let l = List.init 50 (fun i -> make (i mod 3)) in
        Gc.minor ();
        total := List.fold_left (fun a r -> a + Array.length r) !total l
      done;
      print_int !total; print_newline ()
  |}
  in
  verify_stdout t;
  [%expect {| 49000 |}]
