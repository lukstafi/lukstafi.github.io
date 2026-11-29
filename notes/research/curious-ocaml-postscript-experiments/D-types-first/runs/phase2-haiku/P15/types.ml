(* Core data types shared by all modules. *)
type value = Int of int | Sym of string | Str of string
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
  | Count of atom
type error_category = Parse | Arity | Undefined | Unsafe | Unstratifiable
exception Parse_error
