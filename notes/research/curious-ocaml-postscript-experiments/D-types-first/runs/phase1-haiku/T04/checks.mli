(* Static checks other than syntax and stratification (SPEC section 4). *)

(* [arity_ok p] is true when every predicate name in [p] (facts, heads, body atoms, queries) occurs with one number of arguments throughout. *)
val arity_ok : Ast.program -> bool

(* [safe p] is true when no fact has a variable, no head or comparison has [_], and every named variable of a rule's head, negated atom or comparison occurs in a positive body atom of that rule. *)
val safe : Ast.program -> bool
