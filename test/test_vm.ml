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
