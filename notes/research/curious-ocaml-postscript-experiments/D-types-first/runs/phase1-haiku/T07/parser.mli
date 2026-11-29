(* parser.mli: builds clauses from tokens (SPEC section 3). *)

(* Lexes and parses a whole source text into its clauses in source order; raises Types.Parse_error if the text is not a program (including a clause cut off at the end). *)
val parse : string -> Types.program
