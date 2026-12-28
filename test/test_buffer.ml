open! Core
open Janet

let%test_unit "of_string and to_string round-trip" =
  Vm.with_
  @@ fun vm ->
  Quickcheck.test ~trials:200 ~sexp_of:[%sexp_of: string]
    String.quickcheck_generator ~f:(fun s ->
      let buffer = Buffer.of_string ~vm s in
      [%test_result: string] (Buffer.to_string buffer) ~expect:s ;
      [%test_result: int] (Buffer.length buffer) ~expect:(String.length s) )

let%expect_test "push_string" =
  Vm.with_
  @@ fun vm ->
  let buffer = Buffer.of_string ~vm "ab" in
  Buffer.push_string buffer "c\000d" ;
  Buffer.push_string buffer "" ;
  print_s [%sexp (Buffer.to_string buffer : string)] ;
  [%expect {| "abc\000d" |}] ;
  print_s [%sexp (Buffer.length buffer : int)] ;
  [%expect {| 5 |}]
