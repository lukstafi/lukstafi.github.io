module SM = Map.Make (String)

type subst = Value.t SM.t

let empty = SM.empty

let lookup s x = SM.find_opt x s

let term_value s = function
  | Syntax.Const v -> Some v
  | Syntax.Var x -> SM.find_opt x s
  | Syntax.Anon -> None

(* Matches one argument term against one value, extending the assignment. *)
let match_arg s t v =
  match t with
  | Syntax.Anon -> Some s
  | Syntax.Const c -> if Value.equal c v then Some s else None
  | Syntax.Var x -> (
    match SM.find_opt x s with
    | Some w -> if Value.equal w v then Some s else None
    | None -> Some (SM.add x v s))

let rec match_tuple s args vals =
  match (args, vals) with
  | [], [] -> Some s
  | a :: at, v :: vt -> (
    match match_arg s a v with
    | Some s' -> match_tuple s' at vt
    | None -> None)
  | _ -> None

let extend db s (a : Syntax.atom) =
  let candidates =
    match a.Syntax.args with
    | first :: _ -> (
      match term_value s first with
      | Some v -> Db.facts_by_first db a.Syntax.pred v
      | None -> Db.facts db a.Syntax.pred)
    | [] -> Db.facts db a.Syntax.pred
  in
  List.filter_map (fun vals -> match_tuple s a.Syntax.args vals) candidates

let no_match db s (a : Syntax.atom) =
  not
    (List.exists
       (fun vals -> Option.is_some (match_tuple s a.Syntax.args vals))
       (Db.facts db a.Syntax.pred))
