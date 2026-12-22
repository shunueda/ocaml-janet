(* DEMO *)
open! Core

let ( let@ ) f k = f k

let prompt () = printf "janet> %!"

let eval env line =
  if line |> String.strip |> String.is_empty |> not then
    match Janet.Env.dostring env ~str:line ~source:"repl" with
    | Ok value ->
        print_endline (Janet.Value.to_string_hum value)
    | Error _ ->
        ()

let () =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  (* Custom OCaml function *)
  Janet.Env.define env "ocaml/version"
    (Janet.Closure.create vm (fun _ -> String Stdlib.Sys.ocaml_version)) ;
  prompt () ;
  In_channel.iter_lines In_channel.stdin ~f:(fun line ->
      eval env line ; prompt () ) ;
  print_endline ""
