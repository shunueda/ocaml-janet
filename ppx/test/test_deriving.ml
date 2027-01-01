open! Core
open Ppx_janet_runtime

type config = {port: int; host: string} [@@deriving sexp, janet]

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

type foo = int [@@deriving janet]

let%expect_test "int" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let foo = janet_of_foo ~vm 1 in
  print_endline (Janet.Value.to_string ({%janet|(+ 1 %{foo})|} env)) ;
  [%expect {| 2 |}]

type a_string = string [@@deriving janet]

type a_bool = bool [@@deriving janet]

type a_float = float [@@deriving janet]

let%expect_test "other basic types" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let s = janet_of_a_string ~vm "hi" in
  let b = janet_of_a_bool ~vm true in
  let f = janet_of_a_float ~vm 1.5 in
  print_endline (Janet.Value.to_string_hum ({%janet|[%{s} %{b} %{f}]|} env)) ;
  [%expect {| ("hi" true 1.5) |}]

type bar = foo [@@deriving janet]

let%expect_test "another derived type" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let bar = janet_of_bar ~vm 1 in
  print_endline (Janet.Value.to_string ({%janet|(+ 1 %{bar})|} env)) ;
  [%expect {| 2 |}]

type foos = foo list [@@deriving janet]

let%expect_test "list" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let foos = janet_of_foos ~vm [1; 2; 3] in
  print_endline (Janet.Value.to_string ({%janet|(sum %{foos})|} env)) ;
  [%expect {| 6 |}]

type cat = {name: string}

and dog = {name: string} [@@deriving janet]

let%expect_test "records sharing a field name" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let cat = janet_of_cat ~vm ({name= "tama"} : cat) in
  let dog = janet_of_dog ~vm ({name= "pochi"} : dog) in
  print_endline
    (Janet.Value.to_string_hum ({%janet|[(%{cat} :name) (%{dog} :name)]|} env)) ;
  [%expect {| ("tama" "pochi") |}]

type tree = {value: int; children: tree list} [@@deriving janet]

let%expect_test "recursive type" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let tree =
    janet_of_tree ~vm {value= 1; children= [{value= 2; children= []}]}
  in
  print_endline
    (Janet.Value.to_string
       ({%janet|(get-in %{tree} [:children 0 :value])|} env) ) ;
  [%expect {| 2 |}]

module Without_base = struct
  open! Stdlib

  type ints = int list [@@deriving janet]
end

let%expect_test "deriving without Base" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let ints = Without_base.janet_of_ints ~vm [1; 2; 3] in
  print_endline (Janet.Value.to_string ({%janet|(sum %{ints})|} env)) ;
  [%expect {| 6 |}]

let%expect_test "int from Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  print_s [%sexp (foo_of_janet ({%janet|(+ 1 2)|} env) : int)] ;
  [%expect {| 3 |}]

let%expect_test "other basic types from Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let s = a_string_of_janet ({%janet|"hi"|} env) in
  let b = a_bool_of_janet ({%janet|true|} env) in
  let f = a_float_of_janet ({%janet|1.5|} env) in
  print_s [%sexp ((s, b, f) : string * bool * float)] ;
  [%expect {| (hi true 1.5) |}]

let%expect_test "another derived type from Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  print_s [%sexp (bar_of_janet ({%janet|1|} env) : int)] ;
  [%expect {| 1 |}]

let%expect_test "list from Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  print_s [%sexp (foos_of_janet ({%janet|@[1 2 3]|} env) : int list)] ;
  [%expect {| (1 2 3) |}]

let%expect_test "list from Janet tuple" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  print_s [%sexp (foos_of_janet ({%janet|[1 2 3]|} env) : int list)] ;
  [%expect {| (1 2 3) |}]

let%expect_test "record from Janet table" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let config =
    config_of_janet ({%janet|@{:port 8080 :host "localhost"}|} env)
  in
  print_s [%sexp (config : config)] ;
  [%expect {| ((port 8080) (host localhost)) |}]

let%expect_test "int from other Janet values" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  Expect_test_helpers_core.require_does_raise [%here] (fun () ->
      foo_of_janet ({%janet|1.5|} env) ) ;
  [%expect {| ("expected an integer" (got 1.5)) |}]

type maybe = int option [@@deriving janet]

let%expect_test "option to Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let some = janet_of_maybe ~vm (Some 1) in
  let none = janet_of_maybe ~vm None in
  print_endline (Janet.Value.to_string_hum ({%janet|[%{some} %{none}]|} env)) ;
  [%expect {| (1 nil) |}]

let%expect_test "option from Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let some = maybe_of_janet ({%janet|1|} env) in
  let none = maybe_of_janet ({%janet|nil|} env) in
  print_s [%sexp ((some, none) : int option * int option)] ;
  [%expect {| ((1) ()) |}]

type user = {id: int; nickname: string option} [@@deriving sexp, janet]

let%expect_test "missing optional field from Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  print_s [%sexp (user_of_janet ({%janet|{:id 1}|} env) : user)] ;
  [%expect {| ((id 1) (nickname ())) |}]

module Color = struct
  type t = string [@@deriving sexp, janet]
end

type theme = {background: Color.t} [@@deriving sexp, janet]

let%expect_test "type from another module" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let theme = janet_of_theme ~vm {background= "red"} in
  print_s [%sexp (theme_of_janet ({%janet|%{theme}|} env) : theme)] ;
  [%expect {| ((background red)) |}]

module Id : sig
  type t [@@deriving sexp_of, janet]

  val create : int -> t
end = struct
  type t = int [@@deriving sexp_of, janet]

  let create = Fn.id
end

let%expect_test "signature" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let id = Id.create 1 in
  print_s [%sexp (Id.t_of_janet ({%janet|%{id#Id}|} env) : Id.t)] ;
  [%expect {| 1 |}]

module Handler = struct
  type t = unit -> unit

  let janet_of_t ~vm:_ (_ : t) = Janet.Value.String "<handler>"
end

type route = {path: string; handler: Handler.t} [@@deriving janet_of]

let%expect_test "only to Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let route = janet_of_route ~vm {path= "/"; handler= Fn.id} in
  let handler = {%janet|(%{route} :handler)|} env in
  print_endline (Janet.Value.to_string handler) ;
  [%expect {| <handler> |}]

type pair = int * string [@@deriving janet_of]

type nested = (int * bool) list * float * string option [@@deriving janet_of]

let%expect_test "tuple to Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let pair = janet_of_pair ~vm (1, "hi") in
  let nested = janet_of_nested ~vm ([(1, true); (2, false)], 1.5, None) in
  let shown = {%janet|(string/format "%j %j" %{pair} %{nested})|} env in
  print_endline (Janet.Value.to_string shown) ;
  [%expect {| (1 "hi") (@[(1 true) (2 false)] 1.5 nil) |}]

type point = int * string * bool [@@deriving sexp_of, of_janet]

let%expect_test "tuple from Janet" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  print_s [%sexp (point_of_janet ({%janet|[1 "hi" true]|} env) : point)] ;
  [%expect {| (1 hi true) |}] ;
  print_s [%sexp (point_of_janet ({%janet|@[1 "hi" true]|} env) : point)] ;
  [%expect {| (1 hi true) |}] ;
  Expect_test_helpers_core.require_does_raise [%here] (fun () ->
      point_of_janet ({%janet|[1 "hi"]|} env) ) ;
  [%expect
    {|
    ("wrong tuple length"
      (expected 3)
      (got      "(1 \"hi\")"))
    |}]
