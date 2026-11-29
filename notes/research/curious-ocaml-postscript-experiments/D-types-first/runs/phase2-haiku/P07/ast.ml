type value = Int of int | Id of string | Str of string
type term = Const of value | Var of string | Anon
type atom = { pred : string; args : term list }
type literal =
  | Pos of atom | Neg of atom
  | Eq of term * term | Neq of term * term
  | Lt of term * term | Le of term * term
type clause = Fact of atom | Rule of atom * literal list | Query of atom | CountQuery of atom

(* integers, then identifiers, then strings *)
let rank = function Int _ -> 0 | Id _ -> 1 | Str _ -> 2

let compare_value a b =
  match a, b with
  | Int x, Int y -> compare x y
  | Id x, Id y -> String.compare x y
  | Str x, Str y -> String.compare x y
  | _ -> compare (rank a) (rank b)

let quote_string s =
  let b = Buffer.create (String.length s + 2) in
  Buffer.add_char b '"';
  String.iter
    (fun c ->
       match c with
       | '"' -> Buffer.add_string b "\\\""
       | '\\' -> Buffer.add_string b "\\\\"
       | c -> Buffer.add_char b c)
    s;
  Buffer.add_char b '"';
  Buffer.contents b

let string_of_value = function
  | Int n -> string_of_int n
  | Id s -> s
  | Str s -> quote_string s

let string_of_term = function
  | Const v -> string_of_value v
  | Var s -> s
  | Anon -> "_"
