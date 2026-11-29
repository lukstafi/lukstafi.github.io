(* eval.mli: the model of a checked program (SPEC section 5). *)

(* The model: the set of ground facts, indexed by predicate name. *)
type model

(* Computes the model, stratum by stratum, from the program's facts and rules; the strata come from Check.stratify of the same program. *)
val compute : Types.program -> Types.strata -> model

(* The distinct facts of a predicate in the model, each as its list of values; [] for a predicate with no facts. *)
val facts : model -> string -> Types.value list list
