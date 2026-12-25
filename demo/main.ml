(* A Janet REPL with a function written in OCaml *)

open! Core

let eval env line =
  print_endline
    (* Janet errors come back to OCaml as a [Result] *)
    ( match Janet.Env.dostring env ~source:"repl" line with
    | Ok value ->
        Janet.Value.to_string_hum value
    | Error (Parse msg | Compile msg) ->
        "error: " ^ msg
    | Error (Runtime value) ->
        "error: " ^ Janet.Value.to_string value )

let () =
  (* Initialize VM and environment *)
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  (* Expose an OCaml function to Janet *)
  Janet.Env.define env "ocaml/upcase"
    (Janet.Closure.create ~vm (fun args ->
         match List.map args ~f:Janet.Value.view with
         | [String s] ->
             String (String.uppercase s)
         | _ ->
             raise (Janet.Closure.Error (String "expected a string")) ) ) ;
  (* Read and evaluate one line at a time *)
  let prompt () = printf "janet> %!" in
  prompt () ;
  In_channel.iter_lines In_channel.stdin ~f:(fun line ->
      if not (String.for_all line ~f:Char.is_whitespace) then eval env line ;
      prompt () ) ;
  print_endline ""
