(** Answers to queries (section 6). *)

val answer : Db.t -> Ast.atom -> string list
(** The output lines for one query against the model: the header [?- ...] followed by the answer lines,
    without line feeds. *)
