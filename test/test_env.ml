open! Core
open! Expect_test_helpers_core
open Janet

let%expect_test "dostring reports each kind of error" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  List.iter ["(+ 1"; "(no-such-function)"; "(error {:code 1})"] ~f:(fun code ->
      print_s
        [%sexp
          (Env.dostring env ~source:"test" code : (Value.t, Env.error) Result.t)] ) ;
  [%expect
    {|
    (Error (
      Parse
      "test:1:4: parse error: unexpected end of source, ( opened at line 1, column 1"))
    (Error (Compile "test:1:1: compile error: unknown symbol no-such-function"))
    (Error (Runtime "{:code 1}"))
    |}]

let%expect_test "dostring_exn raises the error" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  require_does_raise [%here] (fun () -> Env.dostring_exn env "(error 1)") ;
  [%expect {| (Runtime 1) |}]

let%expect_test "dostring runs the event loop" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  print_s
    [%sexp
      ( Env.dostring_exn env
          "(do (def c (ev/chan)) (ev/spawn (ev/give c 0)) (ev/take c))"
        : Value.t )] ;
  [%expect {| 0 |}]

let%expect_test "a panic in the event loop" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  require_does_raise [%here] (fun () ->
      Env.dostring env
        "(do (def c (ev/chan)) (ev/go (fn []) nil c) (ev/chan-close c))" ) ;
  [%expect {| ("Janet__Vm.Panic(\"cannot write to closed channel\")") |}] ;
  (* ... but vm should still be usable *)
  print_s [%sexp (Env.dostring_exn env "1" : Value.t)] ;
  [%expect {| 1 |}]

let%expect_test "lookup" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let (_ : Value.t) =
    Env.dostring_exn env "(def a 1) (def n nil) (var b 1) (set b 2)"
  in
  List.iter ["a"; "n"; "b"; "defn"; "print"; "missing"] ~f:(fun name ->
      print_s [%sexp (Env.lookup env name : Value.t option)] ) ;
  [%expect
    {|
    (1)
    (nil)
    (2)
    ("<function defn>")
    ("<cfunction print>")
    ()
    |}]

let%expect_test "environments don't share bindings" =
  Vm.with_
  @@ fun vm ->
  let foo = Env.create ~vm in
  let bar = Env.create ~vm in
  let (_ : Value.t) = Env.dostring_exn foo "(def x 1)" in
  print_s [%sexp (Env.lookup bar "x" : Value.t option)] ;
  [%expect {| () |}]

let%expect_test "define binds a value with its doc" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  Env.define env ~doc:"one" "x" (Number 1.) ;
  print_s [%sexp (Env.dostring_exn env "(+ x 1)" : Value.t)] ;
  [%expect {| 2 |}] ;
  print_s [%sexp (Env.dostring_exn env "(get-in (curenv) ['x :doc])" : Value.t)] ;
  [%expect {| "\"one\"" |}]
