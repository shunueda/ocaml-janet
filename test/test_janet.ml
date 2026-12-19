open! Core

let%expect_test "Basic eval" =
  let vm = Janet.Vm.init () in
  let env = Janet.Env.create vm in
  let _ =
    Janet.Env.dostring env ~str:"(print `Hello, Janet!`)" ~source:"main"
  in
  Janet.Vm.deinit vm ; [%expect {| Hello, Janet! |}]

let%expect_test "Envs are isolated" =
  let vm = Janet.Vm.init () in
  let a = Janet.Env.create vm in
  let b = Janet.Env.create vm in
  let _ = Janet.Env.dostring a ~str:"(def x 1)" ~source:"a" in
  let _ =
    Janet.Env.dostring b
      ~str:"(print (if (get (curenv) 'x) `leaked` `isolated`))" ~source:"b"
  in
  Janet.Vm.deinit vm ; [%expect {| isolated |}]

let%expect_test "Getting result back" =
  let vm = Janet.Vm.init () in
  let env = Janet.Env.create vm in
  let value = Janet.Env.dostring_exn env ~str:"(+ 1 3)" ~source:"a" in
  begin match Janet.Value.view value with
  | Number n ->
      n |> Float.to_string |> print_endline
  | _ ->
      failwith "unexpected"
  end ;
  Janet.Vm.deinit vm ;
  [%expect {| 4. |}]

let%expect_test "Error" =
  Printexc.record_backtrace false ;
  let vm = Janet.Vm.init () in
  let env = Janet.Env.create vm in
  let value = Janet.Env.dostring env ~str:"(+ 1 " ~source:"a" in
  print_s [%sexp (value : (_, Janet.Eval_error.t) Result.t)] ;
  Janet.Vm.deinit vm ;
  [%expect
    {|
    a:1:5: parse error: unexpected end of source, ( opened at line 1, column 1
    (Error
     (Parse
      "a:1:5: parse error: unexpected end of source, ( opened at line 1, column 1"))
    |}]

let%expect_test "table" =
  let vm = Janet.Vm.init () in
  let env = Janet.Env.create vm in
  let value = Janet.Env.dostring_exn env ~str:"@{`a` `b`}" ~source:"a" in
  begin match Janet.Value.view value with
  | Table j ->
      let key = Janet.Value.String "a" |> Janet.Value.wrap in
      let v = Janet.Table.get j key in
      begin match Janet.Value.view v with
      | String s ->
          print_endline s
      | _ ->
          failwith "unexpected"
      end
  | _ ->
      failwith "unexpected"
  end ;
  Janet.Vm.deinit vm ;
  [%expect {| b |}]

let%expect_test "call function from ocaml" =
  let vm = Janet.Vm.init () in
  let env = Janet.Env.create vm in
  let value =
    Janet.Env.dostring_exn env ~str:"(defn add [a b] (+ a b))" ~source:"a"
  in
  begin match Janet.Value.view value with
  | Function f ->
      let v =
        Janet.Function.pcall_exn f
          [ Janet.Value.Number 1. |> Janet.Value.wrap
          ; Janet.Value.Number 2. |> Janet.Value.wrap ]
      in
      begin match Janet.Value.view v with
      | Number n ->
          n |> Float.to_string |> print_endline
      | _ ->
          failwith "unexpected"
      end
  | _ ->
      failwith "unexpected"
  end ;
  Janet.Vm.deinit vm ;
  [%expect {| 3. |}]
