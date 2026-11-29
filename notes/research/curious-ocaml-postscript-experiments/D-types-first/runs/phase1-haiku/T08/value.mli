(* A value denoted by a constant: an integer or an identifier. *)
type t =
  | Int of int  (* an integer constant; value only, leading zeros gone *)
  | Id of string  (* an identifier; the LOWER spelling as written *)

(* A total order: every integer precedes every identifier; integers by numeric value; identifiers by byte codes, a proper prefix first. *)
val compare : t -> t -> int

(* True when both are integers of equal value or both identifiers of equal spelling. *)
val equal : t -> t -> bool

(* The value as printed in output: decimal for an integer, the spelling for an identifier. *)
val to_string : t -> string
