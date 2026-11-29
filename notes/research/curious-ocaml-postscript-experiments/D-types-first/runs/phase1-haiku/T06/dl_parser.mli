(* Syntactic analysis: tokens to a program (SPEC section 3). *)

(* Parses the token array, which must end with EOF, into the list of clauses.
   Raises Types.Parse_error if the tokens do not match the grammar. *)
val parse : Types.token array -> Types.program
