(* Parse a whole program text; Error Parse on any lexical or grammatical fault. *)
val program : string -> (Types.clause list, Types.error_category) result
