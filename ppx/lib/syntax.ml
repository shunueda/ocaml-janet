open! Base
open Ppxlib

(* Parse the Janet expression. Starts a VM and tries to parse the script. Looks
   like it takes at most few ms and feel ok? I may just get rid of this, but I
   think it's nice? - ueda 2026-12 *)
let parse_all_exn ~loc snippet =
  let open Janet in
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  match Option.map (Env.lookup env "parse-all") ~f:Value.view with
  | Some (Function parse) ->
    begin match Function.pcall parse [String snippet] with
    | Ok _ ->
        snippet
    | Error e ->
        e |> Value.to_string |> Location.raise_errorf ~loc "%s"
    end
  | _ ->
      assert false
