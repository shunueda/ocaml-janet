open! Core
open Expect_test_helpers_core

let expand code =
  code |> Lexing.from_string |> Ppxlib.Parse.implementation
  |> Ppxlib.Driver.map_structure

let%expect_test "unclosed parenthesis" =
  require_does_raise [%here] (fun () -> expand "{%janet|(+ 1|}") ;
  [%expect {| ("unexpected end of source, ( opened at line 1, column 1") |}]

let%expect_test "snippets are only parsed, not run or compiled" =
  let (_ : Ppxlib.structure) =
    expand "{%janet|(os/exit 3) (unknown %{Nil})|}"
  in
  [%expect {| |}]

(* let%expect_test "ppx_string's conversion and padding are rejected" = *)
(*   require_does_raise [%here] (fun () -> expand "{%janet|%{x#Int}|}") ; *)
(*   [%expect {| ("%{x#Int}: # is not supported") |}] ; *)
(*   require_does_raise [%here] (fun () -> expand "{%janet|%{x#:8}|}") ; *)
(*   [%expect {| ("%{x#:8}: # is not supported") |}] *)
