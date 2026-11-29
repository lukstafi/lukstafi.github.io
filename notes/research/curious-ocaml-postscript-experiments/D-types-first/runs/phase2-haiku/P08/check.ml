open Types

let atoms_of_clause = function
  | Fact a | Query a | CountQuery a -> [a]
  | Rule (h, body) ->
    h :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) body

let arity_ok p =
  let t = Hashtbl.create 16 in
  List.for_all (fun c ->
      List.for_all (fun a ->
          let n = List.length a.args in
          match Hashtbl.find_opt t a.pred with
          | None -> Hashtbl.add t a.pred n; true
          | Some m -> m = n) (atoms_of_clause c)) p

(* a predicate is defined by a fact or by the head of a rule *)
let undefined p =
  let defined = Hashtbl.create 16 in
  List.iter (function
      | Fact a | Rule (a, _) -> Hashtbl.replace defined a.pred ()
      | Query _ | CountQuery _ -> ()) p;
  let missing a = not (Hashtbl.mem defined a.pred) in
  List.exists (function
      | Fact _ -> false
      | Rule (_, body) ->
        List.exists (function Pos a | Neg a -> missing a | _ -> false) body
      | Query a | CountQuery a -> missing a) p

let vars_of_terms ts = List.filter_map (function Var v -> Some v | _ -> None) ts
let has_anon ts = List.exists (fun t -> t = Anon) ts
let has_var ts = List.exists (function Var _ | Anon -> true | Const _ -> false) ts

let rule_unsafe (h, body) =
  let pos = List.concat_map (function Pos a -> vars_of_terms a.args | _ -> []) body in
  let need = ref (vars_of_terms h.args) in
  let bad = ref (has_anon h.args) in
  List.iter (function
      | Pos _ -> ()
      | Neg a -> need := vars_of_terms a.args @ !need
      | Eq (x, y) | Neq (x, y) | Lt (x, y) | Le (x, y) ->
        if has_anon [x; y] then bad := true;
        need := vars_of_terms [x; y] @ !need) body;
  !bad || List.exists (fun v -> not (List.mem v pos)) !need

let unsafe p =
  List.exists (function
      | Fact a -> has_var a.args
      | Rule (h, b) -> rule_unsafe (h, b)
      | Query _ | CountQuery _ -> false) p

(* edges: (head, body pred, negative) *)
let edges p =
  List.concat_map (function
      | Rule (h, body) ->
        List.filter_map (function
            | Pos a -> Some (h.pred, a.pred, false)
            | Neg a -> Some (h.pred, a.pred, true)
            | _ -> None) body
      | _ -> []) p

let unstratifiable p =
  let es = edges p in
  let adj = Hashtbl.create 16 in
  List.iter (fun (h, q, _) -> Hashtbl.add adj h q) es;
  let reaches src dst =
    let seen = Hashtbl.create 16 in
    let rec go x =
      x = dst || (not (Hashtbl.mem seen x) &&
                  (Hashtbl.add seen x (); List.exists go (Hashtbl.find_all adj x))) in
    go src in
  List.exists (fun (h, q, neg) -> neg && reaches q h) es

let errors p =
  if not (arity_ok p) then Some Arity
  else if undefined p then Some Undefined
  else if unsafe p then Some Unsafe
  else if unstratifiable p then Some Unstratifiable
  else None

let strata p =
  let s = Hashtbl.create 16 in
  let get x = try Hashtbl.find s x with Not_found -> 0 in
  List.iter (fun c -> List.iter (fun a -> Hashtbl.replace s a.pred 0) (atoms_of_clause c)) p;
  let es = edges p in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, neg) ->
        let need = get q + (if neg then 1 else 0) in
        if get h < need then (Hashtbl.replace s h need; changed := true)) es
  done;
  s
