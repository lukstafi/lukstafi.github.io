val arity_error : Types.program -> bool
(* True when some predicate name occurs in atoms of two different arities (every atom counts). *)

val unsafe_error : Types.program -> bool
(* True when a fact, rule head, comparison or rule variable breaks the safety conditions 1 to 4. *)

val unstratifiable_error : Types.program -> bool
(* True when some negative dependency edge h to q has h reachable from q. *)

val first_static_error : Types.program -> Types.category option
(* The first of Arity, Unsafe, Unstratifiable that holds, in that priority; None if the program is valid. *)

val strata : Types.program -> (string, int) Hashtbl.t
(* A minimal stratum for every predicate name of the program; meaningful only for a stratifiable program. *)
