(** The model: for each predicate, its distinct fact tuples. *)
type model
(** Computes the model of an error-free program, stratum by stratum. *)
val model : Types.clause list -> model
(** The output lines (header and answers) for one query against a model. *)
val answer : model -> Types.atom -> string list
(** The output lines (header and count line) for one counting query. *)
val count_answer : model -> Types.atom -> string list
