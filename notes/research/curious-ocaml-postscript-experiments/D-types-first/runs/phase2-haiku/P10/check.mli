(** Static checks in priority order arity, unsafe, unstratifiable; on success yields a stratification. *)
val check : Types.program -> (Types.strata, Types.error) result
