open! Core
open Janet

let%expect_test "struct" =
  Vm.with_
  @@ fun vm ->
  let st =
    Struct.of_alist ~vm [(Keyword "a", Number 1.); (Keyword "b", Number 2.)]
  in
  print_s
    [%sexp
      ( List.map Value.[Keyword "a"; Keyword "missing"] ~f:(Struct.get st)
        : Value.t list )] ;
  [%expect {| (1 nil) |}] ;
  print_s [%sexp (Struct.length st : int)] ;
  [%expect {| 2 |}] ;
  print_s
    [%sexp
      ( List.sort (Struct.to_alist st) ~compare:[%compare: Value.t * _]
        : (Value.t * Value.t) list )] ;
  [%expect {| ((:a 1) (:b 2)) |}]
