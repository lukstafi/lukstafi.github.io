(* Shared vocabulary of the problem. *)
type value = Int of int | Id of string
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
type program = clause list
type error = Parse | Arity | Unsafe | Unstratifiable
(* A stratification: predicate name -> stratum number (unknown names: 0). *)
type strata = string -> int
