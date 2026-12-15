open! Core

let%expect_test "eval" =
  Janet.init () |> print_endline;
  [%expect {| Janet |}]
