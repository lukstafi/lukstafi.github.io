(* Lexical tokens and the tokenizer (SPEC.md section 2). *)

(* A token; spaces, tabs, line feeds, carriage returns and comments are dropped. *)
type token =
  | LOWER of string   (* a lowercase word, not "not" *)
  | NOT               (* the reserved word "not" *)
  | UPPER of string   (* a named variable *)
  | ANON              (* "_" *)
  | INT of int        (* a digit sequence of at most 18 digits, as a value *)
  | LPAREN
  | RPAREN
  | COMMA
  | DOT
  | TURNSTILE         (* ":-" *)
  | QUERY_OPEN        (* "?-" *)
  | EQ                (* "=" *)
  | NEQ               (* "!=" *)
  | EOF               (* always the last token *)

(* Splits the whole input into tokens, longest match first; raises Ast.Parse_error on an illegal byte, a "_" followed by a letter, digit or "_", or an INT of more than 18 digits. *)
val tokenize : string -> token list
