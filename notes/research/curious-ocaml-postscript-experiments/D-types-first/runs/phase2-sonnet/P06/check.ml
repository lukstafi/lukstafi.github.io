open Types

let category_name = function
  | Parse -> "parse" | Arity -> "arity" | Undefined -> "undefined" | Unsafe -> "unsafe"
  | Unstratifiable -> "unstratifiable"

let atoms_of = function
  | Fact a | Query a | CQuery a -> [a]
  | Rule (h, body) ->
    h :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) body

let arity_error cs =
  let tbl = Hashtbl.create 16 in
  List.exists (fun c -> List.exists (fun a ->
      let n = List.length a.args in
      match Hashtbl.find_opt tbl a.pred with
      | None -> Hashtbl.add tbl a.pred n; false
      | Some m -> m <> n) (atoms_of c)) cs

let undefined cs =
  let defd = Hashtbl.create 16 in
  List.iter (function
      | Fact a -> Hashtbl.replace defd a.pred ()
      | Rule (h, _) -> Hashtbl.replace defd h.pred ()
      | _ -> ()) cs;
  let bad a = not (Hashtbl.mem defd a.pred) in
  List.exists (function
      | Query a | CQuery a -> bad a
      | Rule (_, body) ->
        List.exists (function Pos a | Neg a -> bad a | _ -> false) body
      | Fact _ -> false) cs

let vars ts = List.filter_map (function Var v -> Some v | _ -> None) ts
let has_anon = List.exists (fun t -> t = Anon)

let unsafe_clause = function
  | Query _ | CQuery _ -> false
  | Fact a -> a.args <> [] && List.exists (fun t -> t <> Const (Id "") && (match t with Const _ -> false | _ -> true)) a.args
  | Rule (h, body) ->
    has_anon h.args
    || List.exists (function Eq (a, b) | Neq (a, b) | Lt (a, b) | Le (a, b) -> has_anon [a; b] | _ -> false) body
    ||
    let pos = List.concat_map (function Pos a -> vars a.args | _ -> []) body in
    let need = vars h.args @ List.concat_map (function
        | Neg a -> vars a.args
        | Eq (a, b) | Neq (a, b) | Lt (a, b) | Le (a, b) -> vars [a; b]
        | Pos _ -> []) body in
    List.exists (fun v -> not (List.mem v pos)) need

let edges cs =
  List.concat_map (function
      | Rule (h, body) ->
        List.filter_map (function
            | Pos a -> Some (h.pred, a.pred, false)
            | Neg a -> Some (h.pred, a.pred, true)
            | _ -> None) body
      | _ -> []) cs

let reaches es src dst =
  let seen = Hashtbl.create 16 in
  let rec go p =
    p = dst ||
    (not (Hashtbl.mem seen p) &&
     (Hashtbl.add seen p ();
      List.exists (fun (h, q, _) -> h = p && go q) es)) in
  go src

let unstrat cs =
  let es = edges cs in
  List.exists (fun (h, q, neg) -> neg && reaches es q h) es

let check cs =
  if arity_error cs then Some Arity
  else if undefined cs then Some Undefined
  else if List.exists unsafe_clause cs then Some Unsafe
  else if unstrat cs then Some Unstratifiable
  else None

let stratify cs =
  let es = edges cs in
  let s = Hashtbl.create 16 in
  let get p = try Hashtbl.find s p with Not_found -> 0 in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, neg) ->
        let need = get q + (if neg then 1 else 0) in
        if get h < need then (Hashtbl.replace s h need; changed := true)) es
  done;
  get
