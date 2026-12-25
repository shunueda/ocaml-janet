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
