(* Syntax (SPEC section 3). *)

(* [parse toks] is the list of clauses that [toks] form, in order; [Error ()] when they do not match the grammar, including a clause cut off by the end of the input. Does not check arity or safety. *)
val parse : Ast.token list -> (Ast.program, unit) result
