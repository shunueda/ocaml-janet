open! Core
open! Expect_test_helpers_core
open Janet

let%expect_test "an idle VM can't be used" =
  let vm = Vm.create () in
  let env = Vm.run vm (fun () -> Env.create ~vm) in
  require_does_raise [%here] (fun () -> Env.dostring_exn env "1") ;
  [%expect {| "VM is not running" |}] ;
  Vm.close vm

let%expect_test "a running VM can't be closed" =
  let vm = Vm.create () in
  Vm.run vm (fun () -> require_does_raise [%here] (fun () -> Vm.close vm)) ;
  [%expect {| "VM is still running" |}] ;
  Vm.close vm

let%expect_test "a closed VM can't be used" =
  let vm = Vm.create () in
  let env = Vm.run vm (fun () -> Env.create ~vm) in
  Vm.close vm ;
  require_does_raise [%here] (fun () -> Env.dostring_exn env "1") ;
  require_does_raise [%here] (fun () -> Vm.run vm Fn.id) ;
  require_does_raise [%here] (fun () -> Vm.close vm) ;
  [%expect {|
    "VM is dead"
    "VM is dead"
    "VM is dead"
    |}]

let%expect_test "with_ closes the VM when the body raises" =
  let escaped = ref None in
  require_does_raise [%here] (fun () ->
      Vm.with_ (fun vm ->
          escaped := Some vm ;
          failwith "boom" ) ) ;
  [%expect {| (Failure boom) |}] ;
  let vm = Option.value_exn !escaped in
  require_does_raise [%here] (fun () -> Vm.run vm Fn.id) ;
  [%expect {| "VM is dead" |}]

let%expect_test "VMs don't share state" =
  let a = Vm.create () in
  let b = Vm.create () in
  let env_a = Vm.run a (fun () -> Env.create ~vm:a) in
  let env_b = Vm.run b (fun () -> Env.create ~vm:b) in
  Vm.run a (fun () -> Env.define env_a "x" (Number 1.)) ;
  Vm.run b (fun () -> Env.define env_b "x" (Number 2.)) ;
  Vm.run a (fun () -> print_s [%sexp (Env.dostring_exn env_a "x" : Value.t)]) ;
  [%expect {| 1 |}] ;
  (* ... even after one is closed *)
  Vm.close a ;
  Vm.run b (fun () -> print_s [%sexp (Env.dostring_exn env_b "x" : Value.t)]) ;
  [%expect {| 2 |}] ;
  Vm.close b

let%expect_test "nested VMs restore the outer one" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  Vm.with_ ignore ;
  print_s [%sexp (Env.dostring_exn env "1" : Value.t)] ;
  [%expect {| 1 |}] ;
  (* ... even if the inner one raises *)
  require_does_raise [%here] (fun () -> Vm.with_ (fun _ -> failwith "boom")) ;
  [%expect {| (Failure boom) |}] ;
  print_s [%sexp (Env.dostring_exn env "1" : Value.t)] ;
  [%expect {| 1 |}]

let%expect_test "running a VM inside itself" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  Vm.run vm (fun () -> Env.define env "x" (Number 1.)) ;
  print_s [%sexp (Env.dostring_exn env "x" : Value.t)] ;
  [%expect {| 1 |}]

let%expect_test "an outer VM can't be used inside an inner one" =
  Vm.with_
  @@ fun outer ->
  let table = Table.create ~vm:outer () in
  Vm.with_
  @@ fun inner ->
  require_does_raise [%here] (fun () -> Vm.run outer Fn.id) ;
  [%expect {| "A different VM is loaded on this thread" |}] ;
  require_does_raise [%here] (fun () -> Array.of_list ~vm:inner [Table table]) ;
  [%expect {| "A different VM is loaded on this thread" |}]

let%expect_test "one VM per thread" =
  Vm.with_
  @@ fun a ->
  let a_env = Env.create ~vm:a in
  Core_thread.create ~on_uncaught_exn:`Print_to_stderr
    (fun () ->
      Vm.with_
      @@ fun b ->
      let b_env = Env.create ~vm:b in
      print_s [%sexp (Env.dostring_exn b_env "1" : Value.t)] )
    ()
  |> Core_thread.join ;
  [%expect {| 1 |}] ;
  (* First one should still be usable *)
  print_s [%sexp (Env.dostring_exn a_env "2" : Value.t)] ;
  [%expect {| 2 |}]

let%expect_test "a VM can't be used from another thread" =
  let vm = Vm.create () in
  let env = Vm.run vm (fun () -> Env.create ~vm) in
  Core_thread.create ~on_uncaught_exn:`Print_to_stderr
    (fun () ->
      require_does_raise [%here] (fun () -> Env.dostring_exn env "1") ;
      require_does_raise [%here] (fun () -> Vm.run vm Fn.id) ;
      require_does_raise [%here] (fun () -> Vm.close vm) )
    ()
  |> Core_thread.join ;
  [%expect
    {|
    "VM is in the wrong thread"
    "VM is in the wrong thread"
    "VM is in the wrong thread"
    |}] ;
  Vm.close vm
