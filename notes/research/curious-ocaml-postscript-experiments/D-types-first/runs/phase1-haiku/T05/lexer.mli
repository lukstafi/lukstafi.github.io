(* Lexical analysis (SPEC 2). *)

(* A token. Int carries the value of a digit sequence of at most 18 digits. *)
type token =
  | Lower of string  (* LOWER: a predicate name or identifier constant *)
  | Not              (* the reserved word not *)
  | Upper of string  (* UPPER: a named variable *)
  | Anon             (* the anonymous variable _ *)
  | Int of int       (* INT: decimal digits *)
  | Lparen           (* ( *)
  | Rparen           (* ) *)
  | Comma            (* , *)
  | Dot              (* . *)
  | Colon_dash       (* :- *)
  | Query_dash       (* ?- *)
  | Eq               (* = *)
  | Neq              (* != *)
  | Eof              (* end of input; always the last token of a successful tokenization *)

(* Splits the input into tokens, skipping whitespace and comments, taking the longest token
   at each position. Error on any byte or sequence that is no token. *)
val tokenize : string -> (token array, string) result
