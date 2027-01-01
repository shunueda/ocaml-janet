open! Base

let hole value ~vm:_ = value

let converted_hole janet_of x ~vm = janet_of ~vm x

let eval_function_exn source holes env =
  match Janet.Env.dostring_exn env source |> Janet.Value.view with
  | Function f ->
      let vm = Janet.Env.vm env in
      List.map holes ~f:(fun hole -> hole ~vm) |> Janet.Function.pcall_exn f
  | _ ->
      assert false

let janet_of_int ~vm:_ i = Janet.Value.Number (Float.of_int i)

let janet_of_string ~vm:_ s = Janet.Value.String s

let janet_of_bool ~vm:_ b = Janet.Value.Boolean b

let janet_of_float ~vm:_ f = Janet.Value.Number f

let janet_of_list ~vm ~f ls =
  Janet.Value.Array (List.map ~f ls |> Janet.Array.of_list ~vm)

let janet_of_option ~vm:_ ~f = function
  | Some x ->
      f x
  | None ->
      Janet.Value.Nil

let int_of_janet x =
  match Janet.Value.view x with
  | Number f ->
      if not (Float.is_integer f) then
        raise_s [%message "expected an integer" ~got:(x : Janet.Value.t)] ;
      Int.of_float f
  | _ ->
      raise_s [%message "expected a number" ~got:(x : Janet.Value.t)]

let string_of_janet x =
  match Janet.Value.view x with
  | String s ->
      s
  | _ ->
      raise_s [%message "expected a string" ~got:(x : Janet.Value.t)]

let bool_of_janet x =
  match Janet.Value.view x with
  | Boolean b ->
      b
  | _ ->
      raise_s [%message "expected a boolean" ~got:(x : Janet.Value.t)]

let float_of_janet x =
  match Janet.Value.view x with
  | Number f ->
      f
  | _ ->
      raise_s [%message "expected a number" ~got:(x : Janet.Value.t)]

let list_of_janet ~f x =
  match Janet.Value.view x with
  | Array ar ->
      List.map ~f (Janet.Array.to_list ar)
  | Tuple t ->
      List.map ~f (Janet.Tuple.to_list t)
  | _ ->
      raise_s [%message "expected an array or tuple" ~got:(x : Janet.Value.t)]

let raise_wrong_length x ~expected =
  raise_s
    [%message "wrong tuple length" (expected : int) ~got:(x : Janet.Value.t)]

let option_of_janet ~f x =
  match Janet.Value.view x with Nil -> None | _ -> Some (f x)

let field_exn x name =
  let key = Janet.Value.Keyword name in
  match Janet.Value.view x with
  | Struct s ->
      Janet.Struct.get s key
  | Table t ->
      Janet.Table.get t key
  | _ ->
      raise_s
        [%message
          "expected a struct or table"
            ~field:(name : string)
            ~got:(x : Janet.Value.t)]
