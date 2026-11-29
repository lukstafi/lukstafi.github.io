(** Tokens and the tokenizer (section 2). *)

type token =
  | LOWER of string   (** a lowercase word other than [not] *)
  | NOT               (** the reserved word [not] *)
  | UPPER of string   (** a named variable *)
  | ANON              (** [_] *)
  | INT of int        (** a decimal integer of at most 18 digits *)
  | LPAREN
  | RPAREN
  | COMMA
  | DOT
  | NECK              (** [:-] *)
  | QUERY             (** [?-] *)
  | EQ                (** [=] *)
  | NEQ               (** [!=] *)
  | EOF               (** always the last token *)

val tokenize : string -> (token list, string) result
(** Splits the whole input by longest match, skipping whitespace and comments. The list ends with [EOF].
    [Error msg] for any byte that starts no token, a bad [_] or an INT longer than 18 digits. *)
