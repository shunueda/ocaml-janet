open! Core
open! Import

let%expect_test "tuple" =
  let@ vm = Janet.Vm.with_ in
  let tuple = Janet.Tuple.of_list ~vm [Number 1.; Number 2.] in
  print_s [%sexp (Janet.Tuple.to_list tuple : Janet.Value.t list)] ;
  print_s [%sexp (Janet.Tuple.length tuple : int)] ;
  print_value (Janet.Tuple.get tuple 2) ;
  [%expect {|
    (1 2)
    2
    nil
    |}]
