open Helpers

let%expect_test "lazy_values" =
  let t =
    test_compile_and_run_stdlib ~name:"lazy_values"
      ~code:
        {|
    type 'a stream = Cons of 'a * 'a stream Lazy.t

    let rec from n = lazy (Cons (n, from (n + 1)))

    let rec take n s =
      if n = 0 then []
      else match s with lazy (Cons (x, rest)) -> x :: take (n - 1) rest

    let counted = lazy (print_endline "forcing"; 20)

    let constant = lazy 5

    let () =
      Printf.printf "%d %d\n" (Lazy.force counted) (Lazy.force counted + 1);
      Printf.printf "%b %d\n" (Lazy.is_val constant) (Lazy.force constant);
      List.iter (Printf.printf "%d ") (take 4 (from 3));
      print_newline ();
      let rec ones = lazy (Cons (1, twos)) and twos = lazy (Cons (2, ones)) in
      List.iter (Printf.printf "%d ") (take 5 ones);
      print_newline ();
      match Lazy.force (lazy (raise Exit)) with
      | _ -> ()
      | exception Exit -> print_endline "raised"
  |}
  in
  verify_stdout t;
  [%expect
    {|
    forcing
    20 21
    true 5
    3 4 5 6
    1 2 1 2 1
    raised
    |}]
