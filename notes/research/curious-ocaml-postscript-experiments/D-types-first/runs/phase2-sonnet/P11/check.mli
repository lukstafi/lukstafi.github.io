(* Static checks (arity, unsafe, unstratifiable, in priority order); Ok gives a stratification
   with every predicate of the program assigned a stratum. *)
val program : Types.clause list -> (Types.strata, Types.error_category) result
