type t

type view =
  | Nil
  | Boolean of bool
  | Number of float
  | String of string
  | Symbol of string
  | Keyword of string
  | Table of Janet_raw.table
  | Other of t

val view : t -> view

val wrap : view -> t

module Private : sig
  val of_janet : Janet_raw.janet -> t
end
