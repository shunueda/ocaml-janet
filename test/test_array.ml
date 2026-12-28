open! Core
open! Expect_test_helpers_core
open Janet

let%expect_test "push, get, length" =
  Vm.with_
  @@ fun vm ->
  let array = Array.create ~vm () in
  Array.push array (Number 1.) ;
  print_s [%sexp (Array.length array : int)] ;
  [%expect {| 1 |}] ;
  print_s [%sexp (List.map [0; 1; -1] ~f:(Array.get array) : Value.t list)] ;
  [%expect {| (1 nil nil) |}]

let%expect_test "set" =
  Vm.with_
  @@ fun vm ->
  let array = Array.of_list ~vm [Number 1.; Number 2.] in
  Array.set array 3 (Number 4.) ;
  print_s [%sexp (Array.to_list array : Value.t list)] ;
  [%expect {| (1 2 nil 4) |}] ;
  show_raise (fun () -> Array.set array (-1) Nil) ;
  [%expect
    {|
    (raised (
      "Janet__Vm.Panic(\"expected integer key for array in range [0, 2147483646), got -1\")"))
    |}]

let%expect_test "pop" =
  Vm.with_
  @@ fun vm ->
  let array = Array.of_list ~vm [Number 1.; Number 2.] in
  print_s [%sexp (Array.pop array : Value.t)] ;
  [%expect {| 2 |}] ;
  print_s [%sexp (Array.to_list array : Value.t list)] ;
  [%expect {| (1) |}] ;
  print_s [%sexp (Array.pop array : Value.t)] ;
  [%expect {| 1 |}] ;
  print_s [%sexp (Array.pop array : Value.t)] ;
  [%expect {| nil |}]
