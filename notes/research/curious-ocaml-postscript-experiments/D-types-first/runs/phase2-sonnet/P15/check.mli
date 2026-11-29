(* [errors cs] is the first-priority static error category of the program, if any. *)
val errors : Types.clause list -> Types.error_category option
(* [strata cs] maps each predicate name to its stratum number (least stratification); assumes no static error. *)
val strata : Types.clause list -> (string, int) Hashtbl.t
