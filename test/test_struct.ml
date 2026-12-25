open! Core

let%expect_test "struct" =
  Janet.Vm.with_
  @@ fun vm ->
  let st =
    Janet.Struct.of_alist ~vm
      [(Keyword "a", Number 1.); (Keyword "b", Number 2.)]
  in
  print_s
    [%sexp
      ( List.map
          Janet.Value.[Keyword "a"; Keyword "missing"]
          ~f:(Janet.Struct.get st)
        : Janet.Value.t list )] ;
  print_s [%sexp (Janet.Struct.length st : int)] ;
  print_s
    [%sexp
      ( List.sort (Janet.Struct.to_alist st)
          ~compare:[%compare: Janet.Value.t * _]
        : (Janet.Value.t * Janet.Value.t) list )] ;
  [%expect {|
    (1 nil)
    2
    ((:a 1) (:b 2))
    |}]
