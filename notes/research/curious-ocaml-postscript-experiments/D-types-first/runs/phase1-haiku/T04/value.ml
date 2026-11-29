open Ast

let compare a b =
  match (a, b) with
  | Int x, Int y -> Stdlib.compare x y
  | Id x, Id y -> Stdlib.compare x y
  | Int _, Id _ -> -1
  | Id _, Int _ -> 1

let to_string = function
  | Int n -> string_of_int n
  | Id s -> s
