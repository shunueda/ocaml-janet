open! Core
open! Import

let%test_unit "of_string and to_string round-trip" =
  let@ vm = Janet.Vm.with_ in
  Quickcheck.test ~trials:200 ~sexp_of:[%sexp_of: string]
    String.quickcheck_generator ~f:(fun s ->
      let buffer = Janet.Buffer.of_string ~vm s in
      [%test_result: string] (Janet.Buffer.to_string buffer) ~expect:s ;
      [%test_result: int] (Janet.Buffer.length buffer) ~expect:(String.length s) )

let%expect_test "push_string" =
  let@ vm = Janet.Vm.with_ in
  let buffer = Janet.Buffer.of_string ~vm "ab" in
  Janet.Buffer.push_string buffer "c\000d" ;
  Janet.Buffer.push_string buffer "" ;
  print_s [%sexp (Janet.Buffer.to_string buffer : string)] ;
  print_s [%sexp (Janet.Buffer.length buffer : int)] ;
  [%expect {|
    "abc\000d"
    5
    |}]
