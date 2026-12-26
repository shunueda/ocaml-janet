open! Core
open! Expect_test_helpers_core

let%expect_test "dostring reports each kind of error" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  List.iter ["(+ 1"; "(no-such-function)"; "(error {:code 1})"] ~f:(fun str ->
      print_s
        [%sexp
          ( Janet.Env.dostring env ~source:"test" str
            : (Janet.Value.t, Janet.Env.error) Result.t )] ) ;
  show_raise (fun () -> Janet.Env.dostring_exn env "(error 42)") ;
  [%expect
    {|
    (Error (
      Parse
      "test:1:4: parse error: unexpected end of source, ( opened at line 1, column 1"))
    (Error (Compile "test:1:1: compile error: unknown symbol no-such-function"))
    (Error (Runtime "{:code 1}"))
    (raised (Runtime 42))
    |}]

let%expect_test "dostring reads past NUL bytes" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  print_s
    [%sexp (Janet.Env.dostring_exn env "(length \"a\000b\")" : Janet.Value.t)] ;
  [%expect {| 3 |}]

let%expect_test "dostring runs the event loop" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  print_s
    [%sexp
      ( Janet.Env.dostring_exn env
          "(do (def c (ev/chan)) (ev/spawn (ev/give c 5)) (ev/take c))"
        : Janet.Value.t )] ;
  [%expect {| 5 |}]

let%expect_test "event loop errors raise" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  show_raise (fun () ->
      Janet.Env.dostring env
        "(do (def c (ev/chan)) (ev/go (fn []) nil c) (ev/chan-close c))" ) ;
  print_s [%sexp (Janet.Env.dostring_exn env "1" : Janet.Value.t)] ;
  [%expect
    {|
    (raised ("Janet__Vm.Panic(\"cannot write to closed channel\")"))
    1
    |}]

let%test "envs are isolated" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let (_ : Janet.Value.t) = Janet.Env.dostring_exn env "(def x 1)" in
  Option.is_none (Janet.Env.lookup (Janet.Env.create ~vm) "x")

let%expect_test "lookup" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let (_ : Janet.Value.t) =
    Janet.Env.dostring_exn env "(def a 1) (def n nil) (var b 1) (set b 2)"
  in
  print_s
    [%sexp
      ( List.map
          ["a"; "n"; "b"; "defn"; "print"; "missing"]
          ~f:(Janet.Env.lookup env)
        : Janet.Value.t option list )] ;
  [%expect
    {|
    ((1)
     (nil)
     (2)
     ("<function defn>")
     ("<cfunction print>")
     ())
    |}]

let%expect_test "define" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  Janet.Env.define env ~doc:"one" "x" (Number 1.) ;
  Janet.Env.dostring_exn env "[(+ x 1) (get-in (curenv) ['x :doc])]"
  |> Janet.Value.to_string_hum |> print_endline ;
  [%expect {| (2 "one") |}]
