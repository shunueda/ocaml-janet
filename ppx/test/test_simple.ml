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
  in
  List.iter ["2026-12-29"; "nope"] ~f:(fun s ->
      parse_date s env |> Janet.Value.to_string_hum |> print_endline ) ;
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

let%expect_test "trailing comment" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let value = {%janet|(+ 1 2) # three|} env in
  print_endline (Janet.Value.to_string value) ;
  [%expect {| 3 |}]

let%expect_test "adjacent holes" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let value = {%janet|(string %{String "a"}%{String "b"})|} env in
  print_endline (Janet.Value.to_string value) ;
  [%expect {| ab |}]

let%expect_test "Janet error" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  Expect_test_helpers_core.require_does_raise [%here] (fun () ->
      {%janet|(error %{Keyword "boom"})|} env ) ;
  [%expect {| boom |}]

module Point = struct
  type t = {x: int; y: int} [@@deriving janet]
end

let%expect_test "hole converted with a module" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let point = {Point.x= 1; y= 2} in
  let sum = {%janet|(sum (values %{point#Point}))|} env in
  print_endline (Janet.Value.to_string sum) ;
  [%expect {| 3 |}]
