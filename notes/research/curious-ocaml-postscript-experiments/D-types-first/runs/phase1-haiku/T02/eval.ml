open Ast

type db = (string, (value list, unit) Hashtbl.t) Hashtbl.t

let table db p =
  match Hashtbl.find_opt db p with
  | Some t -> t
  | None ->
      let t = Hashtbl.create 16 in
      Hashtbl.add db p t;
      t

(* Adds a fact to a table of facts; true when it was not there before. *)
let add db p vals =
  let t = table db p in
  if Hashtbl.mem t vals then false
  else begin
    Hashtbl.add t vals ();
    true
  end

let facts db p =
  match Hashtbl.find_opt db p with
  | None -> []
  | Some t -> Hashtbl.fold (fun k () acc -> k :: acc) t []

let mem db p vals =
  match Hashtbl.find_opt db p with
  | None -> false
  | Some t -> Hashtbl.mem t vals

(* A substitution maps named variables to values. *)
type subst = (string * value) list

(* Matches argument terms against the values of one fact; None if they clash. *)
let rec unify (theta : subst) terms vals : subst option =
  match (terms, vals) with
  | [], [] -> Some theta
  | t :: ts, v :: vs -> (
      match t with
      | Const c -> if c = v then unify theta ts vs else None
      | Anon -> unify theta ts vs
      | Var x -> (
          match List.assoc_opt x theta with
          | Some w -> if w = v then unify theta ts vs else None
          | None -> unify ((x, v) :: theta) ts vs))
  | _ -> None

(* The value of a term under a substitution; safety guarantees it is bound. *)
let value_of (theta : subst) = function
  | Const v -> v
  | Var x -> (
      match List.assoc_opt x theta with
      | Some v -> v
      | None -> failwith "unbound variable")
  | Anon -> failwith "anonymous variable in a value position"

(* Every extension of theta that makes the atom true in tbl. *)
let matching tbl (a : atom) (theta : subst) : subst list =
  let ground =
    try
      Some
        (List.map
           (function
             | Const v -> v
             | Var x -> (
                 match List.assoc_opt x theta with
                 | Some v -> v
                 | None -> raise Exit)
             | Anon -> raise Exit)
           a.args)
    with Exit -> None
  in
  match ground with
  | Some vals -> if mem tbl a.pred vals then [ theta ] else []
  | None ->
      List.filter_map
        (fun vals -> unify theta a.args vals)
        (facts tbl a.pred)

(* Every substitution that satisfies the literals, each paired with the table
   its atom is matched in (negated atoms always use the full model). *)
let rec solve (lits : (literal * db) list) (theta : subst) : subst list =
  match lits with
  | [] -> [ theta ]
  | (Pos a, tbl) :: rest ->
      List.concat_map (fun th -> solve rest th) (matching tbl a theta)
  | (Neg a, full) :: rest ->
      if matching full a theta = [] then solve rest theta else []
  | (Eq (t1, t2), _) :: rest ->
      if value_of theta t1 = value_of theta t2 then solve rest theta else []
  | (Neq (t1, t2), _) :: rest ->
      if value_of theta t1 <> value_of theta t2 then solve rest theta else []

let is_pos = function Pos _ -> true | _ -> false

(* Facts derived by one rule. The positive atoms come first, so that every
   variable of a negation or comparison is bound when it is reached. With
   [Some (j, delta)], the j-th positive atom (counting from 0) is matched in
   delta and the others in db. *)
let fire db (r : rule) (delta : (int * db) option) =
  let pos = List.filter is_pos r.body in
  let rest = List.filter (fun l -> not (is_pos l)) r.body in
  let table k =
    match delta with
    | Some (j, d) when j = k -> d
    | Some _ | None -> db
  in
  let lits =
    List.mapi (fun k l -> (l, table k)) pos
    @ List.map (fun l -> (l, db)) rest
  in
  List.map
    (fun th -> (r.head.pred, List.map (value_of th) r.head.args))
    (solve lits [])

let const_value = function
  | Const v -> v
  | Var _ | Anon -> failwith "non-constant argument in a fact"

let run p strata =
  let db = Hashtbl.create 16 in
  let rules =
    List.filter_map (function Rule r -> Some r | Fact _ | Query _ -> None) p
  in
  List.iter
    (function
      | Fact a -> ignore (add db a.pred (List.map const_value a.args))
      | Rule _ | Query _ -> ())
    p;
  let top = List.fold_left (fun m r -> max m (strata r.head.pred)) 0 rules in
  for i = 0 to top do
    let stratum_rules = List.filter (fun r -> strata r.head.pred = i) rules in
    (* Adds the derived facts to db; returns the new ones as a table and their count. *)
    let round derived =
      let fresh = Hashtbl.create 16 in
      let count = ref 0 in
      List.iter
        (fun (p, vs) ->
          if add db p vs then begin
            incr count;
            ignore (add fresh p vs)
          end)
        derived;
      (fresh, !count)
    in
    (* First round: every rule against the whole model. *)
    let first, n =
      round (List.concat_map (fun r -> fire db r None) stratum_rules)
    in
    (* Later rounds: only derivations using a fact new in the previous round. *)
    let rec loop fresh n =
      if n > 0 then begin
        let derived =
          List.concat_map
            (fun r ->
              let npos = List.length (List.filter is_pos r.body) in
              List.concat
                (List.init npos (fun j -> fire db r (Some (j, fresh)))))
            stratum_rules
        in
        let fresh2, n2 = round derived in
        loop fresh2 n2
      end
    in
    loop first n
  done;
  db
