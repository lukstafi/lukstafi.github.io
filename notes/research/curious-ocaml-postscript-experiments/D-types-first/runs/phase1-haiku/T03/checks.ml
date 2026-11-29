open Types

let atoms_of_clause = function
  | Fact a | Query a -> [ a ]
  | Rule (h, body) ->
      h :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) body

let rule_parts = function
  | Rule (h, body) -> Some (h, body)
  | _ -> None

(* Each dependency edge from a head predicate to a body predicate, with negation flag. *)
let dep_edges prog =
  List.concat_map
    (fun cl ->
      match rule_parts cl with
      | None -> []
      | Some (h, body) ->
          List.filter_map
            (function
              | Pos a -> Some (h.pred, a.pred, false)
              | Neg a -> Some (h.pred, a.pred, true)
              | _ -> None)
            body)
    prog

let arity_error prog =
  let tbl = Hashtbl.create 16 in
  let bad = ref false in
  List.iter
    (fun cl ->
      List.iter
        (fun a ->
          let n = List.length a.args in
          match Hashtbl.find_opt tbl a.pred with
          | None -> Hashtbl.add tbl a.pred n
          | Some m -> if m <> n then bad := true)
        (atoms_of_clause cl))
    prog;
  !bad

let named_vars terms = List.filter_map (function Var v -> Some v | _ -> None) terms
let has_anon terms = List.exists (fun t -> t = Anon) terms

let unsafe_rule h body =
  let pos_atoms = List.filter_map (function Pos a -> Some a | _ -> None) body in
  let bound = List.concat_map (fun a -> named_vars a.args) pos_atoms in
  let needed =
    named_vars h.args
    @ List.concat_map
        (function
          | Neg a -> named_vars a.args
          | Eq (t1, t2) | Neq (t1, t2) -> named_vars [ t1; t2 ]
          | Pos _ -> [])
        body
  in
  has_anon h.args
  || List.exists
       (function Eq (t1, t2) | Neq (t1, t2) -> has_anon [ t1; t2 ] | _ -> false)
       body
  || List.exists (fun v -> not (List.mem v bound)) needed

let unsafe_error prog =
  List.exists
    (function
      | Fact a -> List.exists (function Var _ | Anon -> true | Const _ -> false) a.args
      | Rule (h, body) -> unsafe_rule h body
      | Query _ -> false)
    prog

let reaches edges src dst =
  let seen = Hashtbl.create 16 in
  let succs x = List.filter_map (fun (h, q, _) -> if h = x then Some q else None) edges in
  let rec dfs x =
    if x = dst then true
    else if Hashtbl.mem seen x then false
    else begin
      Hashtbl.add seen x ();
      List.exists dfs (succs x)
    end
  in
  dfs src

let unstratifiable_error prog =
  let edges = dep_edges prog in
  List.exists (fun (h, q, neg) -> neg && reaches edges q h) edges

let first_static_error prog =
  if arity_error prog then Some Arity
  else if unsafe_error prog then Some Unsafe
  else if unstratifiable_error prog then Some Unstratifiable
  else None

let strata prog =
  let s = Hashtbl.create 16 in
  List.iter
    (fun cl -> List.iter (fun a -> Hashtbl.replace s a.pred 0) (atoms_of_clause cl))
    prog;
  let edges = dep_edges prog in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter
      (fun (h, q, neg) ->
        let need = Hashtbl.find s q + if neg then 1 else 0 in
        if Hashtbl.find s h < need then begin
          Hashtbl.replace s h need;
          changed := true
        end)
      edges
  done;
  s
