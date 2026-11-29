(** A computed model: the set of ground facts per predicate. *)
type db

(** Computes the model of an error-free program given its stratification. *)
val model : Ast.clause list -> (string -> int) -> db

(** Answers one ordinary query against the model: header line followed by answer lines. *)
val answer : db -> Ast.atom -> string list

(** Answers one counting query against the model: header line and the count line. *)
val count_answer : db -> Ast.atom -> string list
