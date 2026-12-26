open! Core

let%expect_test "Evaluate Janet code and handle errors" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  print_s
    [%sexp
      ( List.map ["(+ 1 2)"; "(error :boom)"] ~f:(Janet.Env.dostring env)
        : (Janet.Value.t, Janet.Env.error) Result.t list )] ;
  [%expect {| ((Ok 3) (Error (Runtime :boom))) |}]

let%expect_test "Call OCaml from Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  Janet.Env.define env "ocaml/add"
    (Janet.Closure.create ~vm (fun args ->
         match List.map args ~f:Janet.Value.view with
         | [Number a; Number b] ->
             Number (a +. b)
         | _ ->
             raise (Janet.Closure.Error (Keyword "bad-args")) ) ) ;
  print_s
    [%sexp
      ( List.map
          ["(ocaml/add 1 2)"; "(ocaml/add 1 :x)"]
          ~f:(Janet.Env.dostring env)
        : (Janet.Value.t, Janet.Env.error) Result.t list )] ;
  [%expect {| ((Ok 3) (Error (Runtime :bad-args))) |}]

let%expect_test "Call Janet from OCaml" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  ( match
      Janet.Env.dostring_exn env "(fn [a b] (+ a b))" |> Janet.Value.view
    with
  | Function add ->
      print_s
        [%sexp
          ( Janet.Function.pcall add [Number 1.; Number 2.]
            : (Janet.Value.t, Janet.Value.t) Result.t )]
  | _ ->
      failwith "not a function" ) ;
  [%expect {| (Ok 3) |}]

let%expect_test "Share data between OCaml and Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let table = Janet.Table.of_alist ~vm [(Keyword "a", Number 1.)] in
  Janet.Env.define env "t" (Table table) ;
  let (_ : Janet.Value.t) = Janet.Env.dostring_exn env "(update t :a inc)" in
  print_s [%sexp (Janet.Table.get table (Keyword "a") : Janet.Value.t)] ;
  [%expect {| 2 |}]

let%expect_test "Advanced: Run fibers concurrently" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  ( match
      Janet.Env.dostring_exn env
        "(def done @[]) (fn [name time] (ev/sleep time) (array/push done name))"
      |> Janet.Value.view
    with
  | Function f ->
      let slow = Janet.Fiber.create f [Keyword "slow"; Number 0.01] in
      let fast = Janet.Fiber.create f [Keyword "fast"; Number 0.] in
      Janet.Fiber.schedule slow ;
      print_s
        [%sexp
          (Janet.Fiber.loop fast : (Janet.Value.t, Janet.Value.t) Result.t)]
  | _ ->
      failwith "not a function" ) ;
  [%expect {| (Ok "@[:fast :slow]") |}]

let%expect_test "Advanced: Step through a generator" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  ( match
      Janet.Env.dostring_exn env "(coro (yield 1) (yield 2) 3)"
      |> Janet.Value.view
    with
  | Fiber fiber ->
      for _ = 1 to 3 do
        print_s [%sexp (Janet.Fiber.continue fiber Nil : Janet.Fiber.step)]
      done
  | _ ->
      failwith "not a fiber" ) ;
  [%expect {|
    (Yielded 1)
    (Yielded 2)
    (Done 3)
    |}]

let%expect_test "Advanced: Run multiple VMs" =
  (* A thread can switch between several VMs *)
  let vms =
    List.map [1.; 2.] ~f:(fun x ->
        let vm = Janet.Vm.create () in
        Janet.Vm.run vm (fun () ->
            let env = Janet.Env.create ~vm in
            Janet.Env.define env "x" (Number x) ;
            (vm, env) ) )
  in
  List.iter vms ~f:(fun (vm, env) ->
      Janet.Vm.run vm (fun () ->
          print_s [%sexp (Janet.Env.dostring_exn env "x" : Janet.Value.t)] ) ;
      Janet.Vm.close vm ) ;
  [%expect {|
    1
    2
    |}] ;
  (* But a VM only works on the thread that created it *)
  let vm = Janet.Vm.create () in
  Core_thread.create ~on_uncaught_exn:`Print_to_stderr
    (fun () ->
      print_s
        [%sexp
          (Or_error.try_with (fun () -> Janet.Vm.run vm Fn.id) : unit Or_error.t)] )
    ()
  |> Core_thread.join ;
  Janet.Vm.close vm ;
  [%expect {| (Error "VM is in the wrong thread") |}]
