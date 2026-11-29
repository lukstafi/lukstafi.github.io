(* The facts one clause derives from db under SPEC section 5: for a rule, every head instance whose body holds, with negation judged against db; [] for a fact or query. *)
val derive : Db.t -> Ast.clause -> Db.fact list

(* The model: the program's facts, plus the rules run stratum by stratum to a fixpoint. Queries are ignored. *)
val model : Ast.program -> Stratify.strata -> Db.t
