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

let%expect_test "to_alist" =
  let@ vm = Janet.Vm.with_ in
  let table =
    Janet.Table.of_alist ~vm
      [(Keyword "a", Number 1.); (String "b", Number 2.); (Number 3., Nil)]
  in
  print_alist (Janet.Table.to_alist table) ;
  Janet.Table.put table ~key:(Keyword "a") ~data:Nil ;
  print_alist (Janet.Table.to_alist table) ;
  print_alist (Janet.Table.to_alist (Janet.Table.create ~vm ())) ;
  [%expect {|
    (("\"b\"" 2) (:a 1))
    (("\"b\"" 2))
    ()
    |}]

let%expect_test "to_alist leaves out the prototype's entries" =
  let@ _, env = with_env in
  ( match
      Janet.Value.view (eval env "(table/setproto @{:own 1} @{:inherited 2})")
    with
  | Table table ->
      print_alist (Janet.Table.to_alist table)
  | _ ->
      print_endline "not a table" ) ;
  [%expect {| ((:own 1)) |}]
