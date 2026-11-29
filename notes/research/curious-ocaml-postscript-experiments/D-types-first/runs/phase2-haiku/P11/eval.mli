(* Compute the model of the program's facts and rules under the given stratification. *)
val model : Types.strata -> Types.clause list -> Types.db
(* Match query/body arguments against a tuple, extending a substitution; None on mismatch. *)
val match_args :
  (string * Types.value) list -> Types.term list -> Types.tuple ->
  (string * Types.value) list option
