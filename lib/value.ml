type t = Janet_raw.janet

type view =
  | Nil
  | Boolean of bool
  | Number of float
  | String of string
  | Symbol of string
  | Keyword of string
  | Other of t

let view (j : t) : view =
  let open Janet_raw in
  match type_ j with
  | 0 ->
      Number (unwrap_double j)
  | 1 ->
      Nil
  | 2 ->
      Boolean (unwrap_boolean j)
  | 4 ->
      String (unwrap_string j)
  | 5 ->
      Symbol (unwrap_symbol j)
  | 6 ->
      Keyword (unwrap_keyword j)
  | _ ->
      Other j

module Private = struct
  let of_janet (j : Janet_raw.janet) : t = j
end
