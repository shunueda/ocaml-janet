open! Base

let eval_function_exn source args env =
  match Janet.Env.dostring_exn env source |> Janet.Value.view with
  | Function f ->
      Janet.Function.pcall_exn f args
  | _ ->
      assert false
