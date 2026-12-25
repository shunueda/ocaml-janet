open! Core
open! Expect_test_helpers_core

let%expect_test "push, get, length" =
  Janet.Vm.with_
  @@ fun vm ->
  let array = Janet.Array.create ~vm () in
  Janet.Array.push array (Number 1.) ;
  print_s [%sexp (Janet.Array.length array : int)] ;
  print_s
    [%sexp
      (List.map [0; 1; -1] ~f:(Janet.Array.get array) : Janet.Value.t list)] ;
  [%expect {|
    1
    (1 nil nil)
    |}]

let%expect_test "set" =
  Janet.Vm.with_
  @@ fun vm ->
  let array = Janet.Array.of_list ~vm [Number 1.; Number 2.] in
  Janet.Array.set array 3 (Number 4.) ;
  print_s [%sexp (Janet.Array.to_list array : Janet.Value.t list)] ;
  show_raise (fun () -> Janet.Array.set array (-1) Nil) ;
  [%expect
    {|
    (1 2 nil 4)
    (raised (
      "Janet__Vm.Panic(\"expected integer key for array in range [0, 2147483646), got -1\")"))
    |}]

let%expect_test "pop" =
  Janet.Vm.with_
  @@ fun vm ->
  let array = Janet.Array.of_list ~vm [Number 1.; Number 2.] in
  print_s [%sexp (Janet.Array.pop array : Janet.Value.t)] ;
  print_s [%sexp (Janet.Array.to_list array : Janet.Value.t list)] ;
  print_s [%sexp (Janet.Array.pop array : Janet.Value.t)] ;
  print_s [%sexp (Janet.Array.pop array : Janet.Value.t)] ;
  [%expect {|
    2
    (1)
    1
    nil
    |}]
