type value = Int of int | Id of string
type term = Const of value | Var of string | Anon
type atom = { pred : string; args : term list }
type literal = Pos of atom | Neg of atom | Eq of term * term | Neq of term * term
type clause = Fact of atom | Rule of atom * literal list | Query of atom

let compare_value a b =
  match a, b with
  | Int x, Int y -> compare x y
  | Int _, Id _ -> -1
  | Id _, Int _ -> 1
  | Id x, Id y -> String.compare x y

let string_of_value = function Int n -> string_of_int n | Id s -> s

let string_of_term = function
  | Const v -> string_of_value v
  | Var s -> s
  | Anon -> "_"
