open Types

(* A model maps each predicate name to the set of its tuples. *)
type model = (string, (tuple, unit) Hashtbl.t) Hashtbl.t

let new_model () : model = Hashtbl.create 16

let table (m : model) p =
  match Hashtbl.find_opt m p with
  | Some t -> t
  | None ->
      let t = Hashtbl.create 16 in
      Hashtbl.replace m p t;
      t

let tuples (m : model) p =
  match Hashtbl.find_opt m p with
  | None -> []
  | Some t -> Hashtbl.fold (fun tup () acc -> tup :: acc) t []

(* Adds a tuple; true when it was new. *)
let add (m : model) p tup =
  let t = table m p in
  if Hashtbl.mem t tup then false
  else begin
    Hashtbl.replace t tup ();
    true
  end

let is_empty (m : model) = Hashtbl.fold (fun _ t acc -> acc && Hashtbl.length t = 0) m true

let rec unify terms vals s =
  match (terms, vals) with
  | [], [] -> Some s
  | Anon :: tt, _ :: vt -> unify tt vt s
  | Const c :: tt, v :: vt -> if c = v then unify tt vt s else None
  | Var x :: tt, v :: vt -> (
      match List.assoc_opt x s with
      | Some w -> if w = v then unify tt vt s else None
      | None -> unify tt vt ((x, v) :: s))
  | _ -> None

(* Substitutions extending s that match a positive atom against the tuples of src. *)
let match_atom src a s =
  match Hashtbl.find_opt src a.pred with
  | None -> []
  | Some t ->
      Hashtbl.fold
        (fun tup () acc ->
          match unify a.args tup s with Some s' -> s' :: acc | None -> acc)
        t []

let neg_holds m a s =
  match Hashtbl.find_opt m a.pred with
  | None -> true
  | Some t -> not (Hashtbl.fold (fun tup () found -> found || unify a.args tup s <> None) t false)

let value_of s = function
  | Const v -> v
  | Var x -> List.assoc x s
  | Anon -> failwith "anonymous variable in a comparison"

let cmp_holds s = function
  | Eq (t1, t2) -> value_of s t1 = value_of s t2
  | Neq (t1, t2) -> value_of s t1 <> value_of s t2
  | Pos _ | Neg _ -> true

let ground_head head s =
  List.map
    (function
      | Const v -> v
      | Var x -> List.assoc x s
      | Anon -> failwith "anonymous variable in a head")
    head.args

let is_pos = function Pos _ -> true | _ -> false

(* Ground facts derived by one rule. The k-th positive atom is matched against delta when k = j,
   and every other positive atom against m; negations and comparisons are judged against m. *)
let fire m delta j head body =
  let positives = List.filter_map (function Pos a -> Some a | _ -> None) body in
  let negatives = List.filter_map (function Neg a -> Some a | _ -> None) body in
  let cmps = List.filter (function Eq _ | Neq _ -> true | _ -> false) body in
  let substs = ref [ [] ] in
  List.iteri
    (fun k a ->
      let src = if k = j then delta else m in
      substs := List.concat_map (fun s -> match_atom src a s) !substs)
    positives;
  List.filter_map
    (fun s ->
      if List.for_all (fun a -> neg_holds m a s) negatives && List.for_all (cmp_holds s) cmps
      then Some (ground_head head s)
      else None)
    !substs

(* Least fixpoint of one stratum's rules over m, semi-naive: each round joins the facts new in the previous round. *)
let run_stratum m rules =
  let delta = ref (new_model ()) in
  List.iter
    (fun (h, body) ->
      List.iter
        (fun tup -> if add m h.pred tup then ignore (add !delta h.pred tup))
        (fire m m (-1) h body))
    rules;
  while not (is_empty !delta) do
    let nd = new_model () in
    List.iter
      (fun (h, body) ->
        let npos = List.length (List.filter is_pos body) in
        for j = 0 to npos - 1 do
          List.iter
            (fun tup -> if add m h.pred tup then ignore (add nd h.pred tup))
            (fire m !delta j h body)
        done)
      rules;
    delta := nd
  done

let compute (prog : program) : model =
  let m = new_model () in
  List.iter
    (function
      | Fact a ->
          ignore (add m a.pred (List.map (function Const v -> v | _ -> assert false) a.args))
      | Rule _ | Query _ -> ())
    prog;
  let strata = Checks.strata prog in
  let top = Hashtbl.fold (fun _ i acc -> max i acc) strata 0 in
  let rules = List.filter_map (function Rule (h, body) -> Some (h, body) | _ -> None) prog in
  for i = 0 to top do
    run_stratum m (List.filter (fun (h, _) -> Hashtbl.find strata h.pred = i) rules)
  done;
  m
