open Types

let category_name = function
  | Parse -> "parse"
  | Arity -> "arity"
  | Unsafe -> "unsafe"
  | Unstratifiable -> "unstratifiable"

(* every atom of the program: facts, rule heads, body atoms, queries *)
let all_atoms (prog : program) : atom list =
  List.concat_map
    (function
      | Fact a | Query a -> [ a ]
      | Rule (h, body) ->
        h :: List.filter_map (function Pos a | Neg a -> Some a | Cmp _ -> None) body)
    prog

let arity_ok (prog : program) : bool =
  let tbl = Hashtbl.create 16 in
  List.for_all
    (fun a ->
      let n = List.length a.args in
      match Hashtbl.find_opt tbl a.pred with
      | Some m -> m = n
      | None ->
        Hashtbl.add tbl a.pred n;
        true)
    (all_atoms prog)

let term_vars = function Var v -> [ v ] | Const _ | Anon -> []
let atom_vars a = List.concat_map term_vars a.args

let unsafe_clause = function
  | Query _ -> false
  | Fact a -> List.exists (function Const _ -> false | Var _ | Anon -> true) a.args
  | Rule (h, body) ->
    let pos_vars = List.concat_map (function Pos a -> atom_vars a | _ -> []) body in
    let needed =
      atom_vars h
      @ List.concat_map
          (function
            | Neg a -> atom_vars a
            | Cmp (t1, _, t2) -> term_vars t1 @ term_vars t2
            | Pos _ -> [])
          body
    in
    List.exists (fun t -> t = Anon) h.args
    || List.exists (function Cmp (t1, _, t2) -> t1 = Anon || t2 = Anon | _ -> false) body
    || List.exists (fun v -> not (List.mem v pos_vars)) needed

(* dependency edges (head, body predicate, negated) of the rules *)
let edges (prog : program) : (string * string * bool) list =
  List.concat_map
    (function
      | Rule (h, body) ->
        List.filter_map
          (function
            | Pos a -> Some (h.pred, a.pred, false)
            | Neg a -> Some (h.pred, a.pred, true)
            | Cmp _ -> None)
          body
      | Fact _ | Query _ -> [])
    prog

let pred_names (prog : program) : string list =
  List.sort_uniq compare (List.map (fun a -> a.pred) (all_atoms prog))

(* whether dst is reachable from src along zero or more edges *)
let reaches (es : (string * string * bool) list) (src : string) (dst : string) : bool =
  let visited = Hashtbl.create 16 in
  let rec dfs v =
    if not (Hashtbl.mem visited v) then begin
      Hashtbl.add visited v ();
      List.iter (fun (a, b, _) -> if a = v then dfs b) es
    end
  in
  dfs src;
  Hashtbl.mem visited dst

let stratifiable (prog : program) : bool =
  let es = edges prog in
  List.for_all
    (fun (h, q, neg) -> (not neg) || not (reaches es q h))
    es

let check (prog : program) : category option =
  if not (arity_ok prog) then Some Arity
  else if List.exists unsafe_clause prog then Some Unsafe
  else if not (stratifiable prog) then Some Unstratifiable
  else None

let stratify (prog : program) : strata =
  let es = edges prog in
  let s = Hashtbl.create 16 in
  List.iter (fun p -> Hashtbl.replace s p 0) (pred_names prog);
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter
      (fun (h, q, neg) ->
        let need = Hashtbl.find s q + if neg then 1 else 0 in
        if Hashtbl.find s h < need then begin
          Hashtbl.replace s h need;
          changed := true
        end)
      es
  done;
  List.map (fun p -> (p, Hashtbl.find s p)) (pred_names prog)
