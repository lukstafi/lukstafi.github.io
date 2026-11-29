open Ast

let clause_atoms = function
  | Fact a | Query a -> [ a ]
  | Rule r ->
      r.head
      :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) r.body

let has_arity_error p =
  let tbl = Hashtbl.create 16 in
  List.exists
    (fun a ->
      let n = List.length a.args in
      match Hashtbl.find_opt tbl a.pred with
      | None -> Hashtbl.add tbl a.pred n; false
      | Some m -> m <> n)
    (List.concat_map clause_atoms p)

let term_vars = function Var v -> [ v ] | _ -> []
let atom_vars a = List.concat_map term_vars a.args

let fact_unsafe a =
  List.exists (function Const _ -> false | Var _ | Anon -> true) a.args

let rule_unsafe r =
  let pos_vars =
    List.concat_map (function Pos a -> atom_vars a | _ -> []) r.body
  in
  let bound v = List.mem v pos_vars in
  let unbound vs = List.exists (fun v -> not (bound v)) vs in
  let cmp_terms = function
    | Eq (t1, t2) | Neq (t1, t2) -> [ t1; t2 ]
    | _ -> []
  in
  let anon_in_head = List.mem Anon r.head.args in
  let anon_in_cmp =
    List.exists
      (fun l -> List.exists (fun t -> t = Anon) (cmp_terms l))
      r.body
  in
  let head_unbound = unbound (atom_vars r.head) in
  let nonpos_unbound =
    List.exists
      (function
        | Neg a -> unbound (atom_vars a)
        | (Eq _ | Neq _) as l -> unbound (List.concat_map term_vars (cmp_terms l))
        | Pos _ -> false)
      r.body
  in
  anon_in_head || anon_in_cmp || head_unbound || nonpos_unbound

let has_unsafe p =
  List.exists
    (function
      | Fact a -> fact_unsafe a
      | Rule r -> rule_unsafe r
      | Query _ -> false)
    p

let stratify p =
  let edges =
    List.concat_map
      (function
        | Rule r ->
            List.filter_map
              (function
                | Pos a -> Some (r.head.pred, a.pred, false)
                | Neg a -> Some (r.head.pred, a.pred, true)
                | Eq _ | Neq _ -> None)
              r.body
        | Fact _ | Query _ -> [])
      p
  in
  let succ = Hashtbl.create 16 in
  List.iter
    (fun (h, q, _) ->
      let old = Option.value (Hashtbl.find_opt succ h) ~default:[] in
      Hashtbl.replace succ h (q :: old))
    edges;
  let succs n = Option.value (Hashtbl.find_opt succ n) ~default:[] in
  (* [reaches src dst]: dst is reachable from src along zero or more edges *)
  let reaches src dst =
    let seen = Hashtbl.create 16 in
    let rec dfs n =
      n = dst
      || ((not (Hashtbl.mem seen n))
         && begin
              Hashtbl.add seen n ();
              List.exists dfs (succs n)
            end)
    in
    dfs src
  in
  if List.exists (fun (h, q, neg) -> neg && reaches q h) edges then None
  else begin
    let s = Hashtbl.create 16 in
    let get n = Option.value (Hashtbl.find_opt s n) ~default:0 in
    let changed = ref true in
    while !changed do
      changed := false;
      List.iter
        (fun (h, q, neg) ->
          let need = get q + (if neg then 1 else 0) in
          if get h < need then begin
            Hashtbl.replace s h need;
            changed := true
          end)
        edges
    done;
    Some get
  end

let check p =
  if has_arity_error p then Error "arity"
  else if has_unsafe p then Error "unsafe"
  else
    match stratify p with
    | None -> Error "unstratifiable"
    | Some strata -> Ok strata
