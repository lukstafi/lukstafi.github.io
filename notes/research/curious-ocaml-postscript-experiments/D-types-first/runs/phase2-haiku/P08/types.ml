type value = Int of int | Id of string | Str of string
type term = Const of value | Var of string | Anon
type atom = { pred : string; args : term list }
type literal =
  | Pos of atom | Neg of atom
  | Eq of term * term | Neq of term * term
  | Lt of term * term | Le of term * term
type clause = Fact of atom | Rule of atom * literal list | Query of atom
            | CountQuery of atom
type program = clause list
type tuple = value list
type relation = { set : (tuple, unit) Hashtbl.t; mutable rows : tuple list }
type model = (string, relation) Hashtbl.t
type static_error = Parse | Arity | Undefined | Unsafe | Unstratifiable
