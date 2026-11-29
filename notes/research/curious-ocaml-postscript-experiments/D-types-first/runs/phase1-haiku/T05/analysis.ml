type stratification = {
  table : (string, int) Hashtbl.t;
  top_level : int;
}

let level s p = match Hashtbl.find_opt s.table p with Some n -> n | None -> 0

let top s = s.top_level

let body_atoms lits =
  List.filter_map (function Syntax.Pos a | Syntax.Neg a -> Some a | Syntax.Cmp _ -> None) lits

let all_atoms prog =
  List.concat_map
    (function
      | Syntax.Fact a | Syntax.Query a -> [ a ]
      | Syntax.Rule r -> r.Syntax.head :: body_atoms r.Syntax.body)
    prog

let check_arity prog =
  let seen = Hashtbl.create 16 in
  List.for_all
    (fun (a : Syntax.atom) ->
      let n = List.length a.Syntax.args in
      match Hashtbl.find_opt seen a.Syntax.pred with
      | Some m -> m = n
      | None ->
        Hashtbl.replace seen a.Syntax.pred n;
        true)
    (all_atoms prog)

let var_name = function Syntax.Var x -> Some x | _ -> None
let is_anon = function Syntax.Anon -> true | _ -> false
let is_var_or_anon = function Syntax.Var _ | Syntax.Anon -> true | Syntax.Const _ -> false

let rule_safe (r : Syntax.rule) =
  let lits = r.Syntax.body in
  let positive = List.filter_map (function Syntax.Pos a -> Some a | _ -> None) lits in
  let bound =
    List.concat_map (fun (a : Syntax.atom) -> List.filter_map var_name a.Syntax.args) positive
  in
  let head_terms = r.Syntax.head.Syntax.args in
  let cmp_terms = List.concat_map (function Syntax.Cmp (t1, _, t2) -> [ t1; t2 ] | _ -> []) lits in
  let neg_terms = List.concat_map (function Syntax.Neg a -> a.Syntax.args | _ -> []) lits in
  let anon_in_head_or_cmp = List.exists is_anon head_terms || List.exists is_anon cmp_terms in
  let needed = List.filter_map var_name (head_terms @ cmp_terms @ neg_terms) in
  (not anon_in_head_or_cmp) && List.for_all (fun x -> List.mem x bound) needed

let clause_safe = function
  | Syntax.Fact a -> not (List.exists is_var_or_anon a.Syntax.args)
  | Syntax.Query _ -> true
  | Syntax.Rule r -> rule_safe r

let check_safety prog = List.for_all clause_safe prog

let stratify prog =
  let level_tbl = Hashtbl.create 16 in
  List.iter
    (fun (a : Syntax.atom) -> Hashtbl.replace level_tbl a.Syntax.pred 0)
    (all_atoms prog);
  let n = Hashtbl.length level_tbl in
  (* edges (head, body predicate, negative?) *)
  let edges =
    List.concat_map
      (function
        | Syntax.Rule r ->
          let h = r.Syntax.head.Syntax.pred in
          List.filter_map
            (function
              | Syntax.Pos a -> Some (h, a.Syntax.pred, false)
              | Syntax.Neg a -> Some (h, a.Syntax.pred, true)
              | Syntax.Cmp _ -> None)
            r.Syntax.body
        | _ -> [])
      prog
  in
  let ok = ref true in
  let changed = ref true in
  while !changed && !ok do
    changed := false;
    List.iter
      (fun (h, q, neg) ->
        if !ok then begin
          let need = Hashtbl.find level_tbl q + if neg then 1 else 0 in
          if need > n then ok := false
          else if Hashtbl.find level_tbl h < need then begin
            Hashtbl.replace level_tbl h need;
            changed := true
          end
        end)
      edges
  done;
  if !ok then
    Some
      {
        table = level_tbl;
        top_level = Hashtbl.fold (fun _ v acc -> max v acc) level_tbl 0;
      }
  else None

let check prog =
  if not (check_arity prog) then Error Syntax.Arity
  else if not (check_safety prog) then Error Syntax.Unsafe
  else
    match stratify prog with
    | None -> Error Syntax.Unstratifiable
    | Some s -> Ok s
