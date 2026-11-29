let term_str = function
  | Syntax.Const v -> Value.to_string v
  | Syntax.Var x -> x
  | Syntax.Anon -> "_"

let atom_str (a : Syntax.atom) =
  match a.Syntax.args with
  | [] -> a.Syntax.pred
  | args -> a.Syntax.pred ^ "(" ^ String.concat ", " (List.map term_str args) ^ ")"

(* Distinct named variables in order of first occurrence. *)
let named_vars (a : Syntax.atom) =
  List.fold_left
    (fun acc t ->
      match t with
      | Syntax.Var x when not (List.mem x acc) -> acc @ [ x ]
      | _ -> acc)
    [] a.Syntax.args

let render db (q : Syntax.atom) =
  let header = "?- " ^ atom_str q ^ "." in
  let substs = Join.extend db Join.empty q in
  match named_vars q with
  | [] -> [ header; (if substs <> [] then "yes" else "no") ]
  | named ->
    let value_of s x =
      match Join.lookup s x with
      | Some v -> v
      | None -> invalid_arg "Query.render: unbound named variable"
    in
    let tuples = List.map (fun s -> List.map (value_of s) named) substs in
    let sorted = List.sort_uniq Value.compare_tuple tuples in
    if sorted = [] then [ header; "no" ]
    else
      header
      :: List.map
           (fun tup ->
             String.concat ", "
               (List.map2 (fun x v -> x ^ " = " ^ Value.to_string v) named tup))
           sorted
