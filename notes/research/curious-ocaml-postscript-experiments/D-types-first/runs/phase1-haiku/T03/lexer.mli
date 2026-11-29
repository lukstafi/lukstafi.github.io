exception Lex_error
(* Raised by tokenize on a byte, token, or digit run (over 18 digits) that the lexical rules reject. *)

val tokenize : string -> Types.token list
(* All tokens of the source in order, with whitespace and comments dropped; raises Lex_error. *)
