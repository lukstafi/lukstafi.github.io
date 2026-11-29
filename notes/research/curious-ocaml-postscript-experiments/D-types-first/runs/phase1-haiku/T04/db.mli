(* A mutable set of ground facts, grouped by predicate name. *)

(* A database of facts. *)
type t

(* [create ()] is an empty database. *)
val create : unit -> t

(* [add db p vs] inserts the fact [p(vs)] and is true when the fact was not already present. *)
val add : t -> string -> Ast.value list -> bool

(* [mem db p vs] is true when the fact [p(vs)] is present. *)
val mem : t -> string -> Ast.value list -> bool

(* [tuples db p] is the argument lists of all facts named [p], in no particular order; [[]] for a name with no facts. *)
val tuples : t -> string -> Ast.value list list
