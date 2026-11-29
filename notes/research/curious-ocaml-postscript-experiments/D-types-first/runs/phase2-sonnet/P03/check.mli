(* [check cs] is the first static error (arity, unsafe, unstratifiable priority) of the program, or None. *)
val check : Types.clause list -> Types.error option
(* [strata cs] gives each predicate a stratum number; valid only for programs with no static error. *)
val strata : Types.clause list -> string -> int
