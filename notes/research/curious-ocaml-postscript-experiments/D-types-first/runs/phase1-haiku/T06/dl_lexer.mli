(* Lexical analysis of the program text (SPEC section 2). *)

(* Splits the whole input into tokens, longest match first, skipping whitespace
   and comments; the result ends with EOF. Raises Types.Parse_error on any byte
   or token that the lexical rules reject. *)
val tokenize : string -> Types.token array
