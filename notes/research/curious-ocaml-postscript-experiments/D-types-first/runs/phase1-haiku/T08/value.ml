type t =
  | Int of int
  | Id of string

let compare a b =
  match a, b with
  | Int x, Int y -> Stdlib.compare x y
  | Id x, Id y -> String.compare x y
  | Int _, Id _ -> -1
  | Id _, Int _ -> 1

let equal a b = compare a b = 0

let to_string = function
  | Int n -> string_of_int n
  | Id s -> s
