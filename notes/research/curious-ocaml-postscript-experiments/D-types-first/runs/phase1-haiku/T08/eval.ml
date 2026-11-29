open Ast

let fact_of_atom env (a : atom) : Db.fact =
  ( a.pred,
    List.map (fun t -> Option.get (Matcher.value_of env t)) a.args )

(* All assignments that match the positive atoms, left to right. *)
let envs_of_positives db atoms =
  List.fold_left
    (fun envs a ->
       List.concat_map
         (fun env ->
            List.filter_map
              (fun vals -> Matcher.match_args env a.args vals)
              (Db.facts_of db a.pred))
         envs)
    [ [] ]
    atoms

let neg_holds db env (a : atom) =
  List.exists
    (fun vals -> match Matcher.match_args env a.args vals with Some _ -> true | None -> false)
    (Db.facts_of db a.pred)

let cmp_holds env = function
  | Eq (t1, t2) | Neq (t1, t2) as c ->
    (match Matcher.value_of env t1, Matcher.value_of env t2 with
     | Some a, Some b ->
       (match c with Eq _ -> Value.equal a b | _ -> not (Value.equal a b))
     | _ -> false)

let derive db = function
  | Rule (h, body) ->
    let pos = List.filter_map (function Pos a -> Some a | _ -> None) body in
    let others = List.filter (function Pos _ -> false | _ -> true) body in
    envs_of_positives db pos
    |> List.filter (fun env ->
        List.for_all
          (function
            | Neg a -> not (neg_holds db env a)
            | Cmp c -> cmp_holds env c
            | Pos _ -> true)
          others)
    |> List.map (fun env -> fact_of_atom env h)
  | Fact _ | Query _ -> []

let model prog (strata : Stratify.strata) =
  let init =
    List.fold_left
      (fun db c -> match c with Fact a -> Db.add (fact_of_atom [] a) db | _ -> db)
      Db.empty prog
  in
  let rules = List.filter (function Rule _ -> true | _ -> false) prog in
  let head_pred = function Rule (h, _) -> h.pred | _ -> "" in
  let db = ref init in
  for i = 0 to strata.top do
    let rs = List.filter (fun c -> strata.level (head_pred c) = i) rules in
    let changed = ref true in
    while !changed do
      changed := false;
      let snapshot = !db in
      List.iter
        (fun c ->
           List.iter
             (fun f ->
                if not (Db.mem f !db) then begin
                  db := Db.add f !db;
                  changed := true
                end)
             (derive snapshot c))
        rs
    done
  done;
  !db
