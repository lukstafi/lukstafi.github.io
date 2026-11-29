(* Operations on ground values and tuples: see value.mli. *)

open Types

let compare a b =
  match a, b with
  | Int x, Int y -> Int.compare x y
  | Int _, Ident _ -> -1
  | Ident _, Int _ -> 1
  | Ident x, Ident y -> String.compare x y

let equal a b = compare a b = 0

let rec compare_tuple xs ys =
  match xs, ys with
  | [], [] -> 0
  | [], _ :: _ -> -1
  | _ :: _, [] -> 1
  | x :: xs', y :: ys' ->
    let c = compare x y in
    if c <> 0 then c else compare_tuple xs' ys'

let to_string = function
  | Int n -> string_of_int n
  | Ident s -> s
