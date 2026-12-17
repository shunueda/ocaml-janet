type t

type view =
  | Nil
  | Boolean of bool
  | Number of float
  | String of string
  | Other of t

val view : t -> view

module Private : sig
  val of_janet : Janet_raw.janet -> t
end
