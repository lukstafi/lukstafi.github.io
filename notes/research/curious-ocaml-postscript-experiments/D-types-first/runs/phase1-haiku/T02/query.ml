open Ast

let compare_value a b =
  match (a, b) with
  | Int x, Int y -> compare x y
  | Int _, Ident _ -> -1
  | Ident _, Int _ -> 1
  | Ident x, Ident y -> String.compare x y

let show_value = function Int n -> string_of_int n | Ident s -> s

let rec compare_tuple a b =
  match (a, b) with
  | x :: xs, y :: ys ->
      let c = compare_value x y in
      if c <> 0 then c else compare_tuple xs ys
  | _ -> 0

let show_term = function
  | Const v -> show_value v
  | Var x -> x
  | Anon -> "_"

let header (q : atom) =
  if q.args = [] then "?- " ^ q.pred ^ "."
  else
    "?- " ^ q.pred ^ "("
    ^ String.concat ", " (List.map show_term q.args)
    ^ ")."

(* Distinct named variables in order of first occurrence. *)
let named_vars (q : atom) =
  List.fold_left
    (fun acc t ->
      match t with
      | Var x when not (List.mem x acc) -> acc @ [ x ]
      | Var _ | Const _ | Anon -> acc)
    [] q.args

(* Substitution from one fact, as in Eval.unify. *)
let rec unify theta terms vals =
  match (terms, vals) with
  | [], [] -> Some theta
  | t :: ts, v :: vs -> (
      match t with
      | Const c -> if c = v then unify theta ts vs else None
      | Anon -> unify theta ts vs
      | Var x -> (
          match List.assoc_opt x theta with
          | Some w -> if w = v then unify theta ts vs else None
          | None -> unify ((x, v) :: theta) ts vs))
  | _ -> None

let answer db (q : atom) =
  let vars = named_vars q in
  let matches =
    List.filter_map (fun vals -> unify [] q.args vals) (Eval.facts db q.pred)
  in
  let body =
    if vars = [] then [ (if matches = [] then "no" else "yes") ]
    else
      let tuples =
        List.map (fun th -> List.map (fun x -> List.assoc x th) vars) matches
      in
      let tuples = List.sort_uniq compare_tuple tuples in
      if tuples = [] then [ "no" ]
      else
        List.map
          (fun tuple ->
            String.concat ", "
              (List.map2
                 (fun x v -> x ^ " = " ^ show_value v)
                 vars tuple))
          tuples
  in
  header q :: body
