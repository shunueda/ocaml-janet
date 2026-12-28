open! Core
open! Expect_test_helpers_core
open Janet

let%expect_test "view" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  List.iter
    [ "1.5"
    ; "nil"
    ; "true"
    ; {|"a"|}
    ; "'sym"
    ; ":kw"
    ; "(fiber/new (fn []))"
    ; "@[]"
    ; "[]"
    ; "@{}"
    ; "{}"
    ; {|@""|}
    ; "(fn [])"
    ; "print"
    ; "(int/s64 1)" ] ~f:(fun code ->
      print_s [%sexp (Value.view (Env.dostring_exn env code) : Value.data)] ) ;
  [%expect
    {|
    (Number 1.5)
    Nil
    (Boolean true)
    (String a)
    (Symbol sym)
    (Keyword kw)
    (Fiber <opaque>)
    (Array <opaque>)
    (Tuple <opaque>)
    (Table <opaque>)
    (Struct <opaque>)
    (Buffer <opaque>)
    (Function <opaque>)
    (Cfunction <opaque>)
    (Abstract <opaque>)
    |}]

let%test_unit "strings, symbols and keywords round-trip" =
  Vm.with_
  @@ fun vm ->
  Quickcheck.test ~trials:200 ~sexp_of:String.sexp_of_t
    String.quickcheck_generator ~f:(fun s ->
      List.iter
        Value.[String s; Symbol s; Keyword s]
        ~f:(fun data ->
          let tuple = Tuple.of_list ~vm [data] in
          let actual = Value.view (Tuple.get tuple 0) in
          [%test_result: Sexp.t]
            (Value.sexp_of_data actual)
            ~expect:(Value.sexp_of_data data) ) )

let%expect_test "to_string and to_string_hum" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let value = Env.dostring_exn env {|"s"|} in
  print_endline (Value.to_string value) ;
  [%expect {| s |}] ;
  print_endline (Value.to_string_hum value) ;
  [%expect {| "s" |}] ;
  print_endline (Value.to_string_hum (Env.dostring_exn env {|@[1 "s" :k]|})) ;
  [%expect {| @[1 "s" :k] |}]

let%expect_test "equal, compare and hash" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let x = Env.dostring_exn env "[1 2]" in
  let same = Env.dostring_exn env "[1 2]" in
  let larger = Env.dostring_exn env "[1 3]" in
  print_s [%sexp (Value.equal x same : bool)] ;
  print_s [%sexp (Value.compare x same : int)] ;
  [%expect {|
    true
    0
    |}] ;
  print_s [%sexp (Value.equal x larger : bool)] ;
  print_s [%sexp (Value.compare x larger : int)] ;
  [%expect {|
    false
    -1
    |}] ;
  [%test_result: int] (Value.hash same) ~expect:(Value.hash x)

let%expect_test "a value lives as long as OCaml holds it" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let held =
    Env.dostring_exn env
      "(def weak (array/weak 1)) (let [t @{}] (array/push weak t) t)"
  in
  print_s [%sexp (Env.dostring_exn env "(gccollect) (get weak 0)" : Value.t)] ;
  [%expect {| @{} |}] ;
  Gc.keep_alive held ;
  (* ... but not after OCaml drops it *)
  Gc.full_major () ;
  print_s [%sexp (Env.dostring_exn env "(gccollect) (get weak 0)" : Value.t)] ;
  [%expect {| nil |}]
