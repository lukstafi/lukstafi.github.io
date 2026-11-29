(** Values of terms (section 5). *)

type t =
  | Int of int        (** an integer, compared by numeric value *)
  | Ident of string   (** an identifier, compared by its spelling *)

val compare : t -> t -> int
(** Total order of section 6: every [Int] precedes every [Ident]; integers by value; identifiers bytewise. *)

val equal : t -> t -> bool
(** Two values are equal when both are integers of equal value or both identifiers of equal spelling. *)

val to_string : t -> string
(** Decimal for an integer, without leading zeros; the spelling for an identifier. *)
