open! Core
open Janet

let%expect_test "tuple" =
  Vm.with_
  @@ fun vm ->
  let tuple = Tuple.of_list ~vm [Number 1.; Number 2.] in
  print_s [%sexp (Tuple.to_list tuple : Value.t list)] ;
  [%expect {| (1 2) |}] ;
  print_s [%sexp (Tuple.length tuple : int)] ;
  [%expect {| 2 |}] ;
  print_s [%sexp (Tuple.get tuple 2 : Value.t)] ;
  [%expect {| nil |}]
