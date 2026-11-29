(** [model p] computes the stratified model of an error-free program. *)
val model : Types.program -> Types.model
(** [answer m a] is the output lines (header included) for query atom [a] against [m]. *)
val answer : Types.model -> Types.atom -> string list
