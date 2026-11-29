open Ast

(* Arity conflicts: some predicate name used with two different arities. *)
let arity_error prog =
  let atoms_of = function
    | Fact a | Query a -> [ a ]
    | Rule (h, body) ->
        h
        :: List.filter_map
             (function Pos a | Neg a -> Some a | Eq _ | Neq _ -> None)
             body
  in
  let seen = Hashtbl.create 16 in
  List.exists
    (fun clause ->
      List.exists
        (fun a ->
          let k = List.length a.args in
          match Hashtbl.find_opt seen a.pred with
          | Some k' -> k <> k'
          | None ->
              Hashtbl.replace seen a.pred k;
              false)
        (atoms_of clause))
    prog

let has_anon ts = List.exists (fun t -> t = Anon) ts

let named ts = List.filter_map (function Var v -> Some v | _ -> None) ts

let fact_unsafe a = List.exists (function Var _ | Anon -> true | _ -> false) a.args

let rule_unsafe h body =
  has_anon h.args
  || List.exists
       (function Eq (a, b) | Neq (a, b) -> has_anon [ a; b ] | Pos _ | Neg _ -> false)
       body
  ||
  let positive = List.concat_map (function Pos a -> named a.args | _ -> []) body in
  let needed =
    named h.args
    @ List.concat_map
        (function
          | Neg a -> named a.args
          | Eq (a, b) | Neq (a, b) -> named [ a; b ]
          | Pos _ -> [])
        body
  in
  List.exists (fun v -> not (List.mem v positive)) needed

let unsafe prog =
  List.exists
    (function
      | Fact a -> fact_unsafe a
      | Rule (h, body) -> rule_unsafe h body
      | Query _ -> false)
    prog

let check prog =
  if arity_error prog then Error Arity
  else if unsafe prog then Error Unsafe
  else
    match Stratify.compute prog with
    | None -> Error Unstratifiable
    | Some strata -> Ok strata
