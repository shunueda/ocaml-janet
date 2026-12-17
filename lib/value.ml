type t =
  | Nil
  | Boolean of bool
  | Number of float
  | String of string
  (* TODO: Keeping it simple for now *)
  | Other

(* let view (v : t) : view = match v with *)

let of_janet (j : Janet_raw.janet) : t =
  match Janet_raw.type_ j with
  | 0 ->
      Number (Janet_raw.unwrap_double j)
  | 1 ->
      Nil
  | 2 ->
      Boolean (Janet_raw.unwrap_boolean j)
  | 4 ->
      String (Janet_raw.unwrap_string j)
  | _ ->
      Other
