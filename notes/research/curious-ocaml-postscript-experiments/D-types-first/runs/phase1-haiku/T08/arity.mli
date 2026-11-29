(* Ok when every predicate name keeps one arity across all atoms; Error "arity" otherwise. *)
val check : Ast.program -> (unit, string) result
