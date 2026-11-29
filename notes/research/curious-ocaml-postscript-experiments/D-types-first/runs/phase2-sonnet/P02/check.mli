(* [check cs] is the first static error (parse excluded) in priority order Arity, Undefined, Unsafe, Unstratifiable, or None. *)
val check : Ast.clause list -> Ast.error option
(* [stratify cs] gives each predicate a stratum number per section 5; only valid for error-free programs. *)
val stratify : Ast.clause list -> (string, int) Hashtbl.t
