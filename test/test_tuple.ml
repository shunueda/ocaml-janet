open! Core

let%expect_test "tuple" =
  Janet.Vm.with_
  @@ fun vm ->
  let tuple = Janet.Tuple.of_list ~vm [Number 1.; Number 2.] in
  print_s [%sexp (Janet.Tuple.to_list tuple : Janet.Value.t list)] ;
  print_s [%sexp (Janet.Tuple.length tuple : int)] ;
  print_s [%sexp (Janet.Tuple.get tuple 2 : Janet.Value.t)] ;
  [%expect {|
    (1 2)
    2
    nil
    |}]
