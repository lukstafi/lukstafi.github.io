(* Bottom-up evaluation: see eval.mli. Each stratum is saturated semi-naively:
   a round fires every rule so that one positive atom ranges over the facts new
   in the previous round and the others over all facts so far. Rounds stop when
   no new fact appears. Negation and comparisons read the full model. *)

open Types

module SMap = Map.Make (String)
module Tuples = Set.Make (struct
  type t = value list

  let compare = Value.compare_tuple
end)

type model = Tuples.t SMap.t
type env = (string * value) list

(* A model together with its tuples as lists, for scanning. *)
type view = { set : model; rows : value list list SMap.t }

let view_of (m : model) = { set = m; rows = SMap.map Tuples.elements m }

let rows_of (v : view) p = match SMap.find_opt p v.rows with Some r -> r | None -> []

let mem (m : model) p t =
  match SMap.find_opt p m with Some s -> Tuples.mem t s | None -> false

let add (m : model) p t =
  SMap.update p
    (function None -> Some (Tuples.singleton t) | Some s -> Some (Tuples.add t s))
    m

(* Extends env so that term t takes value v, or fails. *)
let bind_term env t v =
  match t with
  | Anon -> Some env
  | Const c -> if Value.equal c v then Some env else None
  | Var x -> (
    match List.assoc_opt x env with
    | Some w -> if Value.equal w v then Some env else None
    | None -> Some ((x, v) :: env))

let rec match_args env terms values =
  match terms, values with
  | [], [] -> Some env
  | t :: ts, v :: vs -> (
    match bind_term env t v with Some env' -> match_args env' ts vs | None -> None)
  | _, _ -> None

let matches (m : model) (a : atom) : env list =
  let rows = match SMap.find_opt a.pred m with Some s -> Tuples.elements s | None -> [] in
  List.filter_map (fun t -> match_args [] a.args t) rows

(* All extensions of env that match the listed positive atoms; each atom is
   tagged with its index, and src gives the view it ranges over. *)
let rec positive_envs (src : int -> view) (atoms : (int * atom) list) env =
  match atoms with
  | [] -> [ env ]
  | (i, a) :: rest ->
    List.concat_map
      (fun t ->
        match match_args env a.args t with
        | Some env' -> positive_envs src rest env'
        | None -> [])
      (rows_of (src i) a.pred)

let value_of env t =
  match t with
  | Const c -> c
  | Var x -> List.assoc x env
  | Anon -> invalid_arg "value_of: anonymous variable"

(* Whether a negated atom or a comparison holds under env, judged on the full view. *)
let holds (v : view) env lit =
  match lit with
  | Pos _ -> true
  | Neg a ->
    let found =
      if List.mem Anon a.args then
        List.exists (fun t -> Option.is_some (match_args env a.args t)) (rows_of v a.pred)
      else mem v.set a.pred (List.map (value_of env) a.args)
    in
    not found
  | Eq (t1, t2) -> Value.equal (value_of env t1) (value_of env t2)
  | Neq (t1, t2) -> not (Value.equal (value_of env t1) (value_of env t2))

(* Head tuples derived by one rule. Each positive atom in turn ranges over the
   delta and the others over the full view; a rule without positive atoms is
   derived once from the full view. Safety guarantees that every other literal
   mentions only bound variables. *)
let derive_rule (full : view) (delta : view) (h : atom) (body : literal list) :
    value list list =
  let positives = List.filter_map (fun l -> match l with Pos a -> Some a | _ -> None) body in
  let others = List.filter (fun l -> match l with Pos _ -> false | _ -> true) body in
  let indexed = List.mapi (fun i a -> (i, a)) positives in
  let envs =
    match indexed with
    | [] -> [ [] ]
    | _ :: _ ->
      List.concat_map
        (fun (j, aj) ->
          let rest = List.filter (fun (i, _) -> i <> j) indexed in
          let src i = if i = j then delta else full in
          positive_envs src ((j, aj) :: rest) [])
        indexed
  in
  List.filter_map
    (fun env ->
      if List.for_all (holds full env) others then Some (List.map (value_of env) h.args)
      else None)
    envs

(* Saturates the rules over m; delta holds the facts of m that are new since the
   last round (initially all of m). Returns the least fixpoint. *)
let rec saturate (m : model) (delta : model) rules =
  let full = view_of m and dv = view_of delta in
  let fresh =
    List.concat_map
      (fun (h, body) ->
        List.filter_map
          (fun t -> if mem m h.pred t then None else Some (h.pred, t))
          (derive_rule full dv h body))
      rules
  in
  match fresh with
  | [] -> m
  | _ ->
    let m' = List.fold_left (fun acc (p, t) -> add acc p t) m fresh in
    let delta' = List.fold_left (fun acc (p, t) -> add acc p t) SMap.empty fresh in
    saturate m' delta' rules

let const_of t =
  match t with
  | Const c -> c
  | Var _ | Anon -> invalid_arg "const_of: fact with a variable"

let compute (program : program) : model =
  let facts =
    List.filter_map
      (fun c -> match c with Fact a -> Some (a.pred, List.map const_of a.args) | _ -> None)
      program
  in
  let m0 = List.fold_left (fun acc (p, t) -> add acc p t) SMap.empty facts in
  let rules = List.filter_map (fun c -> match c with Rule (h, b) -> Some (h, b) | _ -> None) program in
  let stratum, top = Strata.levels program in
  let rec go m i =
    if i > top then m
    else
      let here = List.filter (fun (h, _) -> stratum h.pred = i) rules in
      go (saturate m m here) (i + 1)
  in
  go m0 0
