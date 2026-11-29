type t =
  | Int of int
  | Ident of string

let compare a b =
  match a, b with
  | Int x, Int y -> Stdlib.compare x y
  | Int _, Ident _ -> -1
  | Ident _, Int _ -> 1
  | Ident x, Ident y -> String.compare x y

let equal a b = compare a b = 0

let to_string = function
  | Int n -> string_of_int n
  | Ident s -> s
