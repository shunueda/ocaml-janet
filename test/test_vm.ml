open! Core
open! Import

let%expect_test "nested with_ runs a second VM and restores the first" =
  let@ _, outer = with_env in
  Janet.Env.define outer "x" (Number 1.) ;
  (let@ _, inner = with_env in
   Janet.Env.define inner "x" (Number 2.) ;
   print_value (eval inner "(+ x 10)") ) ;
  print_value (eval outer "(+ x 10)") ;
  [%expect {|
    12
    11
    |}]

let%expect_test "with_ tears down when the body raises" =
  print_raises (fun () -> Janet.Vm.with_ (fun _ -> failwith "boom")) ;
  print_s [%sexp (Janet.Vm.with_ (fun _ -> "usable again") : string)] ;
  [%expect {|
    (Failure boom)
    "usable again"
    |}]

let%expect_test "each domain runs its own VM" =
  let run n =
    Janet.Vm.with_ (fun vm ->
        let env = Janet.Env.create ~vm in
        match Janet.Env.dostring env (sprintf "(* %d 10)" n) with
        | Ok value ->
            Janet.Value.to_string_hum value
        | Error _ ->
            "error" )
  in
  let@ _ = Janet.Vm.with_ in
  let domains =
    List.init 4 ~f:(fun n -> Stdlib.Domain.spawn (fun () -> run n))
  in
  print_s [%sexp (List.map domains ~f:Stdlib.Domain.join : string list)] ;
  [%expect {| (0 10 20 30) |}]

let%expect_test "creating a value after its VM is gone raises" =
  let vm = Janet.Vm.with_ Fn.id in
  print_raises (fun () -> Janet.Table.create ~vm ()) ;
  [%expect {| "VM is dead" |}]

let%expect_test "using an outer VM's value inside a nested one raises" =
  let@ vm, _ = with_env in
  let table = Janet.Table.create ~vm () in
  (let@ _ = with_env in
   print_raises (fun () ->
       Janet.Table.put table ~key:(String "k") ~data:(String "v") ) ) ;
  print_s [%sexp (Janet.Table.length table : int)] ;
  [%expect {|
    "A different VM is loaded on this thread"
    0
    |}]

let%expect_test "mixing values from two VMs raises" =
  let@ vm, _ = with_env in
  let outer = Janet.Table.create ~vm () in
  let@ vm, _ = with_env in
  let inner = Janet.Table.create ~vm () in
  print_raises (fun () ->
      Janet.Table.put inner ~key:(String "k") ~data:(Table outer) ) ;
  print_s [%sexp (Janet.Table.length inner : int)] ;
  [%expect {|
    "A different VM is loaded on this thread"
    0
    |}]

let%expect_test "using a value on another thread raises" =
  let@ vm, _ = with_env in
  let table = Janet.Table.create ~vm () in
  print_raises (fun () ->
      Stdlib.Domain.spawn (fun () ->
          Janet.Table.put table ~key:(String "k") ~data:(String "v") )
      |> Stdlib.Domain.join ) ;
  [%expect {| "VM is in the wrong thread" |}]

let%expect_test "swapped VMs keep their own state" =
  let a, env_a = create_env () in
  let b, env_b = create_env () in
  Janet.Vm.run a (fun () -> ignore (eval env_a "(var n 0)" : Janet.Value.t)) ;
  Janet.Vm.run b (fun () -> ignore (eval env_b "(var n 0)" : Janet.Value.t)) ;
  for _ = 1 to 100 do
    Janet.Vm.run a (fun () ->
        ignore (eval env_a "(gccollect) (+= n 1)" : Janet.Value.t) ) ;
    Janet.Vm.run b (fun () ->
        ignore (eval env_b "(gccollect) (+= n 10)" : Janet.Value.t) )
  done ;
  Janet.Vm.run a (fun () -> print_value (eval env_a "n")) ;
  Janet.Vm.run b (fun () -> print_value (eval env_b "n")) ;
  Janet.Vm.close a ;
  Janet.Vm.run b (fun () -> print_value (eval env_b "(gccollect) n")) ;
  Janet.Vm.close b ;
  [%expect {|
    100
    1000
    1000
    |}]

let%expect_test "running a VM inside another restores the outer one" =
  let a, env_a = create_env () in
  let b, env_b = create_env () in
  Janet.Vm.run a (fun () ->
      Janet.Env.define env_a "x" (Number 1.) ;
      Janet.Vm.run b (fun () -> print_value (eval env_b "(+ 1 1)")) ;
      print_raises (fun () -> Janet.Vm.run b (fun () -> failwith "boom")) ;
      print_value (eval env_a "x") ) ;
  Janet.Vm.close a ;
  Janet.Vm.close b ;
  [%expect {|
    2
    (Failure boom)
    1
    |}]

let%expect_test "running the loaded VM again keeps its state" =
  let vm, env = create_env () in
  Janet.Vm.run vm (fun () ->
      Janet.Env.define env "x" (Number 1.) ;
      Janet.Vm.run vm (fun () -> Janet.Env.define env "y" (Number 2.)) ;
      print_value (eval env "(+ x y)") ) ;
  Janet.Vm.close vm ;
  [%expect {| 3 |}]

let%expect_test "running a VM suspended by another raises" =
  let a, _ = create_env () in
  let b, _ = create_env () in
  Janet.Vm.run a (fun () ->
      Janet.Vm.run b (fun () -> print_raises (fun () -> Janet.Vm.run a Fn.id)) ) ;
  Janet.Vm.close a ;
  Janet.Vm.close b ;
  [%expect {| "A different VM is loaded on this thread" |}]

let%expect_test "using a value outside run raises" =
  let a, env_a = create_env () in
  let b, _ = create_env () in
  print_raises (fun () -> eval env_a "1") ;
  Janet.Vm.run b (fun () -> print_raises (fun () -> eval env_a "1")) ;
  Janet.Vm.close a ;
  Janet.Vm.close b ;
  [%expect {|
    "VM is not running"
    "VM is not running"
    |}]

let%expect_test "running a VM on another thread raises" =
  let vm, _ = create_env () in
  print_raises (fun () ->
      Stdlib.Domain.spawn (fun () -> Janet.Vm.run vm Fn.id)
      |> Stdlib.Domain.join ) ;
  Janet.Vm.close vm ;
  [%expect {| "VM is in the wrong thread" |}]

let%expect_test "closing a VM" =
  let vm, env = create_env () in
  Janet.Vm.run vm (fun () -> print_raises (fun () -> Janet.Vm.close vm)) ;
  Janet.Vm.close vm ;
  print_raises (fun () -> eval env "1") ;
  print_raises (fun () -> Janet.Vm.run vm Fn.id) ;
  print_raises (fun () -> Janet.Vm.close vm) ;
  [%expect
    {|
    "VM is still running"
    "VM is dead"
    "VM is dead"
    "VM is dead"
    |}]

let%expect_test "closing a VM on another thread raises" =
  let vm, _ = create_env () in
  print_raises (fun () ->
      Stdlib.Domain.spawn (fun () -> Janet.Vm.close vm) |> Stdlib.Domain.join ) ;
  Janet.Vm.close vm ;
  [%expect {| "VM is in the wrong thread" |}]

let%expect_test "with_ closes the VM when the body raises" =
  let escaped = ref None in
  print_raises (fun () ->
      Janet.Vm.with_ (fun vm ->
          escaped := Some vm ;
          failwith "boom" ) ) ;
  print_raises (fun () -> Janet.Vm.run (Option.value_exn !escaped) Fn.id) ;
  [%expect {|
    (Failure boom)
    "VM is dead"
    |}]
