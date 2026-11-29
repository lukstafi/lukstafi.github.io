open Types

module Vmap = Map.Make (String)

(* Integers precede identifiers, which precede strings. *)
let rank = function Int _ -> 0 | Id _ -> 1 | Str _ -> 2

let cmp_value a b =
  match a, b with
  | Int x, Int y -> compare x y
  | Id x, Id y -> compare x y
  | Str x, Str y -> compare x y
  | _ -> compare (rank a) (rank b)

let show_value = function
  | Int k -> string_of_int k
  | Id s -> s
  | Str s ->
    let b = Buffer.create (String.length s + 2) in
    Buffer.add_char b '"';
    String.iter (fun c ->
        if c = '\\' || c = '"' then Buffer.add_char b '\\';
        Buffer.add_char b c) s;
    Buffer.add_char b '"';
    Buffer.contents b

let show_term = function
  | Const v -> show_value v
  | Var v -> v
  | Anon -> "_"

let show_atom a =
  if a.args = [] then a.pred
  else a.pred ^ "(" ^ String.concat ", " (List.map show_term a.args) ^ ")"

(* model: pred -> (fact list, membership table) *)
type rel = { mutable facts : value list list; set : (value list, unit) Hashtbl.t }

let get_rel m p =
  match Hashtbl.find_opt m p with
  | Some r -> r
  | None ->
    let r = { facts = []; set = Hashtbl.create 16 } in
    Hashtbl.add m p r; r

let add m p vs =
  let r = get_rel m p in
  if Hashtbl.mem r.set vs then false
  else (Hashtbl.add r.set vs (); r.facts <- vs :: r.facts; true)

(* match args against a fact under env; Anon matches anything *)
let rec unify env args vs =
  match args, vs with
  | [], [] -> Some env
  | t :: ta, v :: tv ->
    (match t with
     | Anon -> unify env ta tv
     | Const c -> if cmp_value c v = 0 then unify env ta tv else None
     | Var x ->
       (match Vmap.find_opt x env with
        | Some w -> if cmp_value w v = 0 then unify env ta tv else None
        | None -> unify (Vmap.add x v env) ta tv))
  | _ -> None

let ground env = function
  | Const c -> c
  | Var x -> Vmap.find x env
  | Anon -> assert false

let fire m head body =
  let changed = ref false in
  let pos = List.filter_map (function Pos a -> Some a | _ -> None) body in
  let rest = List.filter (function Pos _ -> false | _ -> true) body in
  let check env =
    List.for_all (function
        | Neg a ->
          let r = get_rel m a.pred in
          not (List.exists (fun vs -> unify env a.args vs <> None) r.facts)
        | Eq (x, y) -> cmp_value (ground env x) (ground env y) = 0
        | Neq (x, y) -> cmp_value (ground env x) (ground env y) <> 0
        | Lt (x, y) -> cmp_value (ground env x) (ground env y) < 0
        | Le (x, y) -> cmp_value (ground env x) (ground env y) <= 0
        | Pos _ -> true) rest
  in
  let rec go env = function
    | [] ->
      if check env then
        if add m head.pred (List.map (ground env) head.args) then changed := true
    | a :: more ->
      let r = get_rel m a.pred in
      List.iter (fun vs ->
          match unify env a.args vs with
          | Some env' -> go env' more
          | None -> ()) r.facts
  in
  go Vmap.empty pos;
  !changed

(* Distinct named variables of a query, in order of first occurrence. *)
let query_names q =
  List.fold_left (fun acc t -> match t with
      | Var v when not (List.mem v acc) -> acc @ [ v ]
      | _ -> acc) [] q.args

(* Distinct answer tuples of a query over the named variables [names], sorted. *)
let query_tuples m q names =
  let r = get_rel m q.pred in
  let tuples =
    List.filter_map (fun vs ->
        match unify Vmap.empty q.args vs with
        | Some env -> Some (List.map (fun x -> Vmap.find x env) names)
        | None -> None) r.facts
  in
  List.sort_uniq (List.compare cmp_value) tuples

let answer m q =
  let hdr = "?- " ^ show_atom q ^ "." in
  let names = query_names q in
  let tuples = query_tuples m q names in
  if names = [] then [ hdr; (if tuples = [] then "no" else "yes") ]
  else if tuples = [] then [ hdr; "no" ]
  else
    hdr :: List.map (fun t ->
        String.concat ", "
          (List.map2 (fun x v -> x ^ " = " ^ show_value v) names t)) tuples

(* A counting query: the number of answer tuples, or 1 or 0 when there are no named variables. *)
let count_answer m q =
  let hdr = "?- count " ^ show_atom q ^ "." in
  let tuples = query_tuples m q (query_names q) in
  [ hdr; "count = " ^ string_of_int (List.length tuples) ]

let run prog (strata : strata) =
  let m = Hashtbl.create 64 in
  List.iter (function
      | Fact a ->
        ignore (add m a.pred (List.map (function Const c -> c | _ -> assert false) a.args))
      | _ -> ()) prog;
  let rules = List.filter_map (function Rule (h, b) -> Some (h, b) | _ -> None) prog in
  let k = List.fold_left (fun acc (h, _) -> max acc (strata h.pred)) 0 rules in
  for i = 0 to k do
    let rs = List.filter (fun (h, _) -> strata h.pred = i) rules in
    let changed = ref true in
    while !changed do
      changed := false;
      List.iter (fun (h, b) -> if fire m h b then changed := true) rs
    done
  done;
  List.concat_map (function
      | Query q -> answer m q
      | CountQuery q -> count_answer m q
      | _ -> []) prog
