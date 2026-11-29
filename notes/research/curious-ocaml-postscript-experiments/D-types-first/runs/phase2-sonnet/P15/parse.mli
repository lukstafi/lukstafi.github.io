exception Parse_error
(* [program s] returns the clauses of source text [s] in order, or raises Parse_error. *)
val program : string -> Types.clause list
