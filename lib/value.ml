type t = Janet_raw.janet

type view =
  | Nil
  | Boolean of bool
  | Number of float
  | String of string
  | Other of t

let view (j : t) : view =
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
      Other j

module Private = struct
  let of_janet (j : Janet_raw.janet) : t = j
end
