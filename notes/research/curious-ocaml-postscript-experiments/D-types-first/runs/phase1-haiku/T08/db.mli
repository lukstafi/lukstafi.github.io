(* A ground fact: predicate name and its argument values. *)
type fact = string * Value.t list

(* A set of ground facts. *)
type t

(* The set with no facts. *)
val empty : t

(* The set with the fact added; unchanged when already present. *)
val add : fact -> t -> t

(* True when the fact is in the set. *)
val mem : fact -> t -> bool

(* The argument lists of the facts with the given predicate name, in ascending order; [] when there are none. *)
val facts_of : t -> string -> Value.t list list
