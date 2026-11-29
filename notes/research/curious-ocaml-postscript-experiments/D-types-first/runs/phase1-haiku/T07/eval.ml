open Types

(* one relation: a membership table and the facts, newest first *)
type rel = { tbl : (value list, unit) Hashtbl.t; mutable items : value list list }

type model = (string, rel) Hashtbl.t

let get_rel (m : model) (p : string) : rel =
  match Hashtbl.find_opt m p with
  | Some r -> r
  | None ->
    let r = { tbl = Hashtbl.create 16; items = [] } in
    Hashtbl.add m p r;
    r

(* adds a fact; true when it is new *)
let add (m : model) (p : string) (vals : value list) : bool =
  let r = get_rel m p in
  if Hashtbl.mem r.tbl vals then false
  else begin
    Hashtbl.add r.tbl vals ();
    r.items <- vals :: r.items;
    true
  end

(* matches the terms of an atom against the values of a fact, extending the substitution *)
let rec match_args (terms : term list) (vals : value list) (subst : (string * value) list)
    : (string * value) list option =
  match (terms, vals) with
  | [], [] -> Some subst
  | Anon :: ts, _ :: vs -> match_args ts vs subst
  | Const c :: ts, v :: vs -> if c = v then match_args ts vs subst else None
  | Var x :: ts, v :: vs -> (
    match List.assoc_opt x subst with
    | Some w -> if w = v then match_args ts vs subst else None
    | None -> match_args ts vs ((x, v) :: subst))
  | _ -> None

let value_of (subst : (string * value) list) (t : term) : value =
  match t with
  | Const c -> c
  | Var x -> List.assoc x subst
  | Anon -> raise Parse_error (* unreachable: safety forbids _ here *)

(* the literals that are not positive atoms: checked once all variables are bound *)
let holds (m : model) (subst : (string * value) list) (lit : literal) : bool =
  match lit with
  | Pos _ -> true
  | Neg a ->
    let r = get_rel m a.pred in
    if List.mem Anon a.args then
      not (List.exists (fun fact -> match_args a.args fact subst <> None) r.items)
    else not (Hashtbl.mem r.tbl (List.map (value_of subst) a.args))
  | Cmp (t1, Eq, t2) -> value_of subst t1 = value_of subst t2
  | Cmp (t1, Neq, t2) -> value_of subst t1 <> value_of subst t2

(* every assignment satisfying the positive atoms, each with the facts it ranges over *)
let rec solve (m : model) (pos : (atom * value list list) list)
    (subst : (string * value) list) (k : (string * value) list -> unit) : unit =
  match pos with
  | [] -> k subst
  | (a, facts) :: rest ->
    List.iter
      (fun fact ->
        match match_args a.args fact subst with
        | Some s -> solve m rest s k
        | None -> ())
      facts

(* the facts derived by one rule, its positive atoms ranging over the given facts *)
let fire (m : model) (h : atom) (body : literal list)
    (pos : (atom * value list list) list) : value list list =
  let others = List.filter (function Pos _ -> false | _ -> true) body in
  let out = ref [] in
  solve m pos [] (fun s ->
      if List.for_all (holds m s) others then out := List.map (value_of s) h.args :: !out);
  !out

(* the positive atoms of a body, each over the full relation *)
let full_pos (m : model) (body : literal list) : (atom * value list list) list =
  List.filter_map
    (function Pos a -> Some (a, (get_rel m a.pred).items) | _ -> None)
    body

let positives (body : literal list) : atom list =
  List.filter_map (function Pos a -> Some a | _ -> None) body

let push (d : (string, value list list) Hashtbl.t) (p : string) (vals : value list) : unit =
  let old = match Hashtbl.find_opt d p with Some l -> l | None -> [] in
  Hashtbl.replace d p (vals :: old)

let compute (prog : program) (strata : strata) : model =
  let m : model = Hashtbl.create 16 in
  List.iter
    (function
      | Fact a -> ignore (add m a.pred (List.map (function Const c -> c | _ -> Id "") a.args))
      | Rule _ | Query _ -> ())
    prog;
  let stratum_of p = match List.assoc_opt p strata with Some s -> s | None -> 0 in
  let rules =
    List.filter_map (function Rule (h, body) -> Some (h, body) | _ -> None) prog
  in
  let top = List.fold_left (fun acc (_, s) -> max acc s) 0 strata in
  for i = 0 to top do
    let mine = List.filter (fun (h, _) -> stratum_of h.pred = i) rules in
    (* round 0: every rule over the full model; the new facts form the first delta *)
    let first = Hashtbl.create 16 in
    List.iter
      (fun (h, body) ->
        List.iter
          (fun vals -> if add m h.pred vals then push first h.pred vals)
          (fire m h body (full_pos m body)))
      mine;
    (* later rounds: each rule once per positive atom, that atom ranging over the delta *)
    let delta = ref first in
    while Hashtbl.length !delta > 0 do
      let cur = !delta in
      let next = Hashtbl.create 16 in
      List.iter
        (fun (h, body) ->
          let pos_atoms = positives body in
          List.iteri
            (fun j a ->
              match Hashtbl.find_opt cur a.pred with
              | None -> ()
              | Some dfacts ->
                let pos =
                  List.mapi
                    (fun k b -> (b, if k = j then dfacts else (get_rel m b.pred).items))
                    pos_atoms
                in
                List.iter
                  (fun vals -> if add m h.pred vals then push next h.pred vals)
                  (fire m h body pos))
            pos_atoms)
        mine;
      delta := next
    done
  done;
  m

let facts (m : model) (p : string) : value list list =
  match Hashtbl.find_opt m p with
  | Some r -> List.rev r.items
  | None -> []
