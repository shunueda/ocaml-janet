open! Base

let eval_function_exn source args env =
  match Janet.Env.dostring_exn env source |> Janet.Value.view with
  | Function f ->
      Janet.Function.pcall_exn f args
  | _ ->
      assert false

let janet_of_int ~vm:_ i = Janet.Value.Number (Float.of_int i)

let janet_of_string ~vm:_ s = Janet.Value.String s

let janet_of_bool ~vm:_ b = Janet.Value.Boolean b

let janet_of_float ~vm:_ f = Janet.Value.Number f

let janet_of_list ~vm ~f ls =
  Janet.Value.Array (List.map ~f ls |> Janet.Array.of_list ~vm)

let int_of_janet x =
  match Janet.Value.view x with
  | Number f ->
      Int.of_float f
  | _ ->
      failwith "TODO"

let string_of_janet x =
  match Janet.Value.view x with String s -> s | _ -> failwith "TODO"

let bool_of_janet x =
  match Janet.Value.view x with Boolean b -> b | _ -> failwith "TODO"

let float_of_janet x =
  match Janet.Value.view x with Number f -> f | _ -> failwith "TODO"

let list_of_janet ~f ls =
  match Janet.Value.view ls with
  | Array ar ->
      List.map ~f (Janet.Array.to_list ar)
  | Tuple t ->
      List.map ~f (Janet.Tuple.to_list t)
  | _ ->
      failwith "TODO"

let field_exn x name =
  let key = Janet.Value.Keyword name in
  match Janet.Value.view x with
  | Struct s ->
      Janet.Struct.get s key
  | Table t ->
      Janet.Table.get t key
  | _ ->
      failwith "TODO"
