open! Core
open! Import

let%expect_test "dostring returns the last value" =
  let@ _, env = with_env in
  print_value (eval env "(+ 1 2) (* 2 3)") ;
  [%expect {| 6 |}]

let%expect_test "dostring reports each kind of error" =
  let@ _, env = with_env in
  List.iter ["(+ 1"; "(no-such-function)"; "(error 42)"] ~f:(fun str ->
      print_s
        [%sexp
          ( Janet.Env.dostring env ~source:"test" str
            : (Janet.Value.t, Janet.Env.error) Result.t )] ) ;
  [%expect
    {|
    (Error
     (Parse
      "test:1:4: parse error: unexpected end of source, ( opened at line 1, column 1"))
    (Error (Compile "test:1:1: compile error: unknown symbol no-such-function"))
    (Error (Runtime 42))
    |}]

let%expect_test "dostring reads past NUL bytes" =
  let@ _, env = with_env in
  print_value (eval env "(length \"a\000b\")") ;
  [%expect {| 3 |}]

let%expect_test "dostring_exn raises the error" =
  let@ _, env = with_env in
  print_raises (fun () -> eval env "(error :boom)") ;
  [%expect {| (Runtime boom) |}]

let%expect_test "envs are isolated" =
  let@ vm, env = with_env in
  let _ = eval env "(def x 1)" in
  print_s
    [%sexp (Janet.Env.lookup (Janet.Env.create ~vm) "x" : Janet.Value.t option)] ;
  [%expect {| () |}]

let%expect_test "lookup" =
  let@ _, env = with_env in
  let _ = eval env "(def a 1) (def n nil) (var b 1) (set b 2)" in
  print_s
    [%sexp
      ( List.map
          ["a"; "n"; "b"; "defn"; "print"; "missing"]
          ~f:(Janet.Env.lookup env)
        : Janet.Value.t option list )] ;
  [%expect {| ((1) (nil) (2) ("<function defn>") ("<cfunction print>") ()) |}]

let%expect_test "define" =
  let@ _, env = with_env in
  Janet.Env.define env ~doc:"one" "x" (Number 1.) ;
  print_endline
    (Janet.Value.to_string_hum
       (eval env "[(+ x 1) (get-in (curenv) ['x :doc])]") ) ;
  [%expect {| (2 "one") |}]
