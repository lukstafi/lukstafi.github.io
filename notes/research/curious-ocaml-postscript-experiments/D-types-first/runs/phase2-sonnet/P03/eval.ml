open Types

type tuple = value array
module H = Hashtbl.Make (struct
  type t = tuple
  let equal (a : t) b = a = b
  let hash (a : t) = Hashtbl.hash_param 50 50 a
end)

type rel = {
  set : unit H.t;
  mutable all : tuple list;
  idx : (value, tuple list) Hashtbl.t;  (* by first argument *)
}
type model = (string, rel) Hashtbl.t

let get_rel (m : model) p =
  match Hashtbl.find_opt m p with
  | Some r -> r
  | None ->
    let r = { set = H.create 16; all = []; idx = Hashtbl.create 16 } in
    Hashtbl.add m p r; r

let add_tuple r (t : tuple) =
  if H.mem r.set t then false
  else begin
    H.add r.set t ();
    r.all <- t :: r.all;
    if Array.length t > 0 then begin
      let l = try Hashtbl.find r.idx t.(0) with Not_found -> [] in
      Hashtbl.replace r.idx t.(0) (t :: l)
    end;
    true
  end

let compare_value a b =
  match a, b with
  | Int x, Int y -> compare x y
  | Int _, _ -> -1
  | _, Int _ -> 1
  | Id x, Id y -> String.compare x y
  | Id _, Str _ -> -1
  | Str _, Id _ -> 1
  | Str x, Str y -> String.compare x y

let show_value = function
  | Int k -> string_of_int k
  | Id s -> s
  | Str s ->
    let b = Buffer.create 16 in
    Buffer.add_char b '"';
    String.iter (fun c -> if c = '"' || c = '\\' then Buffer.add_char b '\\'; Buffer.add_char b c) s;
    Buffer.add_char b '"';
    Buffer.contents b

module S = Map.Make (String)

(* match the argument terms against tuple under env; extends env *)
let unify env args (t : tuple) =
  let rec go env i = function
    | [] -> Some env
    | a :: rest ->
      (match a with
       | Anon -> go env (i + 1) rest
       | Const c -> if c = t.(i) then go env (i + 1) rest else None
       | Var v ->
         (match S.find_opt v env with
          | Some c -> if c = t.(i) then go env (i + 1) rest else None
          | None -> go (S.add v t.(i) env) (i + 1) rest)) in
  go env 0 args

let value_of env = function
  | Const c -> c
  | Var v -> S.find v env
  | Anon -> assert false

let first_key env = function
  | Const c :: _ -> Some c
  | Var v :: _ -> S.find_opt v env
  | _ -> None

let candidates r env args =
  match first_key env args with
  | Some c -> (try Hashtbl.find r.idx c with Not_found -> [])
  | None -> r.all

let exists_match r args env =
  List.exists (fun t -> unify env args t <> None) (candidates r env args)

let compute cs strata : model =
  let m : model = Hashtbl.create 16 in
  let to_tuple a = Array.of_list (List.map (function Const c -> c | _ -> assert false) a.args) in
  List.iter (function Fact a -> ignore (add_tuple (get_rel m a.pred) (to_tuple a)) | _ -> ()) cs;
  let rules = List.filter_map (function Rule (h, b) -> Some (h, b) | _ -> None) cs in
  let k = List.fold_left (fun acc (h, _) -> max acc (strata h.pred)) 0 rules in
  let fire (h, body) delta_j delta_tuples acc =
    let pos = List.filter_map (fun x -> x) (List.mapi (fun j l ->
      match l with Pos a -> Some (j, a) | _ -> None) body) in
    let filters = List.filter (function Pos _ -> false | _ -> true) body in
    let ok env = List.for_all (function
      | Neg a -> not (exists_match (get_rel m a.pred) a.args env)
      | Eq (a, b) -> value_of env a = value_of env b
      | Neq (a, b) -> value_of env a <> value_of env b
      | Lt (a, b) -> compare_value (value_of env a) (value_of env b) < 0
      | Le (a, b) -> compare_value (value_of env a) (value_of env b) <= 0
      | Pos _ -> true) filters in
    let rec go env = function
      | [] ->
        if ok env then
          acc := Array.of_list (List.map (value_of env) h.args) :: !acc
      | (j, a) :: rest ->
        let ts = if j = delta_j then delta_tuples
          else candidates (get_rel m a.pred) env a.args in
        List.iter (fun t ->
          match unify env a.args t with
          | Some env' -> go env' rest
          | None -> ()) ts in
    go S.empty pos in
  for i = 0 to k do
    let rs = List.filter (fun (h, _) -> strata h.pred = i) rules in
    let delta = ref (Hashtbl.create 16) in
    Hashtbl.iter (fun p r -> Hashtbl.replace !delta p r.all) m;
    let first = ref true in
    let continue = ref true in
    while !continue do
      let derived = ref [] in
      List.iter (fun ((h, body) as r) ->
        let has_pos = List.exists (function Pos _ -> true | _ -> false) body in
        if not has_pos then begin
          if !first then begin
            let acc = ref [] in fire r (-1) [] acc;
            List.iter (fun t -> derived := (h.pred, t) :: !derived) !acc
          end
        end else
          List.iteri (fun j l ->
            match l with
            | Pos a ->
              let d = try Hashtbl.find !delta a.pred with Not_found -> [] in
              if d <> [] then begin
                let acc = ref [] in fire r j d acc;
                List.iter (fun t -> derived := (h.pred, t) :: !derived) !acc
              end
            | _ -> ()) body) rs;
      first := false;
      let nd = Hashtbl.create 16 in
      List.iter (fun (p, t) ->
        if add_tuple (get_rel m p) t then
          Hashtbl.replace nd p (t :: (try Hashtbl.find nd p with Not_found -> [])))
        !derived;
      delta := nd;
      if Hashtbl.length nd = 0 then continue := false
    done
  done;
  m

let show_term = function Const c -> show_value c | Var v -> v | Anon -> "_"

let show_atom q =
  q.pred ^
    (if q.args = [] then "" else "(" ^ String.concat ", " (List.map show_term q.args) ^ ")")

let tuples_of m q =
  let vars = List.fold_left (fun acc t -> match t with
    | Var v when not (List.mem v acc) -> acc @ [v] | _ -> acc) [] q.args in
  let r = get_rel m q.pred in
  let tuples = List.filter_map (fun t ->
    match unify S.empty q.args t with
    | Some env -> Some (List.map (fun v -> S.find v env) vars)
    | None -> None) r.all in
  let rec cmp a b = match a, b with
    | x :: xs, y :: ys -> let c = compare_value x y in if c <> 0 then c else cmp xs ys
    | _ -> 0 in
  vars, List.sort_uniq cmp tuples

let answer_count m q =
  let _, tuples = tuples_of m q in
  ["?- count " ^ show_atom q ^ "."; "count = " ^ string_of_int (List.length tuples)]

let answer m q =
  let header = "?- " ^ show_atom q ^ "." in
  let vars, tuples = tuples_of m q in
  if vars = [] then header :: [if tuples = [] then "no" else "yes"]
  else if tuples = [] then [header; "no"]
  else header :: List.map (fun vs ->
    String.concat ", " (List.map2 (fun v x -> v ^ " = " ^ show_value x) vars vs)) tuples
