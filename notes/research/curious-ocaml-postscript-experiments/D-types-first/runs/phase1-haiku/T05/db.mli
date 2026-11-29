(* A mutable set of ground facts, grouped by predicate name. *)
type t

(* An empty database. *)
val create : unit -> t

(* Adds the fact pred(values); returns true iff it was not already present. *)
val add : t -> string -> Value.t list -> bool

(* True iff the fact pred(values) is present; the zero-arity fact is the empty list. *)
val mem : t -> string -> Value.t list -> bool

(* All facts of the predicate, each as its list of argument values, in no particular order;
   [] when the predicate has none. *)
val facts : t -> string -> Value.t list list

(* The facts of the predicate whose first argument is the given value, in no particular
   order; [] when there are none. Only facts of arity at least one are indexed. *)
val facts_by_first : t -> string -> Value.t -> Value.t list list
