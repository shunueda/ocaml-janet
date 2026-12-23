open! Core
open! Import

let fn env str =
  match Janet.Value.view (eval env str) with
  | Function f ->
      f
  | _ ->
      failwith "not a function"

let%expect_test "pcall" =
  let@ _, env = with_env in
  let add = fn env "(fn [a b] (+ a b))" in
  let fail = fn env "(fn [] (error :boom))" in
  print_s
    [%sexp
      ( [ Janet.Function.pcall add [Number 1.; Number 2.]
        ; Janet.Function.pcall fail [] ]
        : (Janet.Value.t, Janet.Value.t) Result.t list )] ;
  print_raises (fun () -> Janet.Function.pcall_exn fail []) ;
  [%expect {|
    ((Ok 3) (Error :boom))
    boom
    |}]
