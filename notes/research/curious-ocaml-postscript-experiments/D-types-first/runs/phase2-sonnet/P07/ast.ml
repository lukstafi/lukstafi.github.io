type value = Int of int | Id of string | Str of string
type term = Const of value | Var of string | Anon
type atom = { pred : string; args : term list }
type literal = Pos of atom | Neg of atom | Eq of term * term | Neq of term * term | Lt of term * term | Le of term * term
type clause = Fact of atom | Rule of atom * literal list | Query of atom | Count of atom

let compare_value a b =
  match a, b with
  | Int x, Int y -> compare x y
  | Int _, Id _ -> -1
  | Id _, Int _ -> 1
  | Id _, Str _ -> -1
  | Str _, Int _ -> 1
  | Str _, Id _ -> 1
  | Id x, Id y -> String.compare x y
  | Str x, Str y -> String.compare x y

let string_of_value = function
  | Int n -> string_of_int n
  | Id s -> s
  | Str s ->
    let b = Buffer.create 16 in
    Buffer.add_char b '"';
    String.iter (fun c -> if c = '"' || c = '\\' then Buffer.add_char b '\\'; Buffer.add_char b c) s;
    Buffer.add_char b '"';
    Buffer.contents b

let string_of_term = function
  | Const v -> string_of_value v
  | Var s -> s
  | Anon -> "_"
