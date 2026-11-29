exception Parse_error
(* Raised when the source breaks the lexical or grammatical rules of sections 2 and 3. *)

val parse : string -> Types.program
(* The clauses of the source in order; raises Parse_error for any lexical or grammatical failure. *)
