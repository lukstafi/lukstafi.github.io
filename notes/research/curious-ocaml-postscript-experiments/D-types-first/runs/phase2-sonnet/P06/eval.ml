open Types

type store = { set : (value list, unit) Hashtbl.t; mutable all : value list list }
type model = (string, store) Hashtbl.t

let store_of m p =
  match Hashtbl.find_opt m p with
  | Some s -> s
  | None -> let s = { set = Hashtbl.create 16; all = [] } in Hashtbl.add m p s; s

let add m p tup =
  let s = store_of m p in
  if Hashtbl.mem s.set tup then false
  else (Hashtbl.add s.set tup (); s.all <- tup :: s.all; true)

(* match args against a tuple, extending env *)
let rec match_args env args tup =
  match args, tup with
  | [], [] -> Some env
  | t :: ts, v :: vs ->
    (match t with
     | Anon -> match_args env ts vs
     | Const c -> if c = v then match_args env ts vs else None
     | Var x ->
       (match List.assoc_opt x env with
        | Some w -> if w = v then match_args env ts vs else None
        | None -> match_args ((x, v) :: env) ts vs))
  | _ -> None

let value env = function
  | Const c -> c
  | Var x -> List.assoc x env
  | Anon -> assert false

let cmp_value a b = match a, b with
  | Int x, Int y -> compare x y
  | Int _, _ -> -1
  | _, Int _ -> 1
  | Id x, Id y -> String.compare x y
  | Id _, Str _ -> -1
  | Str _, Id _ -> 1
  | Str x, Str y -> String.compare x y

let fire m (h, body) =
  let pos = List.filter (function Pos _ -> true | _ -> false) body in
  let rest = List.filter (function Pos _ -> false | _ -> true) body in
  let out = ref [] in
  let rec go env = function
    | [] ->
      if List.for_all (function
          | Neg a ->
            not (List.exists (fun tup -> match_args env a.args tup <> None)
                   (store_of m a.pred).all)
          | Eq (a, b) -> value env a = value env b
          | Neq (a, b) -> value env a <> value env b
          | Lt (a, b) -> cmp_value (value env a) (value env b) < 0
          | Le (a, b) -> cmp_value (value env a) (value env b) <= 0
          | Pos _ -> true) rest
      then out := List.map (value env) h.args :: !out
    | Pos a :: ls ->
      List.iter (fun tup ->
          match match_args env a.args tup with
          | Some env' -> go env' ls
          | None -> ()) (store_of m a.pred).all
    | _ :: ls -> go env ls in
  go [] pos;
  !out

let model cs =
  let m : model = Hashtbl.create 16 in
  let strat = Check.stratify cs in
  List.iter (function
      | Fact a ->
        ignore (add m a.pred (List.map (function Const c -> c | _ -> assert false) a.args))
      | _ -> ()) cs;
  let rules = List.filter_map (function Rule (h, b) -> Some (h, b) | _ -> None) cs in
  let k = List.fold_left (fun k (h, _) -> max k (strat h.pred)) 0 rules in
  for i = 0 to k do
    let rs = List.filter (fun (h, _) -> strat h.pred = i) rules in
    let changed = ref true in
    while !changed do
      changed := false;
      List.iter (fun ((h, _) as r) ->
          List.iter (fun tup -> if add m h.pred tup then changed := true) (fire m r)) rs
    done
  done;
  m

let show_value = function Int k -> string_of_int k | Id s -> s
  | Str s ->
    let b = Buffer.create 16 in
    Buffer.add_char b '"';
    String.iter (fun c -> if c = '"' || c = '\\' then Buffer.add_char b '\\'; Buffer.add_char b c) s;
    Buffer.add_char b '"'; Buffer.contents b
let show_term = function Const c -> show_value c | Var x -> x | Anon -> "_"

let rec cmp_tuple a b = match a, b with
  | [], [] -> 0 | [], _ -> -1 | _, [] -> 1
  | x :: xs, y :: ys -> let c = cmp_value x y in if c <> 0 then c else cmp_tuple xs ys

let answer ?(count=false) m q =
  let header =
    "?- " ^ (if count then "count " else "") ^ q.pred ^ (if q.args = [] then ""
                      else "(" ^ String.concat ", " (List.map show_term q.args) ^ ")") ^ "." in
  let names = List.fold_left (fun acc t -> match t with
      | Var x when not (List.mem x acc) -> acc @ [x] | _ -> acc) [] q.args in
  let tuples = List.filter_map (fun tup ->
      match match_args [] q.args tup with
      | Some env -> Some (List.map (fun x -> List.assoc x env) names)
      | None -> None) (store_of m q.pred).all in
  let tuples = List.sort_uniq cmp_tuple tuples in
  if count then [header; "count = " ^ string_of_int (if names = [] then (if tuples <> [] then 1 else 0) else List.length tuples)]
  else if names = [] then [header; if tuples <> [] then "yes" else "no"]
  else if tuples = [] then [header; "no"]
  else header :: List.map (fun t ->
      String.concat ", " (List.map2 (fun x v -> x ^ " = " ^ show_value v) names t)) tuples
