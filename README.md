# ocaml-janet

OCaml bindings to the [Janet](https://janet-lang.org/) programming language. Contains two packages:

- [`janet`](#janet), the bindings
- [`ppx_janet`](#ppx_janet), an optional PPX on top of them

## Features

Examples use Jane Street's [core](https://github.com/janestreet/core).

### `janet`

<!-- `> sed -E '/^open/d; s#^let.* "(.*)" =#<details>\n<summary>\1</summary>\n\n~~~ocaml\n&#; s#\|}]$#&\n~~~\n\n</details>#' test/test_tutorial.ml` -->

<!-- BEGIN mdsh -->
<details>
<summary>Evaluate Janet code and handle errors</summary>

~~~ocaml
let%expect_test "Evaluate Janet code and handle errors" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  print_s
    [%sexp
      ( List.map ["(+ 1 2)"; "(error :boom)"] ~f:(Janet.Env.dostring env)
        : (Janet.Value.t, Janet.Env.error) Result.t list )] ;
  [%expect {| ((Ok 3) (Error (Runtime :boom))) |}]
~~~

</details>

<details>
<summary>Call OCaml from Janet</summary>

~~~ocaml
let%expect_test "Call OCaml from Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  Janet.Env.define env "ocaml/add"
    (Janet.Closure.create ~vm (fun args ->
         match List.map args ~f:Janet.Value.view with
         | [Number a; Number b] ->
             Number (a +. b)
         | _ ->
             raise (Janet.Closure.Error (Keyword "bad-args")) ) ) ;
  print_s
    [%sexp
      ( List.map
          ["(ocaml/add 1 2)"; "(ocaml/add 1 :x)"]
          ~f:(Janet.Env.dostring env)
        : (Janet.Value.t, Janet.Env.error) Result.t list )] ;
  [%expect {| ((Ok 3) (Error (Runtime :bad-args))) |}]
~~~

</details>

<details>
<summary>Call Janet from OCaml</summary>

~~~ocaml
let%expect_test "Call Janet from OCaml" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  ( match
      Janet.Env.dostring_exn env "(fn [a b] (+ a b))" |> Janet.Value.view
    with
  | Function add ->
      print_s
        [%sexp
          ( Janet.Function.pcall add [Number 1.; Number 2.]
            : (Janet.Value.t, Janet.Value.t) Result.t )]
  | _ ->
      failwith "not a function" ) ;
  [%expect {| (Ok 3) |}]
~~~

</details>

<details>
<summary>Share data between OCaml and Janet</summary>

~~~ocaml
let%expect_test "Share data between OCaml and Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let table = Janet.Table.of_alist ~vm [(Keyword "a", Number 1.)] in
  Janet.Env.define env "t" (Table table) ;
  let (_ : Janet.Value.t) = Janet.Env.dostring_exn env "(update t :a inc)" in
  print_s [%sexp (Janet.Table.get table (Keyword "a") : Janet.Value.t)] ;
  [%expect {| 2 |}]
~~~

</details>

<details>
<summary>Advanced: Run fibers concurrently</summary>

~~~ocaml
let%expect_test "Advanced: Run fibers concurrently" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  ( match
      Janet.Env.dostring_exn env
        "(def done @[]) (fn [name time] (ev/sleep time) (array/push done name))"
      |> Janet.Value.view
    with
  | Function f ->
      let slow = Janet.Fiber.create f [Keyword "slow"; Number 0.01] in
      let fast = Janet.Fiber.create f [Keyword "fast"; Number 0.] in
      Janet.Fiber.schedule slow ;
      print_s
        [%sexp
          (Janet.Fiber.loop fast : (Janet.Value.t, Janet.Value.t) Result.t)]
  | _ ->
      failwith "not a function" ) ;
  [%expect {| (Ok "@[:fast :slow]") |}]
~~~

</details>

<details>
<summary>Advanced: Step through a generator</summary>

~~~ocaml
let%expect_test "Advanced: Step through a generator" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  ( match
      Janet.Env.dostring_exn env "(coro (yield 1) (yield 2) 3)"
      |> Janet.Value.view
    with
  | Fiber fiber ->
      for _ = 1 to 3 do
        print_s [%sexp (Janet.Fiber.continue fiber Nil : Janet.Fiber.step)]
      done
  | _ ->
      failwith "not a fiber" ) ;
  [%expect {|
    (Yielded 1)
    (Yielded 2)
    (Done 3)
    |}]
~~~

</details>

<details>
<summary>Advanced: Run multiple VMs</summary>

~~~ocaml
let%expect_test "Advanced: Run multiple VMs" =
  (* A thread can switch between several VMs *)
  let vms =
    List.map [1.; 2.] ~f:(fun x ->
        let vm = Janet.Vm.create () in
        Janet.Vm.run vm (fun () ->
            let env = Janet.Env.create ~vm in
            Janet.Env.define env "x" (Number x) ;
            (vm, env) ) )
  in
  List.iter vms ~f:(fun (vm, env) ->
      Janet.Vm.run vm (fun () ->
          print_s [%sexp (Janet.Env.dostring_exn env "x" : Janet.Value.t)] ) ;
      Janet.Vm.close vm ) ;
  [%expect {|
    1
    2
    |}] ;
  (* But a VM only works on the thread that created it *)
  let vm = Janet.Vm.create () in
  Core_thread.create ~on_uncaught_exn:`Print_to_stderr
    (fun () ->
      print_s
        [%sexp
          (Or_error.try_with (fun () -> Janet.Vm.run vm Fn.id) : unit Or_error.t)] )
    ()
  |> Core_thread.join ;
  Janet.Vm.close vm ;
  [%expect {| (Error "VM is in the wrong thread") |}]
~~~

</details>
<!-- END mdsh -->

### `ppx_janet`

<!-- `> sed -E '/^open/d; s#^let.* "(.*)" =#<details>\n<summary>\1</summary>\n\n~~~ocaml\n&#; s#\|}]$#&\n~~~\n\n</details>#' ppx/test/test_tutorial.ml` -->

<!-- BEGIN mdsh -->
<details>
<summary>Write Janet inline</summary>

~~~ocaml
let%expect_test "Write Janet inline" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  (* PEGs are a killer feature of Janet: parsers built into the language.
     Example from https://janet.guide/pegular-expressions *)
  let parse input =
    {%janet|
      (peg/match
        ~(any (+ (/ "↑" :up)
                 (/ "↓" :down)
                 (/ "←" :left)
                 (/ "→" :right)
                 (/ "A" :a)
                 (/ "B" :b)
                 (/ "START" :start)
                 1))
        %{String input})
    |}
      env
  in
  print_endline (Janet.Value.to_string_hum (parse "↑↑↓↓←→←→ B A START")) ;
  [%expect {| @[:up :up :down :down :left :right :left :right :b :a :start] |}]
~~~

</details>

<details>
<summary>Derive conversions from Janet</summary>

~~~ocaml
let%expect_test "Derive conversions from Janet" =
  let module Config = struct
    type t =
      { host: string
      ; port: int
      ; timeout: float
      ; tags: string list
      ; proxy: string option }
    [@@deriving sexp_of, of_janet]
  end in
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  (* Janet makes a great config format: like JSON, but with comments and code *)
  let file =
    {|
      {:host "localhost"
       :port 8080
       :timeout (* 5 60) # 5 minutes
       :tags ["web" "staging"]}
    |}
  in
  let config = Janet.Env.dostring_exn env file |> Config.t_of_janet in
  print_s [%sexp (config : Config.t)] ;
  [%expect
    {| ((host localhost) (port 8080) (timeout 300) (tags (web staging)) (proxy ())) |}]
~~~

</details>

<details>
<summary>Derive conversions to Janet</summary>

~~~ocaml
let%expect_test "Derive conversions to Janet" =
  let module Order = struct
    type t = {country: string; total: float} [@@deriving janet_of]
  end in
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  (* Users can script your program without recompiling it *)
  let script =
    {|
      (defn shipping [order]
        (if (or (= (order :country) "US") (> (order :total) 50))
          0
          4.99))
    |}
  in
  (* Load the script *)
  let (_ : Janet.Value.t) = Janet.Env.dostring_exn env script in
  let shipping order = {%janet|(shipping %{order#Order})|} env in
  print_s [%sexp (shipping {country= "JP"; total= 20.} : Janet.Value.t)] ;
  print_s [%sexp (shipping {country= "US"; total= 20.} : Janet.Value.t)] ;
  [%expect {|
    4.99
    0
    |}]
~~~

</details>
<!-- END mdsh -->

## Install

Available on the opam registry: [`janet`](https://ocaml.org/p/janet) and [`ppx_janet`](https://ocaml.org/p/ppx_janet).

```console
$ opam install janet ppx_janet
```

With dune, add these lines to the relevant stanzas:

```dune
(libraries janet)
(preprocess (pps ppx_janet))
```

## Demo

A small Janet REPL with a function written in OCaml. Code lives in [`./demo`](./demo). Try it with:

```console
$ dune exec ocaml-janet-demo
```

... or, if you have [Nix](https://nixos.org/) with [flakes](https://wiki.nixos.org/wiki/Flakes) enabled:

```console
$ nix run github:shunueda/ocaml-janet#demo
```

<!-- `$ cat demo/main.ml` as ocaml -->

```ocaml
open! Core

let () =
  (* Initialize VM and environment *)
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  (* Expose an OCaml function to Janet *)
  Janet.Env.define env "ocaml/add"
    (Janet.Closure.create ~vm (fun args ->
         match List.map args ~f:Janet.Value.view with
         | [Number a; Number b] ->
             Number (a +. b)
         | _ ->
             raise (Janet.Closure.Error (Keyword "bad-args")) ) ) ;
  (* Read and evaluate one line at a time *)
  let rec loop () =
    printf "janet> %!" ;
    match In_channel.(input_line stdin) with
    | Some line ->
        print_endline
          (* Janet errors come back to OCaml as a [Result] *)
          ( match Janet.Env.dostring env ~source:"repl" line with
          | Ok value ->
              Janet.Value.to_string_hum value
          | Error (Parse msg | Compile msg) ->
              "error: " ^ msg
          | Error (Runtime value) ->
              "error: " ^ Janet.Value.to_string value ) ;
        loop ()
    | None ->
        print_endline ""
  in
  loop ()
```

## Roadmap

- [ ] Event loop unification. Run Janet's event loop on an OCaml one, such as [Eio](https://github.com/ocaml-multicore/eio), so a waiting Janet fiber doesn't block its OCaml thread.
- [ ] ... what else are we missing?

## License

[GPL-3.0-or-later](LICENSE). [`./vendor/janet`](./vendor/janet) contains the Janet source code, licensed under the [MIT License](vendor/janet/LICENSE).
