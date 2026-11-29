(* lexer.mli: splits the input bytes into tokens (SPEC section 2). *)

(* Tokenizes the whole input, left to right, longest token first; whitespace and comments are dropped; the result ends with EOF. Raises Types.Parse_error on any byte or token that SPEC section 2 rejects. *)
val tokenize : string -> Types.token list
