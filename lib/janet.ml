open! Core

external init : unit -> string = "init"

let%test_unit "simple" = [%test_eq: string] "Janet" (init ())
