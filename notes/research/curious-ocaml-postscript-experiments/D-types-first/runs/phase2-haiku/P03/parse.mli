exception Parse_error
(* [program s] is the clauses of the program text [s] in order; raises Parse_error on any lexical or grammatical fault. *)
val program : string -> Types.clause list
