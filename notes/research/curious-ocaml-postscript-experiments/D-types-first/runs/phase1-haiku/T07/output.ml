open Types

let compare_value (a : value) (b : value) : int =
  match (a, b) with
  | Int x, Int y -> compare x y
  | Int _, Id _ -> -1
  | Id _, Int _ -> 1
  | Id x, Id y -> String.compare x y

let show_value = function Id s -> s | Int n -> string_of_int n

let show_term = function Const v -> show_value v | Var x -> x | Anon -> "_"

let normal_form (a : atom) : string =
  match a.args with
  | [] -> a.pred
  | args -> a.pred ^ "(" ^ String.concat ", " (List.map show_term args) ^ ")"

(* the named variables of the atom in order of first occurrence *)
let named_vars (args : term list) : string list =
  List.fold_left
    (fun acc t ->
      match t with
      | Var x when not (List.mem x acc) -> acc @ [ x ]
      | _ -> acc)
    [] args

(* the bindings of named variables under which a fact matches the query *)
let match_fact (args : term list) (fact : value list) : (string * value) list option =
  let rec go ts vs binds =
    match (ts, vs) with
    | [], [] -> Some binds
    | Anon :: ts, _ :: vs -> go ts vs binds
    | Const c :: ts, v :: vs -> if c = v then go ts vs binds else None
    | Var x :: ts, v :: vs -> (
      match List.assoc_opt x binds with
      | Some w -> if w = v then go ts vs binds else None
      | None -> go ts vs ((x, v) :: binds))
    | _ -> None
  in
  go args fact []

let compare_tuple (a : value list) (b : value list) : int =
  let rec go xs ys =
    match (xs, ys) with
    | [], [] -> 0
    | x :: xs, y :: ys ->
      let c = compare_value x y in
      if c <> 0 then c else go xs ys
    | _ -> 0
  in
  go a b

let answer_lines (m : Eval.model) (q : atom) : string list =
  let header = "?- " ^ normal_form q ^ "." in
  let vars = named_vars q.args in
  let matches = List.filter_map (match_fact q.args) (Eval.facts m q.pred) in
  if vars = [] then [ header; (if matches <> [] then "yes" else "no") ]
  else
    let tuples =
      List.map (fun binds -> List.map (fun x -> List.assoc x binds) vars) matches
      |> List.sort_uniq compare_tuple
    in
    if tuples = [] then [ header; "no" ]
    else
      header
      :: List.map
           (fun t ->
             String.concat ", "
               (List.map2 (fun x v -> x ^ " = " ^ show_value v) vars t))
           tuples
