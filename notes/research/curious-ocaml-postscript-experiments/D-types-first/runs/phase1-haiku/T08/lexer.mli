(* The tokens of SPEC section 2. *)
type token =
  | LOWER of string  (* a lowercase word other than not *)
  | NOT  (* the reserved word not *)
  | UPPER of string  (* a named variable *)
  | ANON  (* _ alone *)
  | INT of int  (* a digit sequence of at most 18 digits, as a value *)
  | LPAREN
  | RPAREN
  | COMMA
  | DOT
  | COLON_DASH  (* :- *)
  | QUERY_DASH  (* ?- *)
  | EQ  (* = *)
  | NEQ  (* != *)

(* Splits the input into tokens, longest match first, skipping whitespace and comments; Error with a message on any byte or sequence that begins no legal token. *)
val tokenize : string -> (token list, string) result
