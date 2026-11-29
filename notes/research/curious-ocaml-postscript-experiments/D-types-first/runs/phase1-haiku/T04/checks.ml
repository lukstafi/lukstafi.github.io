open Ast

let atoms_of_clause = function
  | Fact a | Query a -> [ a ]
  | Rule (h, body) ->
    h :: List.filter_map (function Atom a | Negated a -> Some a | _ -> None) body

let arity_ok prog =
  let seen = Hashtbl.create 16 in
  List.for_all
    (fun c ->
      List.for_all
        (fun a ->
          let k = List.length a.args in
          match Hashtbl.find_opt seen a.pred with
          | None -> Hashtbl.add seen a.pred k; true
          | Some k' -> k = k')
        (atoms_of_clause c))
    prog

let term_vars = function Var x -> [ x ] | Const _ | Wild -> []
let atom_vars a = List.concat_map term_vars a.args

let clause_safe = function
  | Query _ -> true
  | Fact a -> List.for_all (function Const _ -> true | Var _ | Wild -> false) a.args
  | Rule (h, body) ->
    let positive = List.concat_map (function Atom a -> atom_vars a | _ -> []) body in
    let bound x = List.mem x positive in
    let all_bound ts = List.for_all bound (List.concat_map term_vars ts) in
    let head_ok = (not (List.mem Wild h.args)) && all_bound h.args in
    let lit_ok = function
      | Atom _ -> true
      | Negated a -> all_bound a.args
      | Cmp_eq (t1, t2) | Cmp_neq (t1, t2) ->
        t1 <> Wild && t2 <> Wild && all_bound [ t1; t2 ]
    in
    head_ok && List.for_all lit_ok body

let safe prog = List.for_all clause_safe prog
