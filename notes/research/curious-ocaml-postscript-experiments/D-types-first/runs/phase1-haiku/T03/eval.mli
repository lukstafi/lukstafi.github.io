type model
(* The final model: the facts of the program closed under its rules, stratum by stratum. *)

val compute : Types.program -> model
(* The model of a program that has no static errors. *)

val tuples : model -> string -> Types.tuple list
(* The tuples of a predicate in the model, in no particular order; [] if the predicate is empty. *)

val unify : Types.term list -> Types.tuple -> (string * Types.value) list -> (string * Types.value) list option
(* Extends a substitution so that the terms match the tuple position by position (Anon matches any value); None on mismatch or different lengths. *)
