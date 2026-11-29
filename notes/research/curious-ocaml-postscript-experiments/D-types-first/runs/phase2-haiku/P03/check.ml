open Types

let atoms_of cs =
  List.concat_map (function
    | Fact a | Query a | CountQuery a -> [a]
    | Rule (h, b) ->
      h :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) b) cs

let arity_error cs =
  let tbl = Hashtbl.create 16 in
  List.exists (fun a ->
    let n = List.length a.args in
    match Hashtbl.find_opt tbl a.pred with
    | None -> Hashtbl.add tbl a.pred n; false
    | Some m -> m <> n) (atoms_of cs)

(* Every predicate with a fact or a rule head is defined; a body or query
   atom over any other predicate is undefined. *)
let undefined_error cs =
  let defined = Hashtbl.create 16 in
  List.iter (function
    | Fact a | Rule (a, _) -> Hashtbl.replace defined a.pred ()
    | Query _ | CountQuery _ -> ()) cs;
  let body_atoms = List.concat_map (function
    | Rule (_, b) -> List.filter_map (function Pos a | Neg a -> Some a | Cmp _ -> None) b
    | _ -> []) cs in
  let query_atoms = List.filter_map (function
    | Query a | CountQuery a -> Some a | _ -> None) cs in
  List.exists (fun a -> not (Hashtbl.mem defined a.pred)) (body_atoms @ query_atoms)

let vars_of_terms ts = List.filter_map (function Var v -> Some v | _ -> None) ts
let has_anon ts = List.exists (fun t -> t = Anon) ts

let rule_unsafe h body =
  let pos = List.concat_map (function Pos a -> vars_of_terms a.args | _ -> []) body in
  let needed =
    vars_of_terms h.args
    @ List.concat_map (function
        | Neg a -> vars_of_terms a.args
        | Cmp (_, a, b) -> vars_of_terms [a; b]
        | Pos _ -> []) body in
  has_anon h.args
  || List.exists (function Cmp (_, a, b) -> has_anon [a; b] | _ -> false) body
  || List.exists (fun v -> not (List.mem v pos)) needed

let unsafe cs =
  List.exists (function
    | Fact a -> a.args <> [] && (has_anon a.args || vars_of_terms a.args <> [])
    | Rule (h, b) -> rule_unsafe h b
    | Query _ | CountQuery _ -> false) cs

(* edges: (h, q, negative) *)
let edges cs =
  List.concat_map (function
    | Rule (h, b) ->
      List.filter_map (function
        | Pos a -> Some (h.pred, a.pred, false)
        | Neg a -> Some (h.pred, a.pred, true)
        | Cmp _ -> None) b
    | _ -> []) cs

let unstrat cs =
  let es = edges cs in
  let adj = Hashtbl.create 16 in
  List.iter (fun (h, q, _) -> Hashtbl.add adj h q) es;
  let reaches src dst =
    let seen = Hashtbl.create 16 in
    let rec go x =
      x = dst || (not (Hashtbl.mem seen x) &&
                  (Hashtbl.add seen x (); List.exists go (Hashtbl.find_all adj x))) in
    go src in
  List.exists (fun (h, q, neg) -> neg && reaches q h) es

let check cs =
  if arity_error cs then Some Arity
  else if undefined_error cs then Some Undefined
  else if unsafe cs then Some Unsafe
  else if unstrat cs then Some Unstratifiable
  else None

let strata cs =
  let es = edges cs in
  let tbl = Hashtbl.create 16 in
  let get p = try Hashtbl.find tbl p with Not_found -> 0 in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, neg) ->
      let need = get q + (if neg then 1 else 0) in
      if get h < need then (Hashtbl.replace tbl h need; changed := true)) es
  done;
  get
