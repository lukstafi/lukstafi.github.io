(* Computation of the model (SPEC 5). *)

(* The model of the program: its facts together with every fact derived by its rules,
   computed stratum by stratum with the given stratification. *)
val model : Syntax.program -> Analysis.stratification -> Db.t
