open! Core
open! Import

let kind : Janet.Value.data -> string = function
  | Number n ->
      sprintf "Number %g" n
  | Nil ->
      "Nil"
  | Boolean b ->
      sprintf "Boolean %b" b
  | String s ->
      sprintf "String %S" s
  | Symbol s ->
      sprintf "Symbol %S" s
  | Keyword s ->
      sprintf "Keyword %S" s
  | Fiber _ ->
      "Fiber"
  | Array _ ->
      "Array"
  | Tuple _ ->
      "Tuple"
  | Table _ ->
      "Table"
  | Struct _ ->
      "Struct"
  | Buffer _ ->
      "Buffer"
  | Function _ ->
      "Function"
  | Cfunction _ ->
      "Cfunction"
  | Abstract _ ->
      "Abstract"
  | Pointer _ ->
      "Pointer"

let%expect_test "view" =
  let@ _, env = with_env in
  List.iter
    [ "1.5"
    ; "nil"
    ; "true"
    ; "\"a\""
    ; "'sym"
    ; ":kw"
    ; "(fiber/new (fn []))"
    ; "@[]"
    ; "[]"
    ; "@{}"
    ; "{}"
    ; "@\"\""
    ; "(fn [])"
    ; "print"
    ; "(int/s64 1)" ] ~f:(fun str ->
      print_endline (kind (Janet.Value.view (eval env str))) ) ;
  [%expect
    {|
    Number 1.5
    Nil
    Boolean true
    String "a"
    Symbol "sym"
    Keyword "kw"
    Fiber
    Array
    Tuple
    Table
    Struct
    Buffer
    Function
    Cfunction
    Abstract
    |}]

let%test_unit "string, symbol and keyword bytes round-trip" =
  let@ vm = Janet.Vm.with_ in
  Quickcheck.test ~trials:200 ~sexp_of:[%sexp_of: string]
    String.quickcheck_generator ~f:(fun s ->
      List.iter
        Janet.Value.[String s; Symbol s; Keyword s]
        ~f:(fun data ->
          let tuple = Janet.Tuple.of_list ~vm [data] in
          [%test_result: string]
            (kind (Janet.Value.view (Janet.Tuple.get tuple 0)))
            ~expect:(kind data) ) )

let%expect_test "string forms" =
  let@ _, env = with_env in
  let value = eval env "@[1 \"s\" :k]" in
  print_endline (Janet.Value.to_string (eval env "\"s\"")) ;
  print_endline (Janet.Value.to_string_hum value) ;
  [%expect {|
    s
    @[1 "s" :k]
    |}]

let track env =
  eval env "(def weak (array/weak 1)) (let [t @{}] (array/push weak t) t)"

let tracked env = eval env "(gccollect) (get weak 0)"

let%expect_test "a value held by OCaml survives Janet's GC" =
  let@ _, env = with_env in
  let held = track env in
  print_value (tracked env) ;
  ignore (Sys.opaque_identity held : Janet.Value.t) ;
  [%expect {| @{} |}]

let%expect_test "a value dropped by OCaml is collected" =
  let@ _, env = with_env in
  let () = ignore (track env : Janet.Value.t) in
  Gc.full_major () ;
  print_value (tracked env) ;
  [%expect {| nil |}]

let%expect_test "using a value after its VM is gone raises" =
  let value = with_env (fun (_, env) -> eval env "@{}") in
  print_raises (fun () -> Janet.Value.view value) ;
  Janet.Vm.with_ (fun _ -> print_raises (fun () -> Janet.Value.view value)) ;
  [%expect {|
    "VM is dead"
    "VM is dead"
    |}]

let%expect_test "equal and hash follow Janet's =" =
  let@ _, env = with_env in
  List.iter
    [ ("1", "1")
    ; ("1", "2")
    ; ("\"a\"", "\"a\"")
    ; ("\"a\"", ":a")
    ; ("[1 [2]]", "[1 [2]]")
    ; ("{:a 1}", "{:a 1}")
    ; ("@{:a 1}", "@{:a 1}") ]
    ~f:(fun (a, b) ->
      let x = eval env a in
      let y = eval env b in
      let equal = Janet.Value.equal x y in
      let same_hash = Janet.Value.hash x = Janet.Value.hash y in
      printf "%s %s: %b\n" a b equal ;
      if equal && not same_hash then print_endline "hashes differ" ) ;
  let table = eval env "@{}" in
  printf "same table: %b\n" (Janet.Value.equal table table) ;
  [%expect
    {|
    1 1: true
    1 2: false
    "a" "a": true
    "a" :a: false
    [1 [2]] [1 [2]]: true
    {:a 1} {:a 1}: true
    @{:a 1} @{:a 1}: false
    same table: true
    |}]

let%expect_test "compare follows Janet's order" =
  let@ _, env = with_env in
  List.map
    ["\"b\""; "3"; ":k"; "\"a\""; "true"; "nil"; "[1 3]"; "-1"; "[1 2]"]
    ~f:(eval env)
  |> List.sort ~compare:Janet.Value.compare
  |> List.iter ~f:print_value ;
  print_value (eval env "(sorted [\"b\" 3 :k \"a\" true nil [1 3] -1 [1 2]])") ;
  [%expect
    {|
    -1
    3
    nil
    true
    "\"a\""
    "\"b\""
    :k
    "(1 2)"
    "(1 3)"
    "@[-1 3 nil true \"a\" \"b\" :k (1 2) (1 3)]"
    |}]
