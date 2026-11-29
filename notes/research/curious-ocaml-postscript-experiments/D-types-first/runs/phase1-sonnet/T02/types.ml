(* Core data types shared by all modules. *)
type value = Int of int | Sym of string
type term = Const of value | Var of string | Anon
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
type error_category = Parse | Arity | Unsafe | Unstratifiable
