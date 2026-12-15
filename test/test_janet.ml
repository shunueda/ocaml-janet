open! Core

let%expect_test "Basic eval" =
  Janet.init ();
  Janet.dostring "(print `Hello, Janet!`)";
  [%expect {| Hello, Janet! |}]
