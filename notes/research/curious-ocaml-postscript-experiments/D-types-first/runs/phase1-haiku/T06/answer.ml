(* Query output: see answer.mli. *)

open Types

let term_to_string t =
  match t with
  | Const v -> Value.to_string v
  | Var x -> x
  | Anon -> "_"

let header (a : atom) =
  let args =
    match a.args with
    | [] -> ""
    | ts -> "(" ^ String.concat ", " (List.map term_to_string ts) ^ ")"
  in
  "?- " ^ a.pred ^ args ^ "."

(* The distinct named variables in order of first occurrence. *)
let named_vars (a : atom) =
  List.fold_left
    (fun acc t ->
      match t with
      | Var x when not (List.mem x acc) -> acc @ [ x ]
      | Var _ | Const _ | Anon -> acc)
    [] a.args

let lines (m : Eval.model) (a : atom) : string list =
  let envs = Eval.matches m a in
  let head = header a in
  match named_vars a with
  | [] -> [ head; (match envs with [] -> "no" | _ :: _ -> "yes") ]
  | vars -> (
    let tuples = List.map (fun env -> List.map (fun x -> List.assoc x env) vars) envs in
    match List.sort_uniq Value.compare_tuple tuples with
    | [] -> [ head; "no" ]
    | rows ->
      head
      :: List.map
           (fun row ->
             String.concat ", "
               (List.map2 (fun x v -> x ^ " = " ^ Value.to_string v) vars row))
           rows)
