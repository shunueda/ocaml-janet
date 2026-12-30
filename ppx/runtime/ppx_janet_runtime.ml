open! Base

let eval_function_exn source args env =
  match Janet.Env.dostring_exn env source |> Janet.Value.view with
  | Function f ->
      Janet.Function.pcall_exn f args
  | _ ->
      assert false

let janet_of_int i = Janet.Value.Number (Float.of_int i)

let janet_of_list ~vm ~f ls =
  Janet.Value.Array (List.map ~f ls |> Janet.Array.of_list ~vm)
