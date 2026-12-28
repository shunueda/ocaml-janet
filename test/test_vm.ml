open! Core
open! Expect_test_helpers_core
open Janet

let%expect_test "an idle VM can't be used" =
  let vm = Vm.create () in
  let env = Vm.run vm (fun () -> Env.create ~vm) in
  show_raise (fun () -> Env.dostring_exn env "1") ;
  [%expect {| (raised "VM is not running") |}] ;
  Vm.close vm

let%expect_test "a running VM can't be closed" =
  let vm = Vm.create () in
  Vm.run vm (fun () -> show_raise (fun () -> Vm.close vm)) ;
  [%expect {| (raised "VM is still running") |}] ;
  Vm.close vm

let%expect_test "a closed VM can't be used" =
  let vm = Vm.create () in
  let env = Vm.run vm (fun () -> Env.create ~vm) in
  Vm.close vm ;
  show_raise (fun () -> Env.dostring_exn env "1") ;
  show_raise (fun () -> Table.create ~vm ()) ;
  show_raise (fun () -> Vm.run vm Fn.id) ;
  show_raise (fun () -> Vm.close vm) ;
  [%expect
    {|
    (raised "VM is dead")
    (raised "VM is dead")
    (raised "VM is dead")
    (raised "VM is dead")
    |}]

let%expect_test "with_ closes the VM when the body raises" =
  let escaped = ref None in
  show_raise (fun () ->
      Vm.with_ (fun vm ->
          escaped := Some vm ;
          failwith "boom" ) ) ;
  [%expect {| (raised (Failure boom)) |}] ;
  show_raise (fun () -> Vm.run (Option.value_exn !escaped) Fn.id) ;
  [%expect {| (raised "VM is dead") |}]

let%expect_test "VMs don't share state" =
  let a = Vm.create () in
  let env_a = Vm.run a (fun () -> Env.create ~vm:a) in
  let b = Vm.create () in
  let env_b = Vm.run b (fun () -> Env.create ~vm:b) in
  let eval vm env code =
    Vm.run vm (fun () -> Value.to_string_hum (Env.dostring_exn env code))
  in
  let (_ : string) = eval a env_a "(var n 0)" in
  let (_ : string) = eval b env_b "(var n 0)" in
  for _ = 1 to 100 do
    let (_ : string) = eval a env_a "(gccollect) (+= n 1)" in
    let (_ : string) = eval b env_b "(gccollect) (+= n 10)" in
    ()
  done ;
  print_endline (eval a env_a "n") ;
  print_endline (eval b env_b "n") ;
  [%expect {|
    100
    1000
    |}] ;
  (* ... even after one is closed *)
  Vm.close a ;
  print_endline (eval b env_b "(gccollect) n") ;
  [%expect {| 1000 |}] ;
  Vm.close b

let%expect_test "nested VMs restore the outer one" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let (_ : Value.t) = Env.dostring_exn env "(def x 1)" in
  Vm.with_ ignore ;
  print_s [%sexp (Env.dostring_exn env "x" : Value.t)] ;
  [%expect {| 1 |}] ;
  (* ... even if the inner one raises *)
  show_raise (fun () -> Vm.with_ (fun _ -> failwith "boom")) ;
  [%expect {| (raised (Failure boom)) |}] ;
  print_s [%sexp (Env.dostring_exn env "x" : Value.t)] ;
  [%expect {| 1 |}]

let%expect_test "running a VM inside itself" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let (_ : Value.t) = Env.dostring_exn env "(def x 1)" in
  Vm.run vm (fun () -> Env.define env "y" (Number 2.)) ;
  print_s [%sexp (Env.dostring_exn env "(+ x y)" : Value.t)] ;
  [%expect {| 3 |}]

let%expect_test "an outer VM can't be used inside an inner one" =
  Vm.with_
  @@ fun outer ->
  let outer_table = Table.create ~vm:outer () in
  Vm.with_
  @@ fun inner ->
  let inner_table = Table.create ~vm:inner () in
  show_raise (fun () -> Vm.run outer Fn.id) ;
  [%expect {| (raised "A different VM is loaded on this thread") |}] ;
  show_raise (fun () ->
      Table.put inner_table ~key:(String "k") ~data:(Table outer_table) ) ;
  [%expect {| (raised "A different VM is loaded on this thread") |}] ;
  (* ... and nothing should be written *)
  print_s [%sexp (Table.length inner_table : int)] ;
  [%expect {| 0 |}]

let%expect_test "one VM per domain" =
  let run n =
    Vm.with_
    @@ fun vm ->
    let env = Env.create ~vm in
    Value.to_string_hum (Env.dostring_exn env (sprintf "(* %d 10)" n))
  in
  List.init 4 ~f:(fun n -> Stdlib.Domain.spawn (fun () -> run n))
  |> List.map ~f:Stdlib.Domain.join
  |> List.iter ~f:print_endline ;
  [%expect {|
    0
    10
    20
    30
    |}]

let%expect_test "a VM can't be used from another thread" =
  let vm = Vm.create () in
  let env = Vm.run vm (fun () -> Env.create ~vm) in
  Stdlib.Domain.spawn (fun () ->
      show_raise (fun () -> Env.dostring_exn env "1") ;
      show_raise (fun () -> Vm.run vm Fn.id) ;
      show_raise (fun () -> Vm.close vm) )
  |> Stdlib.Domain.join ;
  [%expect
    {|
    (raised "VM is in the wrong thread")
    (raised "VM is in the wrong thread")
    (raised "VM is in the wrong thread")
    |}] ;
  Vm.close vm
