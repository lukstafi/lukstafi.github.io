open Types

let new_rel () = { set = Hashtbl.create 16; rows = [] }
let get_rel m p =
  match Hashtbl.find_opt m p with
  | Some r -> r
  | None -> let r = new_rel () in Hashtbl.add m p r; r
let add r t =
  if Hashtbl.mem r.set t then false
  else (Hashtbl.add r.set t (); r.rows <- t :: r.rows; true)

let cmp_value a b =
  match a, b with
  | Int x, Int y -> compare x y
  | Int _, _ -> -1
  | _, Int _ -> 1
  | Id x, Id y -> String.compare x y
  | Id _, Str _ -> -1
  | Str _, Id _ -> 1
  | Str x, Str y -> String.compare x y

(* match args against tuple under env *)
let rec match_args env args tup =
  match args, tup with
  | [], [] -> Some env
  | a :: ar, v :: vr ->
    (match a with
     | Anon -> match_args env ar vr
     | Const c -> if c = v then match_args env ar vr else None
     | Var x ->
       (match List.assoc_opt x env with
        | Some w -> if w = v then match_args env ar vr else None
        | None -> match_args ((x, v) :: env) ar vr))
  | _ -> None

let value env = function
  | Const c -> c
  | Var x -> List.assoc x env
  | Anon -> failwith "anon"

(* fire rule; atom at index [dix] (among positives) uses [delta] rows, if given *)
let fire m (h, body) delta emit =
  let pos = List.filter_map (function Pos a -> Some a | _ -> None) body in
  let rest = List.filter (function Pos _ -> false | _ -> true) body in
  let check env = function
    | Neg a ->
      let r = get_rel m a.pred in
      not (List.exists (fun t -> match_args env a.args t <> None) r.rows)
    | Eq (x, y) -> value env x = value env y
    | Neq (x, y) -> value env x <> value env y
    | Lt (x, y) -> cmp_value (value env x) (value env y) < 0
    | Le (x, y) -> cmp_value (value env x) (value env y) <= 0
    | Pos _ -> true in
  let rec go i env = function
    | [] ->
      if List.for_all (check env) rest then
        emit (List.map (value env) h.args)
    | a :: more ->
      let rows = match delta with
        | Some (di, rows) when di = i -> rows
        | _ -> (get_rel m a.pred).rows in
      List.iter (fun t ->
          match match_args env a.args t with
          | Some env' -> go (i + 1) env' more
          | None -> ()) rows in
  go 0 [] pos

let model p =
  let m : model = Hashtbl.create 16 in
  let st = Check.strata p in
  let str x = try Hashtbl.find st x with Not_found -> 0 in
  List.iter (function
      | Fact a ->
        ignore (add (get_rel m a.pred)
                  (List.map (function Const c -> c | _ -> failwith "var") a.args))
      | _ -> ()) p;
  let rules = List.filter_map (function Rule (h, b) -> Some (h, b) | _ -> None) p in
  let k = Hashtbl.fold (fun _ v acc -> max v acc) st 0 in
  for i = 0 to k do
    let rs = List.filter (fun (h, _) -> str h.pred = i) rules in
    (* iteration 0: full *)
    let newf = Hashtbl.create 16 in
    let emit h t =
      let r = get_rel m h in
      if not (Hashtbl.mem r.set t) then Hashtbl.replace newf (h, t) () in
    List.iter (fun (h, b) -> fire m (h, b) None (emit h.pred)) rs;
    let continue = ref true in
    while !continue do
      let fresh = Hashtbl.fold (fun (h, t) () acc -> (h, t) :: acc) newf [] in
      Hashtbl.reset newf;
      let delta = Hashtbl.create 16 in
      List.iter (fun (h, t) ->
          if add (get_rel m h) t then
            Hashtbl.replace delta h (t :: (try Hashtbl.find delta h with Not_found -> []))) fresh;
      if Hashtbl.length delta = 0 then continue := false
      else
        List.iter (fun (h, b) ->
            let pos = List.filter_map (function Pos a -> Some a | _ -> None) b in
            List.iteri (fun di a ->
                if str a.pred = i then
                  match Hashtbl.find_opt delta a.pred with
                  | Some rows -> fire m (h, b) (Some (di, rows)) (emit h.pred)
                  | None -> ()) pos) rs
    done
  done;
  m

let show = function
  | Int n -> string_of_int n
  | Id s -> s
  | Str s ->
    let b = Buffer.create 16 in
    Buffer.add_char b '"';
    String.iter (fun c -> if c = '"' || c = '\\' then Buffer.add_char b '\\'; Buffer.add_char b c) s;
    Buffer.add_char b '"';
    Buffer.contents b
let show_term = function Const c -> show c | Var v -> v | Anon -> "_"

let rec cmp_tuple a b =
  match a, b with
  | [], [] -> 0
  | [], _ -> -1
  | _, [] -> 1
  | x :: xr, y :: yr -> let c = cmp_value x y in if c <> 0 then c else cmp_tuple xr yr

let answer m (a : atom) =
  let header =
    "?- " ^ a.pred ^
    (if a.args = [] then "" else "(" ^ String.concat ", " (List.map show_term a.args) ^ ")")
    ^ "." in
  let vars = List.fold_left (fun acc t ->
      match t with Var v when not (List.mem v acc) -> acc @ [v] | _ -> acc) [] a.args in
  let r = get_rel m a.pred in
  let tuples = List.filter_map (fun t ->
      match match_args [] a.args t with
      | Some env -> Some (List.map (fun v -> List.assoc v env) vars)
      | None -> None) r.rows in
  if vars = [] then [header; (if tuples <> [] then "yes" else "no")]
  else
    match List.sort_uniq cmp_tuple tuples with
    | [] -> [header; "no"]
    | ts ->
      header :: List.map (fun t ->
          String.concat ", " (List.map2 (fun v x -> v ^ " = " ^ show x) vars t)) ts

let count_answer m (a : atom) =
  let header =
    "?- count " ^ a.pred ^
    (if a.args = [] then "" else "(" ^ String.concat ", " (List.map show_term a.args) ^ ")")
    ^ "." in
  let vars = List.fold_left (fun acc t ->
      match t with Var v when not (List.mem v acc) -> acc @ [v] | _ -> acc) [] a.args in
  let r = get_rel m a.pred in
  let tuples = List.filter_map (fun t ->
      match match_args [] a.args t with
      | Some env -> Some (List.map (fun v -> List.assoc v env) vars)
      | None -> None) r.rows in
  let n = if vars = [] then (if tuples <> [] then 1 else 0)
    else List.length (List.sort_uniq cmp_tuple tuples) in
  [header; "count = " ^ string_of_int n]
