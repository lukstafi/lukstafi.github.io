open Ast

(* A binding maps each named variable of a rule to a value. *)
type env = (string * Ast.value) list

let term_val (env : env) = function
  | Const v -> v
  | Var x -> List.assoc x env
  | Wild -> invalid_arg "Eval.term_val: wildcard"

(* [match_term env t v] extends [env] so that [t] takes value [v], or fails. *)
let match_term (env : env) t v =
  match t with
  | Wild -> Some env
  | Const c -> if Value.compare c v = 0 then Some env else None
  | Var x -> (
    match List.assoc_opt x env with
    | Some w -> if Value.compare w v = 0 then Some env else None
    | None -> Some ((x, v) :: env))

let rec match_args (env : env) ts vs =
  match (ts, vs) with
  | [], [] -> Some env
  | t :: ts', v :: vs' -> (
    match match_term env t v with
    | Some env' -> match_args env' ts' vs'
    | None -> None)
  | _ -> None

(* All bindings under which every atom of [atoms] holds, starting from [envs]. *)
let rec join db atoms envs =
  match atoms with
  | [] -> envs
  | a :: rest ->
    let ts = Db.tuples db a.pred in
    let extend env = List.filter_map (fun vs -> match_args env a.args vs) ts in
    join db rest (List.concat_map extend envs)

(* A negated atom holds when no fact of [db] matches it under [env]. *)
let neg_holds db (env : env) a =
  not (List.exists (fun vs -> Option.is_some (match_args env a.args vs)) (Db.tuples db a.pred))

let other_lit_holds db (env : env) = function
  | Atom _ -> true
  | Negated a -> neg_holds db env a
  | Cmp_eq (t1, t2) -> Value.compare (term_val env t1) (term_val env t2) = 0
  | Cmp_neq (t1, t2) -> Value.compare (term_val env t1) (term_val env t2) <> 0

(* Facts derived in one round by [rules] from the current contents of [db]. *)
let derive db rules =
  List.concat_map
    (fun (head, body) ->
      let positives = List.filter_map (function Atom a -> Some a | _ -> None) body in
      let others = List.filter (function Atom _ -> false | _ -> true) body in
      let envs = join db positives [ [] ] in
      let envs = List.filter (fun env -> List.for_all (other_lit_holds db env) others) envs in
      List.map (fun env -> (head.pred, List.map (term_val env) head.args)) envs)
    rules

(* Applies [rules] until a round adds no new fact. *)
let rec fixpoint db rules =
  let derived = derive db rules in
  let added = List.fold_left (fun acc (p, vs) -> Db.add db p vs || acc) false derived in
  if added then fixpoint db rules

let model prog (strata : Stratify.t) =
  let db = Db.create () in
  List.iter
    (function
      | Fact a -> ignore (Db.add db a.pred (List.map (term_val []) a.args))
      | Rule _ | Query _ -> ())
    prog;
  let rules = List.filter_map (function Rule (h, b) -> Some (h, b) | Fact _ | Query _ -> None) prog in
  for i = 0 to strata.Stratify.top do
    let here = List.filter (fun (h, _) -> strata.Stratify.stratum h.pred = i) rules in
    fixpoint db here
  done;
  db
