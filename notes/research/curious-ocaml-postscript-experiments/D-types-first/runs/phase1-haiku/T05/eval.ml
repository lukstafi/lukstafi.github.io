let const_value = function
  | Syntax.Const v -> v
  | Syntax.Var _ | Syntax.Anon -> invalid_arg "Eval.const_value: fact is not ground"

(* One pass over the rule's instances; true iff some new fact was added. *)
let apply_rule db (r : Syntax.rule) =
  let added = ref false in
  let fire s =
    let vals =
      List.map
        (fun t ->
          match Join.term_value s t with
          | Some v -> v
          | None -> invalid_arg "Eval.apply_rule: unsafe head")
        r.Syntax.head.Syntax.args
    in
    if Db.add db r.Syntax.head.Syntax.pred vals then added := true
  in
  let cmp_holds s t1 op t2 =
    match (Join.term_value s t1, Join.term_value s t2) with
    | Some a, Some b -> (
      match op with
      | Syntax.Eq -> Value.equal a b
      | Syntax.Neq -> not (Value.equal a b))
    | _ -> invalid_arg "Eval.apply_rule: unsafe comparison"
  in
  (* Negations and comparisons run after all positive atoms, when their variables are bound. *)
  let others = List.filter (function Syntax.Pos _ -> false | _ -> true) r.Syntax.body in
  let rec check s = function
    | [] -> fire s
    | Syntax.Pos _ :: rest -> check s rest
    | Syntax.Neg a :: rest -> if Join.no_match db s a then check s rest
    | Syntax.Cmp (t1, op, t2) :: rest -> if cmp_holds s t1 op t2 then check s rest
  in
  let rec solve s = function
    | [] -> check s others
    | Syntax.Pos a :: rest -> List.iter (fun s' -> solve s' rest) (Join.extend db s a)
    | _ :: rest -> solve s rest
  in
  solve Join.empty r.Syntax.body;
  !added

let model prog strata =
  let db = Db.create () in
  List.iter
    (function
      | Syntax.Fact a -> ignore (Db.add db a.Syntax.pred (List.map const_value a.Syntax.args))
      | Syntax.Rule _ | Syntax.Query _ -> ())
    prog;
  let rules = List.filter_map (function Syntax.Rule r -> Some r | _ -> None) prog in
  for i = 0 to Analysis.top strata do
    let mine =
      List.filter (fun (r : Syntax.rule) -> Analysis.level strata r.Syntax.head.Syntax.pred = i) rules
    in
    let changed = ref true in
    while !changed do
      changed := false;
      List.iter (fun r -> if apply_rule db r then changed := true) mine
    done
  done;
  db
