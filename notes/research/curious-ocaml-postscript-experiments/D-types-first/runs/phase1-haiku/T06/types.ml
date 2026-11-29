(* Data of the Datalog interpreter: see types.mli. *)

type token =
  | LOWER of string
  | NOT
  | UPPER of string
  | ANON
  | INT of int
  | LPAREN
  | RPAREN
  | COMMA
  | DOT
  | COLONDASH
  | QUERY
  | EQ
  | NEQ
  | EOF

type value =
  | Int of int
  | Ident of string

type term =
  | Const of value
  | Var of string
  | Anon

type atom = { pred : string; args : term list }

type literal =
  | Pos of atom
  | Neg of atom
  | Eq of term * term
  | Neq of term * term

type clause =
  | Fact of atom
  | Rule of atom * literal list
  | Query of atom

type program = clause list

type category =
  | Parse
  | Arity
  | Unsafe
  | Unstratifiable

exception Parse_error
