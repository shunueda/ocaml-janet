open! Core

let%expect_test "Basic eval" =
  Janet.init ();
  let env = Janet.env () in
  Janet.dostring env "(print `Hello, Janet!`)" "main";
  [%expect {| Hello, Janet! |}]
