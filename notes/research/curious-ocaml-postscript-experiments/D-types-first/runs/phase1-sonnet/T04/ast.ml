(* Core types of the Datalog problem. *)
type value = Id of string | Int of int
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
type error = Parse | Arity | Unsafe | Unstratifiable
type env = (string * value) list
