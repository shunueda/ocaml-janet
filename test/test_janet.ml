open! Core

let%expect_test "Basic eval" =
  let vm = Janet.Vm.init () in
  let env = Janet.Env.create vm in
  let _ =
    Janet.Env.dostring env ~str:"(print `Hello, Janet!`)" ~source:"main"
  in
  [%expect {| Hello, Janet! |}]
