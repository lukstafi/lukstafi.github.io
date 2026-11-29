(* Ok when no fact has a variable, no rule head, comparison or variable breaks SPEC section 4's safety conditions; Error "unsafe" otherwise. *)
val check : Ast.program -> (unit, string) result
