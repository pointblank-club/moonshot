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

let%expect_test "gc_large_array_literal" =
  let t =
    test_compile_and_run_stdlib ~name:"gc_large_array_literal"
      ~code:
        {|
    let () = Gc.set { (Gc.get ()) with minor_heap_size = 4096 }

    let rows = [|
      [| 0.; 0.5 |]; [| 1.; 1.5 |]; [| 2.; 2.5 |]; [| 3.; 3.5 |];
      [| 4.; 4.5 |]; [| 5.; 5.5 |]; [| 6.; 6.5 |]; [| 7.; 7.5 |];
      [| 8.; 8.5 |]; [| 9.; 9.5 |]; [| 10.; 10.5 |]; [| 11.; 11.5 |];
      [| 12.; 12.5 |]; [| 13.; 13.5 |]; [| 14.; 14.5 |]; [| 15.; 15.5 |];
      [| 16.; 16.5 |]; [| 17.; 17.5 |]; [| 18.; 18.5 |]; [| 19.; 19.5 |];
      [| 20.; 20.5 |]; [| 21.; 21.5 |]; [| 22.; 22.5 |]; [| 23.; 23.5 |];
      [| 24.; 24.5 |]; [| 25.; 25.5 |]; [| 26.; 26.5 |]; [| 27.; 27.5 |];
      [| 28.; 28.5 |]; [| 29.; 29.5 |]; [| 30.; 30.5 |]; [| 31.; 31.5 |];
      [| 32.; 32.5 |]; [| 33.; 33.5 |]; [| 34.; 34.5 |]; [| 35.; 35.5 |];
      [| 36.; 36.5 |]; [| 37.; 37.5 |]; [| 38.; 38.5 |]; [| 39.; 39.5 |];
      [| 40.; 40.5 |]; [| 41.; 41.5 |]; [| 42.; 42.5 |]; [| 43.; 43.5 |];
      [| 44.; 44.5 |]; [| 45.; 45.5 |]; [| 46.; 46.5 |]; [| 47.; 47.5 |];
      [| 48.; 48.5 |]; [| 49.; 49.5 |]; [| 50.; 50.5 |]; [| 51.; 51.5 |];
      [| 52.; 52.5 |]; [| 53.; 53.5 |]; [| 54.; 54.5 |]; [| 55.; 55.5 |];
      [| 56.; 56.5 |]; [| 57.; 57.5 |]; [| 58.; 58.5 |]; [| 59.; 59.5 |];
      [| 60.; 60.5 |]; [| 61.; 61.5 |]; [| 62.; 62.5 |]; [| 63.; 63.5 |];
      [| 64.; 64.5 |]; [| 65.; 65.5 |]; [| 66.; 66.5 |]; [| 67.; 67.5 |];
      [| 68.; 68.5 |]; [| 69.; 69.5 |]; [| 70.; 70.5 |]; [| 71.; 71.5 |];
      [| 72.; 72.5 |]; [| 73.; 73.5 |]; [| 74.; 74.5 |]; [| 75.; 75.5 |];
      [| 76.; 76.5 |]; [| 77.; 77.5 |]; [| 78.; 78.5 |]; [| 79.; 79.5 |];
      [| 80.; 80.5 |]; [| 81.; 81.5 |]; [| 82.; 82.5 |]; [| 83.; 83.5 |];
      [| 84.; 84.5 |]; [| 85.; 85.5 |]; [| 86.; 86.5 |]; [| 87.; 87.5 |];
      [| 88.; 88.5 |]; [| 89.; 89.5 |]; [| 90.; 90.5 |]; [| 91.; 91.5 |];
      [| 92.; 92.5 |]; [| 93.; 93.5 |]; [| 94.; 94.5 |]; [| 95.; 95.5 |];
      [| 96.; 96.5 |]; [| 97.; 97.5 |]; [| 98.; 98.5 |]; [| 99.; 99.5 |];
      [| 100.; 100.5 |]; [| 101.; 101.5 |]; [| 102.; 102.5 |];
      [| 103.; 103.5 |]; [| 104.; 104.5 |]; [| 105.; 105.5 |];
      [| 106.; 106.5 |]; [| 107.; 107.5 |]; [| 108.; 108.5 |];
      [| 109.; 109.5 |]; [| 110.; 110.5 |]; [| 111.; 111.5 |];
      [| 112.; 112.5 |]; [| 113.; 113.5 |]; [| 114.; 114.5 |];
      [| 115.; 115.5 |]; [| 116.; 116.5 |]; [| 117.; 117.5 |];
      [| 118.; 118.5 |]; [| 119.; 119.5 |]; [| 120.; 120.5 |];
      [| 121.; 121.5 |]; [| 122.; 122.5 |]; [| 123.; 123.5 |];
      [| 124.; 124.5 |]; [| 125.; 125.5 |]; [| 126.; 126.5 |];
      [| 127.; 127.5 |]; [| 128.; 128.5 |]; [| 129.; 129.5 |];
      [| 130.; 130.5 |]; [| 131.; 131.5 |]; [| 132.; 132.5 |];
      [| 133.; 133.5 |]; [| 134.; 134.5 |]; [| 135.; 135.5 |];
      [| 136.; 136.5 |]; [| 137.; 137.5 |]; [| 138.; 138.5 |];
      [| 139.; 139.5 |]; [| 140.; 140.5 |]; [| 141.; 141.5 |];
      [| 142.; 142.5 |]; [| 143.; 143.5 |]; [| 144.; 144.5 |];
      [| 145.; 145.5 |]; [| 146.; 146.5 |]; [| 147.; 147.5 |];
      [| 148.; 148.5 |]; [| 149.; 149.5 |]; [| 150.; 150.5 |];
      [| 151.; 151.5 |]; [| 152.; 152.5 |]; [| 153.; 153.5 |];
      [| 154.; 154.5 |]; [| 155.; 155.5 |]; [| 156.; 156.5 |];
      [| 157.; 157.5 |]; [| 158.; 158.5 |]; [| 159.; 159.5 |];
      [| 160.; 160.5 |]; [| 161.; 161.5 |]; [| 162.; 162.5 |];
      [| 163.; 163.5 |]; [| 164.; 164.5 |]; [| 165.; 165.5 |];
      [| 166.; 166.5 |]; [| 167.; 167.5 |]; [| 168.; 168.5 |];
      [| 169.; 169.5 |]; [| 170.; 170.5 |]; [| 171.; 171.5 |];
      [| 172.; 172.5 |]; [| 173.; 173.5 |]; [| 174.; 174.5 |];
      [| 175.; 175.5 |]; [| 176.; 176.5 |]; [| 177.; 177.5 |];
      [| 178.; 178.5 |]; [| 179.; 179.5 |]; [| 180.; 180.5 |];
      [| 181.; 181.5 |]; [| 182.; 182.5 |]; [| 183.; 183.5 |];
      [| 184.; 184.5 |]; [| 185.; 185.5 |]; [| 186.; 186.5 |];
      [| 187.; 187.5 |]; [| 188.; 188.5 |]; [| 189.; 189.5 |];
      [| 190.; 190.5 |]; [| 191.; 191.5 |]; [| 192.; 192.5 |];
      [| 193.; 193.5 |]; [| 194.; 194.5 |]; [| 195.; 195.5 |];
      [| 196.; 196.5 |]; [| 197.; 197.5 |]; [| 198.; 198.5 |];
      [| 199.; 199.5 |]; [| 200.; 200.5 |]; [| 201.; 201.5 |];
      [| 202.; 202.5 |]; [| 203.; 203.5 |]; [| 204.; 204.5 |];
      [| 205.; 205.5 |]; [| 206.; 206.5 |]; [| 207.; 207.5 |];
      [| 208.; 208.5 |]; [| 209.; 209.5 |]; [| 210.; 210.5 |];
      [| 211.; 211.5 |]; [| 212.; 212.5 |]; [| 213.; 213.5 |];
      [| 214.; 214.5 |]; [| 215.; 215.5 |]; [| 216.; 216.5 |];
      [| 217.; 217.5 |]; [| 218.; 218.5 |]; [| 219.; 219.5 |];
      [| 220.; 220.5 |]; [| 221.; 221.5 |]; [| 222.; 222.5 |];
      [| 223.; 223.5 |]; [| 224.; 224.5 |]; [| 225.; 225.5 |];
      [| 226.; 226.5 |]; [| 227.; 227.5 |]; [| 228.; 228.5 |];
      [| 229.; 229.5 |]; [| 230.; 230.5 |]; [| 231.; 231.5 |];
      [| 232.; 232.5 |]; [| 233.; 233.5 |]; [| 234.; 234.5 |];
      [| 235.; 235.5 |]; [| 236.; 236.5 |]; [| 237.; 237.5 |];
      [| 238.; 238.5 |]; [| 239.; 239.5 |]; [| 240.; 240.5 |];
      [| 241.; 241.5 |]; [| 242.; 242.5 |]; [| 243.; 243.5 |];
      [| 244.; 244.5 |]; [| 245.; 245.5 |]; [| 246.; 246.5 |];
      [| 247.; 247.5 |]; [| 248.; 248.5 |]; [| 249.; 249.5 |];
      [| 250.; 250.5 |]; [| 251.; 251.5 |]; [| 252.; 252.5 |];
      [| 253.; 253.5 |]; [| 254.; 254.5 |]; [| 255.; 255.5 |];
      [| 256.; 256.5 |]; [| 257.; 257.5 |]; [| 258.; 258.5 |];
      [| 259.; 259.5 |]; [| 260.; 260.5 |]; [| 261.; 261.5 |];
      [| 262.; 262.5 |]; [| 263.; 263.5 |]; [| 264.; 264.5 |];
      [| 265.; 265.5 |]; [| 266.; 266.5 |]; [| 267.; 267.5 |];
      [| 268.; 268.5 |]; [| 269.; 269.5 |]; [| 270.; 270.5 |];
      [| 271.; 271.5 |]; [| 272.; 272.5 |]; [| 273.; 273.5 |];
      [| 274.; 274.5 |]; [| 275.; 275.5 |]; [| 276.; 276.5 |];
      [| 277.; 277.5 |]; [| 278.; 278.5 |]; [| 279.; 279.5 |];
      [| 280.; 280.5 |]; [| 281.; 281.5 |]; [| 282.; 282.5 |];
      [| 283.; 283.5 |]; [| 284.; 284.5 |]; [| 285.; 285.5 |];
      [| 286.; 286.5 |]; [| 287.; 287.5 |]; [| 288.; 288.5 |];
      [| 289.; 289.5 |]; [| 290.; 290.5 |]; [| 291.; 291.5 |];
      [| 292.; 292.5 |]; [| 293.; 293.5 |]; [| 294.; 294.5 |];
      [| 295.; 295.5 |]; [| 296.; 296.5 |]; [| 297.; 297.5 |];
      [| 298.; 298.5 |]; [| 299.; 299.5 |];
    |]

    let () =
      Gc.full_major ();
      let sum = Array.fold_left (fun a r -> a +. r.(0) +. r.(1)) 0. rows in
      Printf.printf "%d %.1f\n" (Array.length rows) sum
  |}
  in
  verify_stdout t;
  [%expect {| 300 89850.0 |}]
