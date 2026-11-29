(* Model computation (SPEC section 5). *)

(* [model p s] is the model of [p] under stratification [s]: the facts of [p], then strata 0 to [s.top] in turn, each rule of a stratum applied until it adds nothing new. Assumes [p] passed all static checks. *)
val model : Ast.program -> Stratify.t -> Db.t
