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

let%expect_test "remove" =
  let@ vm = Janet.Vm.with_ in
  let table =
    Janet.Table.of_alist ~vm [(Keyword "a", Number 1.); (Keyword "b", Number 2.)]
  in
  print_value (Janet.Table.remove table (Keyword "a")) ;
  print_value (Janet.Table.remove table (Keyword "a")) ;
  print_alist (Janet.Table.to_alist table) ;
  print_s [%sexp (Janet.Table.length table : int)] ;
  [%expect {|
    1
    nil
    ((:b 2))
    1
    |}]

let%expect_test "proto" =
  let@ vm = Janet.Vm.with_ in
  let table = Janet.Table.of_alist ~vm [(Keyword "own", Number 1.)] in
  let print_proto () =
    print_s
      [%sexp
        ( Option.map (Janet.Table.proto table) ~f:Janet.Table.to_alist
          : (Janet.Value.t * Janet.Value.t) list option )]
  in
  let print_inherited () =
    print_value (Janet.Table.get table (Keyword "inherited"))
  in
  print_proto () ;
  print_inherited () ;
  Janet.Table.set_proto table
    (Some (Janet.Table.of_alist ~vm [(Keyword "inherited", Number 2.)])) ;
  print_proto () ;
  print_inherited () ;
  print_value (Janet.Table.remove table (Keyword "inherited")) ;
  print_inherited () ;
  Janet.Table.set_proto table None ;
  print_proto () ;
  print_inherited () ;
  [%expect
    {|
    ()
    nil
    (((:inherited 2)))
    2
    nil
    2
    ()
    nil
    |}]
