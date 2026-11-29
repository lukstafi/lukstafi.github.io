module SMap = Map.Make (String)

type term =
  | Id of string
  | Num of int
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

let category_name = function
  | Parse -> "parse"
  | Arity -> "arity"
  | Unsafe -> "unsafe"
  | Unstratifiable -> "unstratifiable"
