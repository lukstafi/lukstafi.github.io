open Ast

type rel = { set : (value list, unit) Hashtbl.t; mutable all : value list list }
type model = (string, rel) Hashtbl.t

let get_rel m p =
  match Hashtbl.find_opt m p with
  | Some r -> r
  | None -> let r = { set = Hashtbl.create 16; all = [] } in Hashtbl.add m p r; r

let add m p t =
  let r = get_rel m p in
  if Hashtbl.mem r.set t then false
  else (Hashtbl.add r.set t (); r.all <- t :: r.all; true)

let facts m p = match Hashtbl.find_opt m p with Some r -> r.all | None -> []

let unify env args vs =
  let rec go env ts vs =
    match ts, vs with
    | [], [] -> Some env
    | t :: ts, v :: vs ->
      (match t with
       | Anon -> go env ts vs
       | Const c -> if c = v then go env ts vs else None
       | Var x ->
         (match List.assoc_opt x env with
          | Some w -> if w = v then go env ts vs else None
          | None -> go ((x, v) :: env) ts vs))
    | _ -> None in
  go env args vs

let value_of env = function
  | Const c -> c
  | Var x -> List.assoc x env
  | Anon -> assert false

(* Fire rule: all derived head tuples passed to [emit]. *)
let fire m (h, body) emit =
  let pos = List.filter (function Pos _ -> true | _ -> false) body in
  let rest = List.filter (function Pos _ -> false | _ -> true) body in
  let check_lit env = function
    | Pos _ -> true
    | Neg a -> List.for_all (fun t -> unify env a.args t = None) (facts m a.pred)
    | Eq (a, b) -> value_of env a = value_of env b
    | Neq (a, b) -> value_of env a <> value_of env b
    | Lt (a, b) -> compare_value (value_of env a) (value_of env b) < 0
    | Le (a, b) -> compare_value (value_of env a) (value_of env b) <= 0 in
  let rec go env = function
    | Pos a :: ls ->
      List.iter (fun t ->
          match unify env a.args t with
          | Some env' -> go env' ls
          | None -> ()) (facts m a.pred)
    | _ :: _ -> assert false
    | [] ->
      if List.for_all (check_lit env) rest then
        emit (List.map (value_of env) h.args) in
  go [] pos

let compute cs =
  let m : model = Hashtbl.create 16 in
  let strata = Check.stratify cs in
  let stratum p = try Hashtbl.find strata p with Not_found -> 0 in
  let k = Hashtbl.fold (fun _ v acc -> max v acc) strata 0 in
  List.iter (function
      | Fact a ->
        ignore (add m a.pred (List.map (function Const c -> c | _ -> assert false) a.args))
      | _ -> ()) cs;
  let rules = List.filter_map (function Rule (h, b) -> Some (h, b) | _ -> None) cs in
  for i = 0 to k do
    let rs = List.filter (fun (h, _) -> stratum h.pred = i) rules in
    let changed = ref true in
    while !changed do
      changed := false;
      List.iter (fun ((h, _) as r) ->
          let pending = ref [] in
          fire m r (fun t -> pending := t :: !pending);
          List.iter (fun t -> if add m h.pred t then changed := true) !pending) rs
    done
  done;
  m
