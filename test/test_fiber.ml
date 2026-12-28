open! Core
open! Expect_test_helpers_core
open Janet

let create_fiber env code args =
  match Value.view (Env.dostring_exn env code) with
  | Function f ->
      Fiber.create f args
  | _ ->
      failwith "not a function"

let%expect_test "arity mismatch" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  require_does_raise [%here] (fun () -> create_fiber env "(fn [x] x)" []) ;
  [%expect {| "arity mismatch" |}]

let%expect_test "continue" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let fiber = create_fiber env "(fn [x] (+ x (yield x)))" [Number 1.] in
  print_s [%sexp (Fiber.continue fiber Nil : Fiber.step)] ;
  [%expect {| (Yielded 1) |}] ;
  print_s [%sexp (Fiber.continue fiber (Number 2.) : Fiber.step)] ;
  [%expect {| (Done 3) |}]

let%expect_test "continue reports an error" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let fiber = create_fiber env "(fn [] (error (yield 1)))" [] in
  print_s [%sexp (Fiber.continue fiber Nil : Fiber.step)] ;
  [%expect {| (Yielded 1) |}] ;
  print_s [%sexp (Fiber.continue fiber (Number 2.) : Fiber.step)] ;
  [%expect {| (Failed 2) |}]

let%expect_test "loop runs the event loop" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let sleep = create_fiber env "(fn [x] (ev/sleep 0) x)" [Number 1.] in
  let fail = create_fiber env "(fn [] (ev/sleep 0) (error 1))" [] in
  print_s [%sexp (Fiber.loop sleep : (Value.t, Value.t) Result.t)] ;
  [%expect {| (Ok 1) |}] ;
  print_s [%sexp (Fiber.loop fail : (Value.t, Value.t) Result.t)] ;
  [%expect {| (Error 1) |}]

let%expect_test "schedule" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let (_ : Value.t) = Env.dostring_exn env "(def c (ev/chan))" in
  let take = create_fiber env "(fn [] (ev/take c))" [] in
  let give = create_fiber env "(fn [] (ev/give c 1) 2)" [] in
  Fiber.schedule take ;
  Fiber.schedule give ;
  print_s [%sexp (Fiber.loop take : (Value.t, Value.t) Result.t)] ;
  [%expect {| (Ok 1) |}] ;
  print_s [%sexp (Fiber.loop give : (Value.t, Value.t) Result.t)] ;
  [%expect {| (Ok 2) |}]

let%expect_test "loop inside a running fiber" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let fiber = create_fiber env "(fn [])" [] in
  Env.define env "nested-loop"
    (Closure.create ~vm (fun _ ->
         ignore (Fiber.loop fiber : (Value.t, Value.t) Result.t) ;
         Nil ) ) ;
  print_s [%sexp (Env.dostring_exn env "(protect (nested-loop))" : Value.t)] ;
  [%expect {| "(false \"\\\"Janet is already running\\\"\")" |}]
