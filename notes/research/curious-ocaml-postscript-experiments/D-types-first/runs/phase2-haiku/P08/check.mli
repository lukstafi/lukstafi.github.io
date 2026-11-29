(** [errors p] is the first applicable static error category of [p] (arity, undefined, unsafe, unstratifiable), or None. *)
val errors : Types.program -> Types.static_error option
(** [strata p] assigns each predicate a stratum number; valid only for error-free programs. *)
val strata : Types.program -> (string, int) Hashtbl.t
