type value =
  | Ident of string
  | Int of int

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

type rule = { head : atom; body : literal list }

type clause =
  | Fact of atom
  | Rule of rule
  | Query of atom

type program = clause list

exception Parse_error
