(** Sets of ground facts, keyed by predicate name. *)

type tuple = Value.t list
(** The argument values of one fact; its length is the predicate's arity. *)

type t
(** A set of facts. Purely functional. *)

val empty : t
(** The set with no facts. *)

val add : string -> tuple -> t -> t
(** [add p tu db] is [db] with the fact [p(tu)] added. Adding a present fact changes nothing. *)

val mem : string -> tuple -> t -> bool
(** [mem p tu db] holds when the fact [p(tu)] is in [db]. *)

val tuples : string -> t -> tuple list
(** All tuples of predicate [p] in ascending lexicographic order (section 6); [[]] when there are none. *)

val size : t -> int
(** Total number of facts over all predicates; used to detect that a pass added nothing. *)
