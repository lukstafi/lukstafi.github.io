(* Lexical analysis (SPEC section 2). *)

(* [tokenize s] is the token sequence of [s], each token the longest possible at its position, skipping whitespace and comments; [Error ()] on a byte or token that is not valid (including [_] followed by a letter, digit or [_], and an integer of more than 18 digits). *)
val tokenize : string -> (Ast.token list, unit) result
