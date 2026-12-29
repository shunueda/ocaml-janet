open! Core

let%expect_test "hello world" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let greeting = {%janet|(string "hello " "world")|} env in
  print_endline (Janet.Value.to_string greeting) ;
  [%expect {| hello world |}]

let%expect_test "hole" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let name = "world" in
  let greeting = {%janet|(string "hello " %{String name})|} env in
  print_endline (Janet.Value.to_string greeting) ;
  [%expect {| hello world |}]

let%expect_test "function with a Janet body" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let parse_date s =
    {%janet|
      (peg/match
        '{:n (number (some (range "09"))) :main (* :n "-" :n "-" :n)}
        %{String s})
    |}
      env
  in
  List.iter ["2026-12-29"; "nope"] ~f:(fun s ->
      print_endline (Janet.Value.to_string_hum (parse_date s)) ) ;
  [%expect {|
    @[2026 12 29]
    nil
    |}]

let%expect_test "holes can use any variable name" =
  Janet.Vm.with_
  @@ fun vm ->
  let janet_env = Janet.Env.create ~vm in
  let env = "hello " in
  let f = "world" in
  let greeting = {%janet|(string %{String env} %{String f})|} janet_env in
  print_endline (Janet.Value.to_string greeting) ;
  [%expect {| hello world |}]
