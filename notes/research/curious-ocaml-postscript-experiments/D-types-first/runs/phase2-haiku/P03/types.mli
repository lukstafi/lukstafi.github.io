type value = Int of int | Id of string | Str of string
type term = Const of value | Var of string | Anon
type atom = { pred : string; args : term list }
type cop = CEq | CNeq | CLt | CLe
type literal =
  | Pos of atom
  | Neg of atom
  | Cmp of cop * term * term
type clause =
  | Fact of atom
  | Rule of atom * literal list
  | Query of atom
  | CountQuery of atom
type error = Parse | Arity | Undefined | Unsafe | Unstratifiable
