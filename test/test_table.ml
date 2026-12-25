open! Core

let%expect_test "table" =
  Janet.Vm.with_
  @@ fun vm ->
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
  Janet.Vm.with_
  @@ fun vm ->
  let table =
    Janet.Table.of_alist ~vm
      [(Keyword "a", Number 1.); (String "b", Number 2.); (Number 3., Nil)]
  in
  print_s
    [%sexp
      ( List.sort
          (Janet.Table.to_alist table)
          ~compare:[%compare: Janet.Value.t * _]
        : (Janet.Value.t * Janet.Value.t) list )] ;
  Janet.Table.put table ~key:(Keyword "a") ~data:Nil ;
  print_s
    [%sexp (Janet.Table.to_alist table : (Janet.Value.t * Janet.Value.t) list)] ;
  print_s
    [%sexp
      ( Janet.Table.to_alist (Janet.Table.create ~vm ())
        : (Janet.Value.t * Janet.Value.t) list )] ;
  [%expect {|
    (("\"b\"" 2) (:a 1))
    (("\"b\"" 2))
    ()
    |}]

let%expect_test "remove" =
  Janet.Vm.with_
  @@ fun vm ->
  let table =
    Janet.Table.of_alist ~vm [(Keyword "a", Number 1.); (Keyword "b", Number 2.)]
  in
  print_s [%sexp (Janet.Table.remove table (Keyword "a") : Janet.Value.t)] ;
  print_s [%sexp (Janet.Table.remove table (Keyword "a") : Janet.Value.t)] ;
  print_s
    [%sexp (Janet.Table.to_alist table : (Janet.Value.t * Janet.Value.t) list)] ;
  print_s [%sexp (Janet.Table.length table : int)] ;
  [%expect {|
    1
    nil
    ((:b 2))
    1
    |}]

let%expect_test "proto" =
  Janet.Vm.with_
  @@ fun vm ->
  let table = Janet.Table.of_alist ~vm [(Keyword "own", Number 1.)] in
  let print () =
    let proto = Option.map (Janet.Table.proto table) ~f:Janet.Table.to_alist in
    let inherited = Janet.Table.get table (Keyword "inherited") in
    print_s
      [%message
        (proto : (Janet.Value.t * Janet.Value.t) list option)
          (inherited : Janet.Value.t)]
  in
  print () ;
  Janet.Table.set_proto table
    (Some (Janet.Table.of_alist ~vm [(Keyword "inherited", Number 2.)])) ;
  print () ;
  print_s
    [%sexp (Janet.Table.remove table (Keyword "inherited") : Janet.Value.t)] ;
  print () ;
  Janet.Table.set_proto table None ;
  print () ;
  [%expect
    {|
    ((proto ()) (inherited nil))
    ((proto (((:inherited 2)))) (inherited 2))
    nil
    ((proto (((:inherited 2)))) (inherited 2))
    ((proto ()) (inherited nil))
    |}]
