open! Core
open! Import

let%expect_test "struct" =
  let@ vm = Janet.Vm.with_ in
  let st = Janet.Struct.of_alist ~vm [(Keyword "a", Number 1.)] in
  print_s
    [%sexp
      ( List.map
          Janet.Value.[Keyword "a"; Keyword "missing"]
          ~f:(Janet.Struct.get st)
        : Janet.Value.t list )] ;
  print_s [%sexp (Janet.Struct.length st : int)] ;
  [%expect {|
    (1 nil)
    1
    |}]

let%expect_test "to_alist" =
  let@ vm = Janet.Vm.with_ in
  print_alist
    (Janet.Struct.to_alist
       (Janet.Struct.of_alist ~vm
          [(Keyword "a", Number 1.); (String "b", Number 2.)] ) ) ;
  print_alist (Janet.Struct.to_alist (Janet.Struct.of_alist ~vm [])) ;
  [%expect {|
    (("\"b\"" 2) (:a 1))
    ()
    |}]
