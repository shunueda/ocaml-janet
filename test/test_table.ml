open! Core
open Janet

let%expect_test "table" =
  Vm.with_
  @@ fun vm ->
  let table = Table.of_alist ~vm [(Keyword "a", Number 1.)] in
  Table.put table ~key:(Keyword "b") ~data:(Number 2.) ;
  print_s
    [%sexp
      ( List.map
          Value.[Keyword "a"; Keyword "b"; Keyword "missing"]
          ~f:(Table.get table)
        : Value.t list )] ;
  [%expect {| (1 2 nil) |}] ;
  print_s [%sexp (Table.length table : int)] ;
  [%expect {| 2 |}] ;
  print_s [%sexp (Table.length (Table.create ~capacity:8 ~vm ()) : int)] ;
  [%expect {| 0 |}]

let%expect_test "to_alist" =
  Vm.with_
  @@ fun vm ->
  let table =
    Table.of_alist ~vm
      [(Keyword "a", Number 1.); (String "b", Number 2.); (Number 3., Nil)]
  in
  print_s
    [%sexp
      ( List.sort (Table.to_alist table) ~compare:[%compare: Value.t * _]
        : (Value.t * Value.t) list )] ;
  [%expect {| (("\"b\"" 2) (:a 1)) |}] ;
  Table.put table ~key:(Keyword "a") ~data:Nil ;
  print_s [%sexp (Table.to_alist table : (Value.t * Value.t) list)] ;
  [%expect {| (("\"b\"" 2)) |}] ;
  print_s
    [%sexp (Table.to_alist (Table.create ~vm ()) : (Value.t * Value.t) list)] ;
  [%expect {| () |}]

let%expect_test "remove" =
  Vm.with_
  @@ fun vm ->
  let table =
    Table.of_alist ~vm [(Keyword "a", Number 1.); (Keyword "b", Number 2.)]
  in
  print_s [%sexp (Table.remove table (Keyword "a") : Value.t)] ;
  [%expect {| 1 |}] ;
  print_s [%sexp (Table.remove table (Keyword "a") : Value.t)] ;
  [%expect {| nil |}] ;
  print_s [%sexp (Table.to_alist table : (Value.t * Value.t) list)] ;
  [%expect {| ((:b 2)) |}] ;
  print_s [%sexp (Table.length table : int)] ;
  [%expect {| 1 |}]

let%expect_test "proto" =
  Vm.with_
  @@ fun vm ->
  let table = Table.of_alist ~vm [(Keyword "own", Number 1.)] in
  let print () =
    let proto = Option.map (Table.proto table) ~f:Table.to_alist in
    let inherited = Table.get table (Keyword "inherited") in
    print_s
      [%message (proto : (Value.t * Value.t) list option) (inherited : Value.t)]
  in
  print () ;
  [%expect {| ((proto ()) (inherited nil)) |}] ;
  Table.set_proto table
    (Some (Table.of_alist ~vm [(Keyword "inherited", Number 2.)])) ;
  print () ;
  [%expect {| ((proto (((:inherited 2)))) (inherited 2)) |}] ;
  print_s [%sexp (Table.remove table (Keyword "inherited") : Value.t)] ;
  [%expect {| nil |}] ;
  print () ;
  [%expect {| ((proto (((:inherited 2)))) (inherited 2)) |}] ;
  Table.set_proto table None ;
  print () ;
  [%expect {| ((proto ()) (inherited nil)) |}]
