# ocaml-janet

OCaml bindings to the [Janet](https://janet-lang.org/) programming language.

## Demo

A small Janet REPL with function written in OCaml. Code lives in [`./demo`](./demo). Try it with:

```console
$ dune exec ocaml-janet-demo
```

... or, if you have [Nix](https://nixos.org/) with [flakes](https://wiki.nixos.org/wiki/Flakes) enabled:

```console
$ nix run github:shunueda/ocaml-janet#demo
```

### Code

<!-- `$ cat demo/main.ml` as ocaml -->

```ocaml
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
```


### Output

<!-- `$ sed -e '/^  janet> $/d' -e 's/^  janet> /  /' demo/demo.t` as cram -->

```cram
Evaluate Janet:

  $ echo '(+ 1 2)' | ocaml-janet-demo
  3

Call an OCaml function, passing values both ways:

  $ echo '(ocaml/upcase "hello")' | ocaml-janet-demo
  "HELLO"

OCaml errors become Janet errors:

  $ echo '(ocaml/upcase 1)' | ocaml-janet-demo
  error: expected a string

  $ echo '(try (ocaml/upcase 1) ([e] (string "caught: " e)))' | ocaml-janet-demo
  "caught: expected a string"

Janet errors are reported:

  $ echo '(error "boom")' | ocaml-janet-demo
  error: boom
```


## License

[GPL-3.0-or-later](LICENSE).

[`vendor/janet`](vendor/janet) contains the Janet source code, licensed under the [MIT License](vendor/janet/LICENSE).
