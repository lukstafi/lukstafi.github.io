open Ast

let term_to_string = function
  | Var x -> x
  | Anon -> "_"
  | Const v -> Value.to_string v

let atom_to_string (a : atom) =
  match a.args with
  | [] -> a.pred
  | args -> a.pred ^ "(" ^ String.concat ", " (List.map term_to_string args) ^ ")"

let rec compare_tuples a b =
  match a, b with
  | [], [] -> 0
  | [], _ -> -1
  | _, [] -> 1
  | x :: xs, y :: ys ->
    let c = Value.compare x y in
    if c <> 0 then c else compare_tuples xs ys

let answer db (q : atom) =
  let header = "?- " ^ atom_to_string q ^ "." in
  let names = named_vars q.args in
  let facts = Db.facts_of db q.pred in
  if names = [] then begin
    let ok =
      List.exists
        (fun vals -> match Matcher.match_args [] q.args vals with Some _ -> true | None -> false)
        facts
    in
    [ header; (if ok then "yes" else "no") ]
  end
  else begin
    let tuples =
      List.filter_map
        (fun vals ->
           match Matcher.match_args [] q.args vals with
           | Some env -> Some (List.map (fun x -> Option.get (List.assoc_opt x env)) names)
           | None -> None)
        facts
    in
    let tuples = List.sort_uniq compare_tuples tuples in
    if tuples = [] then [ header; "no" ]
    else
      header
      :: List.map
        (fun tup ->
           String.concat ", "
             (List.map2 (fun x v -> x ^ " = " ^ Value.to_string v) names tup))
        tuples
  end
