type t

type table

type view =
  | Nil
  | Boolean of bool
  | Number of float
  | String of string
  | Symbol of string
  | Keyword of string
  | Table of table
  | Other of t

val view : t -> view

val wrap : view -> t

val table_get : table -> t -> t

module Private : sig
  val of_janet : Janet_raw.janet -> t

  val to_janet : t -> Janet_raw.janet

  val of_table : table -> t
end
