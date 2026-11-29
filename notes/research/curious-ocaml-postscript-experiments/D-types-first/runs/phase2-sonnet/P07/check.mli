(** The static error categories, in priority order. *)
type error = Arity | Undefined | Unsafe | Unstratifiable

(** Returns the highest-priority static error of a parsed program, if any. *)
val check : Ast.clause list -> error option

(** Spec text of a category, e.g. "arity". *)
val name : error -> string

(** For an error-free program, gives each predicate its (minimal) stratum number; unknown predicates give 0. *)
val stratify : Ast.clause list -> string -> int
