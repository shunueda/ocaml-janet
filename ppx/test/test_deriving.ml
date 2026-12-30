open! Core
open Ppx_janet_runtime

type config = {port: int; host: string} [@@deriving janet, sexp_of]

let%expect_test "record from Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let config = config_of_janet ({%janet|{:port 8080 :host "localhost"}|} env) in
  print_s [%sexp (config : config)] ;
  [%expect {| ((port 8080) (host localhost)) |}]

let%expect_test "record to Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let config = janet_of_config ~vm {port= 8080; host= "localhost"} in
  let address =
    {%janet|(let [{:host h :port p} %{config}] (string h ":" p))|} env
  in
  print_endline (Janet.Value.to_string address) ;
  [%expect {| localhost:8080 |}]
