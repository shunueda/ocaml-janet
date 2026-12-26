open! Core
open! Expect_test_helpers_core

let fiber env str args =
  match Janet.Value.view (Janet.Env.dostring_exn env str) with
  | Function f ->
      Janet.Fiber.create f args
  | _ ->
      failwith "not a function"

let%expect_test "loop waits for the event loop" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let sleep = fiber env "(fn [x] (ev/sleep 0) x)" [Number 1.] in
  let fail = fiber env "(fn [] (ev/sleep 0) (error :boom))" [] in
  print_s
    [%sexp
      ( [Janet.Fiber.loop sleep; Janet.Fiber.loop fail]
        : (Janet.Value.t, Janet.Value.t) Result.t list )] ;
  [%expect {|
    ((Ok    1)
     (Error :boom))
    |}]

let%expect_test "continue" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let generator = fiber env "(fn [] (error (yield (yield 1))))" [] in
  let sum = fiber env "(fn [x] (+ x (yield x)))" [Number 1.] in
  print_s
    [%sexp
      ( List.map
          [ (generator, Janet.Value.Nil)
          ; (generator, Number 2.)
          ; (generator, Number 3.)
          ; (sum, Nil)
          ; (sum, Number 2.) ]
          ~f:(fun (fiber, x) -> Janet.Fiber.continue fiber x)
        : Janet.Fiber.step list )] ;
  [%expect
    {|
    ((Yielded 1)
     (Yielded 2)
     (Failed  3)
     (Yielded 1)
     (Done    3))
    |}]

let%expect_test "schedule" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let (_ : Janet.Value.t) = Janet.Env.dostring_exn env "(def c (ev/chan))" in
  let give = fiber env "(fn [] (ev/give c 1) 2)" [] in
  let take = fiber env "(fn [] (ev/take c))" [] in
  Janet.Fiber.schedule take ;
  Janet.Fiber.schedule give ;
  print_s
    [%sexp
      ( [Janet.Fiber.loop take; Janet.Fiber.loop give]
        : (Janet.Value.t, Janet.Value.t) Result.t list )] ;
  [%expect {|
    ((Ok 1)
     (Ok 2))
    |}]

let%expect_test "arity mismatch" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  show_raise (fun () -> fiber env "(fn [x] x)" []) ;
  [%expect {| (raised "arity mismatch") |}]

let%expect_test "loop inside a running fiber" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let inner = fiber env "(fn [])" [] in
  Janet.Closure.create ~vm (fun _ ->
      let (_ : (Janet.Value.t, Janet.Value.t) Result.t) =
        Janet.Fiber.loop inner
      in
      Nil )
  |> Janet.Env.define env "nested" ;
  show_raise (fun () -> Janet.Env.dostring_exn env "(nested)") ;
  [%expect {| (raised (Runtime "\"\\\"Janet is already running\\\"\"")) |}]
