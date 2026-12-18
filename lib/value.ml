type t = Janet_raw.janet

type table = t

type view =
  | Nil
  | Boolean of bool
  | Number of float
  | String of string
  | Symbol of string
  | Keyword of string
  | Table of table
  | Other of t

let view j =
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
  | 9 ->
      Table j
  | _ ->
      Other j

let wrap v =
  let open Janet_raw in
  match v with String s -> wrap_string s | _ -> failwith "TODO"

let table_get t k = Janet_raw.table_get t k

module Private = struct
  let of_janet j = j

  let to_janet v = v

  let of_table v = v
end
