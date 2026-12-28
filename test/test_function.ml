open! Core
open! Expect_test_helpers_core
open Janet

let%expect_test "pcall" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  match
    ( Value.view (Env.dostring_exn env "(fn [a b] (- a b))")
    , Value.view (Env.dostring_exn env "(fn [] (error 1))") )
  with
  | Function sub, Function fail ->
      print_s
        [%sexp
          ( Function.pcall sub [Number 1.; Number 2.]
            : (Value.t, Value.t) Result.t )] ;
      [%expect {| (Ok -1) |}] ;
      print_s [%sexp (Function.pcall fail [] : (Value.t, Value.t) Result.t)] ;
      [%expect {| (Error 1) |}] ;
      require_does_raise [%here] (fun () -> Function.pcall_exn fail []) ;
      [%expect {| 1 |}]
  | _ ->
      failwith "not functions"
