open Types

let atoms_of cs =
  List.concat_map (function
    | Fact a | Query a | CountQuery a -> [a]
    | Rule (h, body) ->
      h :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) body) cs

let arity_error cs =
  let t = Hashtbl.create 16 in
  List.exists (fun a ->
    let k = List.length a.args in
    match Hashtbl.find_opt t a.pred with
    | None -> Hashtbl.add t a.pred k; false
    | Some k' -> k <> k') (atoms_of cs)

let vars_of_terms ts = List.filter_map (function Var v -> Some v | _ -> None) ts
let has_anon ts = List.mem Anon ts

let rule_unsafe h body =
  let pos_vars = List.concat_map (function Pos a -> vars_of_terms a.args | _ -> []) body in
  let need = vars_of_terms h.args @
    List.concat_map (function
      | Neg a -> vars_of_terms a.args
      | Eq (a, b) | Neq (a, b) | Lt (a, b) | Le (a, b) -> vars_of_terms [a; b]
      | Pos _ -> []) body in
  has_anon h.args
  || List.exists (function Eq (a, b) | Neq (a, b) | Lt (a, b) | Le (a, b) -> has_anon [a; b] | _ -> false) body
  || List.exists (fun v -> not (List.mem v pos_vars)) need

let unsafe cs =
  List.exists (function
    | Fact a -> a.args <> [] && List.exists (fun t -> t <> Const (Int 0) && (match t with Const _ -> false | _ -> true)) a.args
    | Rule (h, b) -> rule_unsafe h b
    | Query _ | CountQuery _ -> false) cs

(* edges: (head, body pred, negative?) *)
let edges cs =
  List.concat_map (function
    | Rule (h, body) ->
      List.filter_map (function
        | Pos a -> Some (h.pred, a.pred, false)
        | Neg a -> Some (h.pred, a.pred, true)
        | _ -> None) body
    | _ -> []) cs

let reaches es src dst =
  let seen = Hashtbl.create 16 in
  let rec go p =
    p = dst ||
    (not (Hashtbl.mem seen p) &&
     (Hashtbl.add seen p ();
      List.exists (fun (h, q, _) -> h = p && go q) es)) in
  go src

let unstrat cs =
  let es = edges cs in
  List.exists (fun (h, q, neg) -> neg && reaches es q h) es

let undefined cs =
  let d = Hashtbl.create 16 in
  List.iter (function
    | Fact a | Rule (a, _) -> Hashtbl.replace d a.pred ()
    | _ -> ()) cs;
  let bad a = not (Hashtbl.mem d a.pred) in
  List.exists (function
    | Query a | CountQuery a -> bad a
    | Rule (_, body) -> List.exists (function Pos a | Neg a -> bad a | _ -> false) body
    | Fact _ -> false) cs

let errors cs =
  if arity_error cs then Some Arity
  else if undefined cs then Some Undefined
  else if unsafe cs then Some Unsafe
  else if unstrat cs then Some Unstratifiable
  else None

let strata cs =
  let es = edges cs in
  let s = Hashtbl.create 16 in
  let get p = try Hashtbl.find s p with Not_found -> 0 in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, neg) ->
      let need = get q + (if neg then 1 else 0) in
      if get h < need then (Hashtbl.replace s h need; changed := true)) es
  done;
  List.iter (fun a -> if not (Hashtbl.mem s a.pred) then Hashtbl.replace s a.pred 0) (atoms_of cs);
  s
