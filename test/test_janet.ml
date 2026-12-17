open! Core

let%expect_test "Basic eval" =
  let vm = Janet.Vm.init () in
  let env = Janet.Env.create vm in
  let _ =
    Janet.Env.dostring env ~str:"(print `Hello, Janet!`)" ~source:"main"
  in
  Janet.Vm.deinit vm ; [%expect {| Hello, Janet! |}]

let%expect_test "Envs are isolated" =
  let vm = Janet.Vm.init () in
  let a = Janet.Env.create vm in
  let b = Janet.Env.create vm in
  let _ = Janet.Env.dostring a ~str:"(def x 1)" ~source:"a" in
  let _ =
    Janet.Env.dostring b
      ~str:"(print (if (get (curenv) 'x) `leaked` `isolated`))" ~source:"b"
  in
  Janet.Vm.deinit vm ; [%expect {| isolated |}]
