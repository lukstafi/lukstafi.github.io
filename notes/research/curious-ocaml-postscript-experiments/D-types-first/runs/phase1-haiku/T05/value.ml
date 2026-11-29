type t =
  | Int of int
  | Ident of string

let compare a b =
  match (a, b) with
  | Int x, Int y -> Stdlib.compare x y
  | Ident x, Ident y -> String.compare x y
  | Int _, Ident _ -> -1
  | Ident _, Int _ -> 1

let equal a b = compare a b = 0

let to_string = function
  | Int n -> string_of_int n
  | Ident s -> s

let rec compare_tuple a b =
  match (a, b) with
  | [], [] -> 0
  | [], _ -> -1
  | _, [] -> 1
  | x :: xs, y :: ys ->
    let c = compare x y in
    if c <> 0 then c else compare_tuple xs ys
