open! Core
open! Import

let%expect_test "with_ cannot be nested" =
  let@ _ = Janet.Vm.with_ in
  print_raises (fun () -> Janet.Vm.with_ (fun _ -> ())) ;
  [%expect {| (Invalid_argument "a Janet VM is already running") |}]

let%expect_test "with_ tears down when the body raises" =
  print_raises (fun () -> Janet.Vm.with_ (fun _ -> failwith "boom")) ;
  print_s [%sexp (Janet.Vm.with_ (fun _ -> "usable again") : string)] ;
  [%expect {|
    (Failure boom)
    "usable again"
    |}]
