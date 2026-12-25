open! Core
open! Expect_test_helpers_core

let%expect_test "view" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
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
    ; "(int/s64 1)" ] ~f:(fun str ->
      print_s
        [%sexp
          (Janet.Value.view (Janet.Env.dostring_exn env str) : Janet.Value.data)] ) ;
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

let%test_unit "string, symbol and keyword bytes round-trip" =
  Janet.Vm.with_
  @@ fun vm ->
  Quickcheck.test ~trials:200 ~sexp_of:[%sexp_of: string]
    String.quickcheck_generator ~f:(fun s ->
      List.iter
        Janet.Value.[String s; Symbol s; Keyword s]
        ~f:(fun data ->
          let tuple = Janet.Tuple.of_list ~vm [data] in
          let actual = Janet.Value.view (Janet.Tuple.get tuple 0) in
          [%test_result: Sexp.t]
            (Janet.Value.sexp_of_data actual)
            ~expect:(Janet.Value.sexp_of_data data) ) )

let%expect_test "string forms" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  Janet.Env.dostring_exn env {|"s"|} |> Janet.Value.to_string |> print_endline ;
  Janet.Env.dostring_exn env {|@[1 "s" :k]|}
  |> Janet.Value.to_string_hum |> print_endline ;
  [%expect {|
    s
    @[1 "s" :k]
    |}]

let track env =
  Janet.Env.dostring_exn env
    "(def weak (array/weak 1)) (let [t @{}] (array/push weak t) t)"

let tracked env = Janet.Env.dostring_exn env "(gccollect) (get weak 0)"

let%expect_test "a value held by OCaml survives Janet's GC" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let held = track env in
  print_s [%sexp (tracked env : Janet.Value.t)] ;
  Gc.keep_alive held ;
  [%expect {| @{} |}]

let%expect_test "a value dropped by OCaml is collected" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let () = ignore (track env : Janet.Value.t) in
  Gc.full_major () ;
  print_s [%sexp (tracked env : Janet.Value.t)] ;
  [%expect {| nil |}]

let%expect_test "equal, compare and hash" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let x = Janet.Env.dostring_exn env "[1 2]" in
  let same = Janet.Env.dostring_exn env "[1 2]" in
  let larger = Janet.Env.dostring_exn env "[1 3]" in
  print_s [%sexp (List.map [same; larger] ~f:(Janet.Value.equal x) : bool list)] ;
  print_s
    [%sexp (List.map [same; larger] ~f:(Janet.Value.compare x) : int list)] ;
  [%test_result: int] (Janet.Value.hash same) ~expect:(Janet.Value.hash x) ;
  [%expect {|
    (true false)
    (0 -1)
    |}]
