open! Core
open! Import

let%expect_test "table" =
  let@ vm = Janet.Vm.with_ in
  let table = Janet.Table.of_alist ~vm [(Keyword "a", Number 1.)] in
  Janet.Table.put table ~key:(Keyword "b") ~data:(Number 2.) ;
  print_s
    [%sexp
      ( List.map
          Janet.Value.[Keyword "a"; Keyword "b"; Keyword "missing"]
          ~f:(Janet.Table.get table)
        : Janet.Value.t list )] ;
  print_s [%sexp (Janet.Table.length table : int)] ;
  print_s
    [%sexp (Janet.Table.length (Janet.Table.create ~capacity:8 ~vm ()) : int)] ;
  [%expect {|
    (1 2 nil)
    2
    0
    |}]
