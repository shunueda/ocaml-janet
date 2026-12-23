(* DEMO *)
open! Core

let ( let@ ) f k = f k

let prompt () = printf "janet> %!"

let eval env line =
  match Janet.Env.dostring env ~str:line ~source:"repl" with
  | Ok value ->
      value |> Janet.Value.to_string_hum |> print_endline
  | Error (Parse message | Compile message | Runtime message) ->
      print_endline ("error: " ^ message)

let is_string_blank = Fn.compose String.is_empty String.strip

let register_ocaml_functions env vm =
  Janet.Env.define env "ocaml/version"
    (Janet.Closure.create vm (fun _ -> String Sys.ocaml_version))

let () =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  register_ocaml_functions env vm ;
  prompt () ;
  In_channel.iter_lines In_channel.stdin ~f:(fun line ->
      if line |> is_string_blank |> not then eval env line ;
      prompt () ) ;
  print_endline ""
