exception Parse_error
(* [program s] parses the whole input into clauses in order; raises Parse_error if sections 2-3 are violated. *)
val program : string -> Ast.clause list
