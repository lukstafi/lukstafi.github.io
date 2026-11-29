open Ast

let term_text = function
  | Const v -> Value.to_string v
  | Var x -> x
  | Wild -> "_"

let header a =
  let args =
    match a.args with
    | [] -> ""
    | ts -> "(" ^ String.concat ", " (List.map term_text ts) ^ ")"
  in
  "?- " ^ a.pred ^ args ^ "."

(* The distinct named variables of [a], in order of first occurrence. *)
let named_vars a =
  List.fold_left
    (fun acc t ->
      match t with
      | Var x when not (List.mem x acc) -> acc @ [ x ]
      | Var _ | Const _ | Wild -> acc)
    [] a.args

let rec match_args env ts vs =
  match (ts, vs) with
  | [], [] -> Some env
  | t :: ts', v :: vs' -> (
    match t with
    | Wild -> match_args env ts' vs'
    | Const c -> if Value.compare c v = 0 then match_args env ts' vs' else None
    | Var x -> (
      match List.assoc_opt x env with
      | Some w -> if Value.compare w v = 0 then match_args env ts' vs' else None
      | None -> match_args ((x, v) :: env) ts' vs'))
  | _ -> None

let rec compare_tuples a b =
  match (a, b) with
  | x :: xs, y :: ys ->
    let c = Value.compare x y in
    if c <> 0 then c else compare_tuples xs ys
  | _ -> 0

let answer db a =
  let hdr = header a in
  let vars = named_vars a in
  let matches = List.filter_map (fun vs -> match_args [] a.args vs) (Db.tuples db a.pred) in
  if vars = [] then
    [ hdr; (match matches with [] -> "no" | _ -> "yes") ]
  else
    let tuples = List.map (fun env -> List.map (fun x -> List.assoc x env) vars) matches in
    match List.sort_uniq compare_tuples tuples with
    | [] -> [ hdr; "no" ]
    | sorted ->
      hdr
      :: List.map
           (fun tup ->
             String.concat ", "
               (List.map2 (fun x v -> x ^ " = " ^ Value.to_string v) vars tup))
           sorted
