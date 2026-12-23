open! Core
open! Import

let%test_unit "of_string and to_string round-trip" =
  let@ vm = Janet.Vm.with_ in
  Quickcheck.test ~trials:200 ~sexp_of:[%sexp_of: string]
    String.quickcheck_generator ~f:(fun s ->
      let buffer = Janet.Buffer.of_string ~vm s in
      [%test_result: string] (Janet.Buffer.to_string buffer) ~expect:s ;
      [%test_result: int] (Janet.Buffer.length buffer) ~expect:(String.length s) )
