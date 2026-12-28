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
  [%expect {| 2 |}]

let%expect_test "to_alist" =
  Vm.with_
  @@ fun vm ->
  let table =
    Table.of_alist ~vm [(Keyword "a", Number 1.); (Keyword "b", Number 2.)]
  in
  print_s
    [%sexp
      ( List.sort (Table.to_alist table) ~compare:[%compare: Value.t * _]
        : (Value.t * Value.t) list )] ;
  [%expect {| ((:a 1) (:b 2)) |}] ;
  Table.put table ~key:(Keyword "a") ~data:Nil ;
  print_s [%sexp (Table.to_alist table : (Value.t * Value.t) list)] ;
  [%expect {| ((:b 2)) |}]

let%expect_test "remove" =
  Vm.with_
  @@ fun vm ->
  let table = Table.of_alist ~vm [(Keyword "a", Number 1.)] in
  print_s [%sexp (Table.remove table (Keyword "a") : Value.t)] ;
  [%expect {| 1 |}] ;
  print_s [%sexp (Table.remove table (Keyword "a") : Value.t)] ;
  [%expect {| nil |}] ;
  print_s [%sexp (Table.length table : int)] ;
  [%expect {| 0 |}]

let%expect_test "proto" =
  Vm.with_
  @@ fun vm ->
  let table = Table.create ~vm () in
  let proto = Table.of_alist ~vm [(Keyword "a", Number 1.)] in
  Table.set_proto table (Some proto) ;
  print_s [%sexp (Table.get table (Keyword "a") : Value.t)] ;
  [%expect {| 1 |}] ;
  print_s
    [%sexp
      ( Option.map (Table.proto table) ~f:Table.to_alist
        : (Value.t * Value.t) list option )] ;
  [%expect {| (((:a 1))) |}] ;
  Table.set_proto table None ;
  print_s
    [%sexp
      ( Option.map (Table.proto table) ~f:Table.to_alist
        : (Value.t * Value.t) list option )] ;
  [%expect {| () |}]
