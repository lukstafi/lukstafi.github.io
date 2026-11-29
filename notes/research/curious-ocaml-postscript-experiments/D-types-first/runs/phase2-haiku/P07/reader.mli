(** Raised on any lexical or grammatical error. *)
exception Parse_error

(** Parses a whole program; raises Parse_error if sections 2-3 of the spec are violated. *)
val parse : string -> Ast.clause list
