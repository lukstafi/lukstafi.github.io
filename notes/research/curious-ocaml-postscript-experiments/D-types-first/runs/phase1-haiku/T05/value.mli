(* Values denoted by constants (SPEC 5): identifiers and integers. *)
type t =
  | Int of int      (* an integer constant, value in decimal *)
  | Ident of string (* an identifier, spelled as written *)

(* The total order of SPEC 6: all integers before all identifiers; integers by value;
   identifiers by byte codes, a proper prefix first. *)
val compare : t -> t -> int

(* Equal values: both identifiers with the same spelling, or both integers of the same value. *)
val equal : t -> t -> bool

(* Decimal integer without leading zeros, or the identifier as written. *)
val to_string : t -> string

(* Lexicographic order on tuples of equal length, using [compare] componentwise. *)
val compare_tuple : t list -> t list -> int
