(* Core types of the Datalog problem. *)
type value = Id of string | Int of int | Str of string
type term = Const of value | Var of string | Anon
type atom = { pred : string; args : term list }
type literal =
  | Pos of atom
  | Neg of atom
  | Eq of term * term
  | Neq of term * term
  | Lt of term * term
  | Le of term * term
type clause =
  | Fact of atom
  | Rule of atom * literal list
  | Query of atom
  | CountQuery of atom
type error = Parse | Arity | Undefined | Unsafe | Unstratifiable
type env = (string * value) list

(* Order of values: integers, then identifiers, then strings; strings compare by contents. *)
let compare_value a b =
  match a, b with
  | Int x, Int y -> compare x y
  | Int _, _ -> -1
  | _, Int _ -> 1
  | Id x, Id y -> String.compare x y
  | Id _, Str _ -> -1
  | Str _, Id _ -> 1
  | Str x, Str y -> String.compare x y
