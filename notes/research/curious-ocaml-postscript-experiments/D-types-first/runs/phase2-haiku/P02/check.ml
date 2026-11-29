open Ast

let atoms_of = function
  | Fact a | Query a | CountQuery a -> [a]
  | Rule (h, body) ->
    h :: List.concat_map (function Pos a | Neg a -> [a] | _ -> []) body

let arity_error cs =
  let tbl = Hashtbl.create 16 in
  List.exists (fun c ->
      List.exists (fun a ->
          let n = List.length a.args in
          match Hashtbl.find_opt tbl a.pred with
          | None -> Hashtbl.add tbl a.pred n; false
          | Some m -> m <> n) (atoms_of c)) cs

(* A predicate is defined when some fact or rule head has it. *)
let undefined_error cs =
  let defined = Hashtbl.create 16 in
  List.iter (function
      | Fact a -> Hashtbl.replace defined a.pred ()
      | Rule (h, _) -> Hashtbl.replace defined h.pred ()
      | Query _ | CountQuery _ -> ()) cs;
  List.exists (fun c ->
      let used = match c with
        | Fact _ -> []
        | Rule (_, body) -> List.concat_map (function Pos a | Neg a -> [a] | _ -> []) body
        | Query a | CountQuery a -> [a] in
      List.exists (fun a -> not (Hashtbl.mem defined a.pred)) used) cs

let vars_of ts = List.filter_map (function Var v -> Some v | _ -> None) ts
let has_anon ts = List.exists (fun t -> t = Anon) ts

let unsafe_clause = function
  | Query _ | CountQuery _ -> false
  | Fact a -> List.exists (function Const _ -> false | _ -> true) a.args
  | Rule (h, body) ->
    let pos = List.concat_map (function Pos a -> vars_of a.args | _ -> []) body in
    let cmp_terms = List.concat_map (function
        | Eq (a, b) | Neq (a, b) | Lt (a, b) | Le (a, b) -> [a; b]
        | _ -> []) body in
    let neg_terms = List.concat_map (function Neg a -> a.args | _ -> []) body in
    has_anon h.args || has_anon cmp_terms
    || List.exists (fun v -> not (List.mem v pos))
         (vars_of h.args @ vars_of neg_terms @ vars_of cmp_terms)

(* edges: (head, body pred, negative) *)
let edges cs =
  List.concat_map (function
      | Rule (h, body) ->
        List.filter_map (function
            | Pos a -> Some (h.pred, a.pred, false)
            | Neg a -> Some (h.pred, a.pred, true)
            | _ -> None) body
      | _ -> []) cs

let unstratifiable cs =
  let es = edges cs in
  let reaches src dst =
    let seen = Hashtbl.create 16 in
    let rec go p =
      p = dst ||
      (not (Hashtbl.mem seen p) &&
       (Hashtbl.add seen p ();
        List.exists (fun (h, q, _) -> h = p && go q) es)) in
    go src in
  List.exists (fun (h, q, neg) -> neg && reaches q h) es

let check cs =
  if arity_error cs then Some Arity
  else if undefined_error cs then Some Undefined
  else if List.exists unsafe_clause cs then Some Unsafe
  else if unstratifiable cs then Some Unstratifiable
  else None

let stratify cs =
  let s = Hashtbl.create 16 in
  let get p = try Hashtbl.find s p with Not_found -> 0 in
  let es = edges cs in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, neg) ->
        let need = get q + (if neg then 1 else 0) in
        if get h < need then (Hashtbl.replace s h need; changed := true)) es
  done;
  List.iter (fun c -> List.iter (fun a ->
      if not (Hashtbl.mem s a.pred) then Hashtbl.replace s a.pred 0) (atoms_of c)) cs;
  s
