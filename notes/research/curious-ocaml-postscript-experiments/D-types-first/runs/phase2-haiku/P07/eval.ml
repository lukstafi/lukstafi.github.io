open Ast

type tuple = value array

type rel = {
  set : (tuple, unit) Hashtbl.t;
  mutable all : tuple list;
  idx : (value, tuple list) Hashtbl.t;  (* by first column *)
}

type db = (string, rel) Hashtbl.t

let new_rel () = { set = Hashtbl.create 16; all = []; idx = Hashtbl.create 16 }

let get_rel db p =
  match Hashtbl.find_opt db p with
  | Some r -> r
  | None -> let r = new_rel () in Hashtbl.add db p r; r

let add r (t : tuple) =
  if Hashtbl.mem r.set t then false
  else begin
    Hashtbl.add r.set t ();
    r.all <- t :: r.all;
    if Array.length t > 0 then begin
      let old = try Hashtbl.find r.idx t.(0) with Not_found -> [] in
      Hashtbl.replace r.idx t.(0) (t :: old)
    end;
    true
  end

module Env = Map.Make (String)

(* candidate tuples for atom under env *)
let candidates r env (a : atom) =
  match a.args with
  | [] -> r.all
  | t :: _ ->
    let first =
      match t with
      | Const v -> Some v
      | Var x -> Env.find_opt x env
      | Anon -> None
    in
    (match first with
     | Some v -> (try Hashtbl.find r.idx v with Not_found -> [])
     | None -> r.all)

let match_atom env (a : atom) (t : tuple) =
  let rec go env i = function
    | [] -> Some env
    | Anon :: rest -> go env (i + 1) rest
    | Const v :: rest -> if compare_value v t.(i) = 0 then go env (i + 1) rest else None
    | Var x :: rest ->
      (match Env.find_opt x env with
       | Some v -> if compare_value v t.(i) = 0 then go env (i + 1) rest else None
       | None -> go (Env.add x t.(i) env) (i + 1) rest)
  in
  go env 0 a.args

let value_of env = function
  | Const v -> v
  | Var x -> Env.find x env
  | Anon -> assert false

let exists_match r env a =
  List.exists (fun t -> match_atom env a t <> None) (candidates r env a)

(* Evaluate rule body. [src j] gives relation to use for positive atom number j. *)
let fire (full : db) (src : int -> rel) (h : atom) body (emit : tuple -> unit) =
  let rec go env j = function
    | [] -> emit (Array.of_list (List.map (value_of env) h.args))
    | Pos a :: rest ->
      let r = src j in
      List.iter
        (fun t -> match match_atom env a t with Some env' -> go env' (j + 1) rest | None -> ())
        (candidates r env a)
    | Neg a :: rest ->
      let r = get_rel full a.pred in
      if not (exists_match r env a) then go env j rest
    | Eq (a, b) :: rest -> if compare_value (value_of env a) (value_of env b) = 0 then go env j rest
    | Neq (a, b) :: rest -> if compare_value (value_of env a) (value_of env b) <> 0 then go env j rest
    | Lt (a, b) :: rest -> if compare_value (value_of env a) (value_of env b) < 0 then go env j rest
    | Le (a, b) :: rest -> if compare_value (value_of env a) (value_of env b) <= 0 then go env j rest
  in
  go Env.empty 0 body

(* Positive atoms first, in their order, so that every variable of a negation or
   comparison is bound when it is reached. Safety guarantees this is enough. *)
let reorder body =
  let is_pos = function Pos _ -> true | _ -> false in
  List.filter is_pos body @ List.filter (fun l -> not (is_pos l)) body

let model cls strat : db =
  let db : db = Hashtbl.create 16 in
  List.iter
    (function
      | Fact a ->
        ignore (add (get_rel db a.pred)
                  (Array.of_list (List.map (function Const v -> v | _ -> assert false) a.args)))
      | _ -> ())
    cls;
  let rules =
    List.filter_map (function Rule (h, b) -> Some (h, reorder b) | _ -> None) cls in
  let k = List.fold_left (fun m (h, _) -> max m (strat h.pred)) 0 rules in
  for i = 0 to k do
    let rs = List.filter (fun (h, _) -> strat h.pred = i) rules in
    (* first pass: all rules over full db *)
    let delta : (string, rel) Hashtbl.t ref = ref (Hashtbl.create 16) in
    let newd = ref (Hashtbl.create 16) in
    let emit_for (h : atom) t =
      if add (get_rel db h.pred) t then ignore (add (get_rel !newd h.pred) t)
    in
    List.iter
      (fun ((h : atom), body) ->
         fire db (fun j ->
             ignore j;
             (* positive atoms: need predicate of j-th positive atom *)
             let pos = List.filter_map (function Pos a -> Some a | _ -> None) body in
             get_rel db (List.nth pos j).pred)
           h body (emit_for h))
      rs;
    delta := !newd;
    while Hashtbl.length !delta > 0 && Hashtbl.fold (fun _ r acc -> acc || r.all <> []) !delta false do
      newd := Hashtbl.create 16;
      List.iter
        (fun ((h : atom), body) ->
           let pos = Array.of_list (List.filter_map (function Pos a -> Some a | _ -> None) body) in
           Array.iteri
             (fun dj (pa : atom) ->
                if strat pa.pred = i then begin
                  match Hashtbl.find_opt !delta pa.pred with
                  | None -> ()
                  | Some dr ->
                    fire db (fun j -> if j = dj then dr else get_rel db pos.(j).pred)
                      h body (emit_for h)
                end)
             pos)
        rs;
      delta := !newd
    done
  done;
  db

(* the atom in normal form, as in the header of a query *)
let normal_form (q : atom) =
  q.pred
  ^ (if q.args = [] then ""
     else "(" ^ String.concat ", " (List.map string_of_term q.args) ^ ")")

(* distinct named variables of the atom, in order of first occurrence, and the
   distinct tuples of their values over the matching facts, in ascending order *)
let collect (db : db) (q : atom) =
  let vars =
    List.fold_left (fun acc t -> match t with Var x when not (List.mem x acc) -> acc @ [ x ] | _ -> acc)
      [] q.args in
  let r = get_rel db q.pred in
  let results =
    List.filter_map
      (fun t ->
         match match_atom Env.empty q t with
         | Some env -> Some (List.map (fun x -> Env.find x env) vars)
         | None -> None)
      r.all
  in
  let cmp = List.compare compare_value in
  (vars, List.sort_uniq cmp results)

let answer (db : db) (q : atom) : string list =
  let header = "?- " ^ normal_form q ^ "." in
  let vars, sorted = collect db q in
  if vars = [] then [ header; (if sorted <> [] then "yes" else "no") ]
  else if sorted = [] then [ header; "no" ]
  else
    header
    :: List.map
         (fun tup ->
            String.concat ", "
              (List.map2 (fun x v -> x ^ " = " ^ string_of_value v) vars tup))
         sorted

let count_answer (db : db) (q : atom) : string list =
  let _, sorted = collect db q in
  [ "?- count " ^ normal_form q ^ "."; "count = " ^ string_of_int (List.length sorted) ]
