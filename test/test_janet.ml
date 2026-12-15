open! Core

let%expect_test "eval" =
  Janet.init ();
  [%expect {| Janet |}]
