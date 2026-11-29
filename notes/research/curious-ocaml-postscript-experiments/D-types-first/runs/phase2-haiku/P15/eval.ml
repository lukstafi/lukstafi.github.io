open Types

type model = (string, (value list, unit) Hashtbl.t) Hashtbl.t

(* Integers precede identifiers, which precede strings; each kind is ordered by its contents. *)
let compare_value a b =
  let rank = function Int _ -> 0 | Sym _ -> 1 | Str _ -> 2 in
  match a, b with
  | Int x, Int y -> compare x y
  | Sym x, Sym y -> compare x y
  | Str x, Str y -> compare x y
  | _ -> compare (rank a) (rank b)

let table m p =
  match Hashtbl.find_opt m p with
  | Some t -> t
  | None -> let t = Hashtbl.create 16 in Hashtbl.add m p t; t

(* Match a term list against a value list extending env; None on failure. *)
let match_args env ts vs =
  let rec go env ts vs =
    match ts, vs with
    | [], [] -> Some env
    | t :: ts, v :: vs ->
      (match t with
       | Anon -> go env ts vs
       | Const c -> if compare_value c v = 0 then go env ts vs else None
       | Var x ->
         (match List.assoc_opt x env with
          | Some w -> if compare_value w v = 0 then go env ts vs else None
          | None -> go ((x, v) :: env) ts vs))
    | _ -> None in
  go env ts vs

let value_of env = function
  | Const c -> c
  | Var x -> List.assoc x env
  | Anon -> assert false

let compute cs =
  let strata = Check.strata cs in
  let m : model = Hashtbl.create 16 in
  List.iter (function
    | Fact a ->
      Hashtbl.replace (table m a.pred)
        (List.map (function Const c -> c | _ -> assert false) a.args) ()
    | _ -> ()) cs;
  let rules = List.filter_map (function Rule (h, b) -> Some (h, b) | _ -> None) cs in
  let stratum p = try Hashtbl.find strata p with Not_found -> 0 in
  let k = Hashtbl.fold (fun _ v acc -> max v acc) strata 0 in
  for i = 0 to k do
    let rs = List.filter (fun (h, _) -> stratum h.pred = i) rules in
    let rs = List.map (fun (h, b) ->
      (h, List.filter (function Pos _ -> true | _ -> false) b
          @ List.filter (function Pos _ -> false | _ -> true) b)) rs in
    let changed = ref true in
    while !changed do
      changed := false;
      List.iter (fun (h, body) ->
        let rec go env = function
          | [] ->
            let fact = List.map (value_of env) h.args in
            let t = table m h.pred in
            if not (Hashtbl.mem t fact) then (Hashtbl.replace t fact (); changed := true)
          | Pos a :: rest ->
            let snapshot = Hashtbl.fold (fun f () acc -> f :: acc) (table m a.pred) [] in
            List.iter (fun f ->
              match match_args env a.args f with
              | Some env' -> go env' rest
              | None -> ()) snapshot
          | Neg a :: rest ->
            let exists = Hashtbl.fold (fun f () acc ->
              acc || match_args env a.args f <> None) (table m a.pred) false in
            if not exists then go env rest
          | Eq (a, b) :: rest ->
            if compare_value (value_of env a) (value_of env b) = 0 then go env rest
          | Neq (a, b) :: rest ->
            if compare_value (value_of env a) (value_of env b) <> 0 then go env rest
          | Lt (a, b) :: rest ->
            if compare_value (value_of env a) (value_of env b) < 0 then go env rest
          | Le (a, b) :: rest ->
            if compare_value (value_of env a) (value_of env b) <= 0 then go env rest in
        go [] body) rs
    done
  done;
  m

(* Strings are printed with their escapes; other values as written. *)
let show_value = function
  | Int n -> string_of_int n
  | Sym s -> s
  | Str s ->
    let b = Buffer.create (String.length s + 2) in
    Buffer.add_char b '"';
    String.iter (function
      | '\\' -> Buffer.add_string b "\\\\"
      | '"' -> Buffer.add_string b "\\\""
      | c -> Buffer.add_char b c) s;
    Buffer.add_char b '"';
    Buffer.contents b

let show_term = function Const c -> show_value c | Var v -> v | Anon -> "_"

let rec compare_tuple a b =
  match a, b with
  | [], [] -> 0
  | x :: a, y :: b -> let c = compare_value x y in if c <> 0 then c else compare_tuple a b
  | _ -> 0

let normal_form q =
  q.pred ^
  (if q.args = [] then "" else "(" ^ String.concat ", " (List.map show_term q.args) ^ ")")

(* The distinct named variables of the query, and the distinct tuples of their values
   over the matching facts, in ascending order. *)
let tuples_of m q =
  let vars = List.fold_left (fun acc t ->
    match t with Var v when not (List.mem v acc) -> acc @ [v] | _ -> acc) [] q.args in
  let tuples = Hashtbl.fold (fun f () acc ->
    match match_args [] q.args f with
    | Some env -> List.map (fun v -> List.assoc v env) vars :: acc
    | None -> acc) (table m q.pred) [] in
  (vars, List.sort_uniq compare_tuple tuples)

let answer m q =
  let header = "?- " ^ normal_form q ^ "." in
  let vars, tuples = tuples_of m q in
  if vars = [] then [header; if tuples = [] then "no" else "yes"]
  else if tuples = [] then [header; "no"]
  else header :: List.map (fun t ->
    String.concat ", " (List.map2 (fun v x -> v ^ " = " ^ show_value x) vars t)) tuples

let count m q =
  let _, tuples = tuples_of m q in
  ["?- count " ^ normal_form q ^ ".";
   "count = " ^ string_of_int (List.length tuples)]
