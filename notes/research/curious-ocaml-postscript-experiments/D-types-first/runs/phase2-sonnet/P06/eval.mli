(** The model: for each predicate, its distinct fact tuples. *)
type model
(** Computes the model of an error-free program, stratum by stratum. *)
val model : Types.clause list -> model
(** The output lines (header and answers) for one query against a model. *)
val answer : ?count:bool -> model -> Types.atom -> string list
