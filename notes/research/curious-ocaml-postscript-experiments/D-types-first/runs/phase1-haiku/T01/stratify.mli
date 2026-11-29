(** Stratification of the dependency graph (sections 4 and 5). *)

type strata = int Ast.SMap.t
(** Stratum number of each predicate name that heads a rule or is named by a body atom. *)

val compute : Ast.program -> strata option
(** A stratification of the program, or [None] when it is unstratifiable (section 4). *)

val stratum : strata -> string -> int
(** The stratum of a predicate name; [0] for a name absent from the map. *)

val max_stratum : strata -> int
(** The largest stratum number; [0] for an empty map. *)
