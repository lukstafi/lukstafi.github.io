(** Computation of the model (section 5). *)

val model : Ast.program -> Stratify.strata -> Db.t
(** The model: the program's facts closed under its rules, stratum by stratum. Assumes the program passed [Check.check]. *)
