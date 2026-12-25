open! Core
open! Expect_test_helpers_core

let%expect_test "each domain runs its own VM" =
  let run n =
    Janet.Vm.with_ (fun vm ->
        let env = Janet.Env.create ~vm in
        Janet.Env.dostring_exn env (sprintf "(* %d 10)" n)
        |> Janet.Value.to_string_hum )
  in
  Janet.Vm.with_
  @@ fun _ ->
  let domains =
    List.init 4 ~f:(fun n -> Stdlib.Domain.spawn (fun () -> run n))
  in
  print_s [%sexp (List.map domains ~f:Stdlib.Domain.join : string list)] ;
  [%expect {| (0 10 20 30) |}]

let%expect_test "mixing values from two VMs raises" =
  Janet.Vm.with_
  @@ fun vm ->
  let outer = Janet.Table.create ~vm () in
  Janet.Vm.with_
  @@ fun vm ->
  let inner = Janet.Table.create ~vm () in
  show_raise (fun () ->
      Janet.Table.put inner ~key:(String "k") ~data:(Table outer) ) ;
  print_s [%sexp (Janet.Table.length inner : int)] ;
  [%expect
    {|
    (raised "A different VM is loaded on this thread")
    0
    |}]

let%expect_test "a VM can't be used from another thread" =
  let vm = Janet.Vm.create () in
  let env = Janet.Vm.run vm (fun () -> Janet.Env.create ~vm) in
  Stdlib.Domain.spawn (fun () ->
      show_raise (fun () -> Janet.Env.dostring_exn env "1") ;
      show_raise (fun () -> Janet.Vm.run vm Fn.id) ;
      show_raise (fun () -> Janet.Vm.close vm) )
  |> Stdlib.Domain.join ;
  Janet.Vm.close vm ;
  [%expect
    {|
    (raised "VM is in the wrong thread")
    (raised "VM is in the wrong thread")
    (raised "VM is in the wrong thread")
    |}]

let%expect_test "swapped VMs keep their own state" =
  let a = Janet.Vm.create () in
  let env_a = Janet.Vm.run a (fun () -> Janet.Env.create ~vm:a) in
  let b = Janet.Vm.create () in
  let env_b = Janet.Vm.run b (fun () -> Janet.Env.create ~vm:b) in
  let eval vm env str =
    Janet.Vm.run vm (fun () ->
        Janet.Env.dostring_exn env str |> Janet.Value.to_string_hum )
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
  Janet.Vm.close a ;
  print_endline (eval b env_b "(gccollect) n") ;
  Janet.Vm.close b ;
  [%expect {|
    100
    1000
    1000
    |}]

let%expect_test "running a VM inside another restores the outer one" =
  let a = Janet.Vm.create () in
  let env_a = Janet.Vm.run a (fun () -> Janet.Env.create ~vm:a) in
  let b = Janet.Vm.create () in
  Janet.Vm.run a (fun () ->
      Janet.Env.define env_a "x" (Number 1.) ;
      Janet.Vm.run b (fun () -> show_raise (fun () -> Janet.Vm.run a Fn.id)) ;
      show_raise (fun () -> Janet.Vm.run b (fun () -> failwith "boom")) ;
      print_s [%sexp (Janet.Env.dostring_exn env_a "x" : Janet.Value.t)] ) ;
  Janet.Vm.close a ;
  Janet.Vm.close b ;
  [%expect
    {|
    (raised "A different VM is loaded on this thread")
    (raised (Failure boom))
    1
    |}]

let%expect_test "running the loaded VM again keeps its state" =
  let vm = Janet.Vm.create () in
  let env = Janet.Vm.run vm (fun () -> Janet.Env.create ~vm) in
  Janet.Vm.run vm (fun () ->
      Janet.Env.define env "x" (Number 1.) ;
      Janet.Vm.run vm (fun () -> Janet.Env.define env "y" (Number 2.)) ;
      print_s [%sexp (Janet.Env.dostring_exn env "(+ x y)" : Janet.Value.t)] ) ;
  Janet.Vm.close vm ;
  [%expect {| 3 |}]

let%expect_test "a VM is only usable while running" =
  let vm = Janet.Vm.create () in
  let env = Janet.Vm.run vm (fun () -> Janet.Env.create ~vm) in
  show_raise (fun () -> Janet.Env.dostring_exn env "1") ;
  Janet.Vm.run vm (fun () -> show_raise (fun () -> Janet.Vm.close vm)) ;
  Janet.Vm.close vm ;
  show_raise (fun () -> Janet.Env.dostring_exn env "1") ;
  show_raise (fun () -> Janet.Table.create ~vm ()) ;
  show_raise (fun () -> Janet.Vm.run vm Fn.id) ;
  show_raise (fun () -> Janet.Vm.close vm) ;
  [%expect
    {|
    (raised "VM is not running")
    (raised "VM is still running")
    (raised "VM is dead")
    (raised "VM is dead")
    (raised "VM is dead")
    (raised "VM is dead")
    |}]

let%expect_test "with_ closes the VM when the body raises" =
  let escaped = ref None in
  show_raise (fun () ->
      Janet.Vm.with_ (fun vm ->
          escaped := Some vm ;
          failwith "boom" ) ) ;
  show_raise (fun () -> Janet.Vm.run (Option.value_exn !escaped) Fn.id) ;
  [%expect {|
    (raised (Failure boom))
    (raised "VM is dead")
    |}]
