open! Core
open! Expect_test_helpers_core

let fn env str =
  match Janet.Value.view (Janet.Env.dostring_exn env str) with
  | Function f ->
      f
  | _ ->
      failwith "not a function"

let%expect_test "pcall" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let sub = fn env "(fn [a b] (- a b))" in
  let fail = fn env "(fn [] (error :boom))" in
  print_s
    [%sexp
      ( [ Janet.Function.pcall sub [Number 1.; Number 2.]
        ; Janet.Function.pcall fail [] ]
        : (Janet.Value.t, Janet.Value.t) Result.t list )] ;
  show_raise (fun () -> Janet.Function.pcall_exn fail []) ;
  [%expect {|
    ((Ok    -1)
     (Error :boom))
    (raised boom)
    |}]
