open Types

let atoms_of = function
  | Fact a | Query a | CountQuery a -> [ a ]
  | Rule (h, body) ->
    h :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) body

let arity_ok clauses =
  let tbl = Hashtbl.create 16 in
  List.for_all
    (fun a ->
       let n = List.length a.args in
       match Hashtbl.find_opt tbl a.pred with
       | None -> Hashtbl.add tbl a.pred n; true
       | Some m -> m = n)
    (List.concat_map atoms_of clauses)

(* A predicate is defined by a fact or by the head of a rule. Every predicate used in a
   rule body or in a query must be defined. *)
let defined_ok clauses =
  let defined = Hashtbl.create 16 in
  List.iter
    (function
      | Fact a -> Hashtbl.replace defined a.pred ()
      | Rule (h, _) -> Hashtbl.replace defined h.pred ()
      | Query _ | CountQuery _ -> ())
    clauses;
  List.for_all
    (fun a -> Hashtbl.mem defined a.pred)
    (List.concat_map
       (function
         | Rule (_, body) ->
           List.filter_map (function Pos a | Neg a -> Some a | _ -> None) body
         | Query a | CountQuery a -> [ a ]
         | Fact _ -> [])
       clauses)

let vars_of_terms ts = List.filter_map (function Var v -> Some v | _ -> None) ts
let has_anon ts = List.exists (fun t -> t = Anon) ts

let rule_safe (h, body) =
  let pos = List.concat_map (function Pos a -> vars_of_terms a.args | _ -> []) body in
  let cmp_terms =
    List.concat_map
      (function Eq (a, b) | Neq (a, b) | Lt (a, b) | Le (a, b) -> [ a; b ] | _ -> [])
      body in
  let neg_terms = List.concat_map (function Neg a -> a.args | _ -> []) body in
  (not (has_anon h.args)) && (not (has_anon cmp_terms))
  && List.for_all (fun v -> List.mem v pos)
       (vars_of_terms h.args @ vars_of_terms neg_terms @ vars_of_terms cmp_terms)

let safe clauses =
  List.for_all
    (function
      | Fact a -> a.args |> List.for_all (function Const _ -> true | _ -> false)
      | Rule (h, b) -> rule_safe (h, b)
      | Query _ | CountQuery _ -> true)
    clauses

(* edges: (h, q, negative) *)
let edges clauses =
  List.concat_map
    (function
      | Rule (h, body) ->
        List.filter_map
          (function
            | Pos a -> Some (h.pred, a.pred, false)
            | Neg a -> Some (h.pred, a.pred, true)
            | _ -> None)
          body
      | _ -> [])
    clauses

let program clauses =
  if not (arity_ok clauses) then Error Arity
  else if not (defined_ok clauses) then Error Undefined
  else if not (safe clauses) then Error Unsafe
  else begin
    let es = edges clauses in
    let preds = List.sort_uniq compare (List.map (fun a -> a.pred) (List.concat_map atoms_of clauses)) in
    let succs = Hashtbl.create 16 in
    List.iter (fun (h, q, _) -> Hashtbl.add succs h q) es;
    let reaches q h =
      let seen = Hashtbl.create 16 in
      let rec dfs x =
        if x = h then true
        else if Hashtbl.mem seen x then false
        else (Hashtbl.add seen x (); List.exists dfs (Hashtbl.find_all succs x))
      in
      dfs q
    in
    if List.exists (fun (h, q, neg) -> neg && reaches q h) es then Error Unstratifiable
    else begin
      let s = Hashtbl.create 16 in
      List.iter (fun p -> Hashtbl.replace s p 0) preds;
      let changed = ref true in
      while !changed do
        changed := false;
        List.iter
          (fun (h, q, neg) ->
             let need = Hashtbl.find s q + if neg then 1 else 0 in
             if Hashtbl.find s h < need then (Hashtbl.replace s h need; changed := true))
          es
      done;
      Ok (List.map (fun p -> (p, Hashtbl.find s p)) preds)
    end
  end
