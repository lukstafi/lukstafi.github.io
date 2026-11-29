(** Assignments of values to named variables, and matching of term lists against tuples (section 5). *)

type subst = Value.t Ast.SMap.t
(** An assignment θ of values to named variables. *)

val term_value : subst -> Ast.term -> Value.t option
(** The value of a constant, or of a named variable bound by [θ]; [None] for an unbound variable or for [_]. *)

val match_args : subst -> Ast.term list -> Db.tuple -> subst option
(** [match_args θ ts tu] extends [θ] so that every non-[_] term of [ts] takes the value at its position in [tu];
    a named variable already bound must keep its value. [None] when no extension exists, including a length mismatch. *)

val instantiate : subst -> Ast.term list -> Db.tuple option
(** The tuple of values of [ts] under [θ]; [None] if some term is [_] or an unbound variable. *)
