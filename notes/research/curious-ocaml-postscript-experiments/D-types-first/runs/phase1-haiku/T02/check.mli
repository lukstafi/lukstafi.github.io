(* Static checks (SPEC.md section 4) and stratification (section 5). *)

(* True when some predicate name occurs with two different arities, counting facts, heads, body atoms and queries. *)
val has_arity_error : Ast.program -> bool

(* True when some fact has a variable, some rule head or comparison has "_", or some named variable of a rule's head, negated atom or comparison is absent from the rule's positive atoms. *)
val has_unsafe : Ast.program -> bool

(* Some stratification of the predicate names (stratum of a predicate, 0 for unknown names), or None when a negative dependency lies on a cycle. *)
val stratify : Ast.program -> (string -> int) option

(* Runs the checks in the priority order arity, unsafe, unstratifiable; Ok with the stratification, or Error with the category name "arity", "unsafe" or "unstratifiable". *)
val check : Ast.program -> ((string -> int), string) result
