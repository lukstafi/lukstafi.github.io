(** Parses a whole program; [Error ()] iff it violates sections 2 and 3. *)
val parse : string -> (Types.clause list, unit) result
