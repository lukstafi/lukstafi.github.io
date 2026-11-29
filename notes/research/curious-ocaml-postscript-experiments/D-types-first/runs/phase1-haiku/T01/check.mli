(** Static checks of section 4. *)

val check : Ast.program -> (Stratify.strata, Ast.category) result
(** [Ok strata] when the program has no static error; otherwise [Error c] for the first category
    in the priority order [Arity], [Unsafe], [Unstratifiable]. Never reports [Parse]. *)
