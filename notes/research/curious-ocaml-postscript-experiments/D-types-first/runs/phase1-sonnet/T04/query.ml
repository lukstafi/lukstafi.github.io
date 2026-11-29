open Ast

let value_to_string = function Id s -> s | Int n -> string_of_int n

let term_to_string = function
  | Const v -> value_to_string v
  | Var x -> x
  | Anon -> "_"

let compare_value a b =
  match a, b with
  | Int x, Int y -> compare x y
  | Int _, Id _ -> -1
  | Id _, Int _ -> 1
  | Id x, Id y -> String.compare x y

let rec compare_tuple a b =
  match a, b with
  | [], [] -> 0
  | x :: xs, y :: ys -> let c = compare_value x y in if c <> 0 then c else compare_tuple xs ys
  | [], _ -> -1
  | _, [] -> 1

let answer m a =
  let header =
    "?- " ^ a.pred
    ^ (if a.args = [] then ""
       else "(" ^ String.concat ", " (List.map term_to_string a.args) ^ ")")
    ^ "." in
  let vars =
    List.fold_left (fun acc t -> match t with
        | Var x when not (List.mem x acc) -> acc @ [x]
        | _ -> acc) [] a.args in
  let tuples =
    List.filter_map (fun f ->
        match Eval.unify [] a.args f with
        | Some env -> Some (List.map (fun x -> List.assoc x env) vars)
        | None -> None) (Eval.facts m a.pred) in
  let tuples = List.sort_uniq compare_tuple tuples in
  let lines =
    if vars = [] then [if tuples = [] then "no" else "yes"]
    else if tuples = [] then ["no"]
    else List.map (fun t ->
        String.concat ", "
          (List.map2 (fun x v -> x ^ " = " ^ value_to_string v) vars t)) tuples in
  header :: lines
