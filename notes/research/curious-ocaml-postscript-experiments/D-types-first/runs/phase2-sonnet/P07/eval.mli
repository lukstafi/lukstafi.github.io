(** A computed model: the set of ground facts per predicate. *)
type db

(** Computes the model of an error-free program given its stratification. *)
val model : Ast.clause list -> (string -> int) -> db

(** Answers one query against the model: header line followed by answer lines. *)
val answer : db -> Ast.atom -> string list

val answer_count : db -> Ast.atom -> string list
