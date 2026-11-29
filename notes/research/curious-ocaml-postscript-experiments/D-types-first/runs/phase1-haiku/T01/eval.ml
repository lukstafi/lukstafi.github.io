open Ast

(* Substitutions that make the positive atoms match, each atom drawn from its own source db. *)
let rec bindings sources theta =
  match sources with
  | [] -> [ theta ]
  | (src, a) :: rest ->
      List.concat_map
        (fun tu ->
          match Matching.match_args theta a.args tu with
          | Some theta' -> bindings rest theta'
          | None -> [])
        (Db.tuples a.pred src)

(* Whether a non-positive literal holds under [theta], judged against [db]. *)
let holds db theta = function
  | Pos _ -> true
  | Neg a ->
      not
        (List.exists
           (fun tu -> Option.is_some (Matching.match_args theta a.args tu))
           (Db.tuples a.pred db))
  | Eq (x, y) -> (
      match (Matching.term_value theta x, Matching.term_value theta y) with
      | Some u, Some v -> Value.equal u v
      | _ -> false)
  | Neq (x, y) -> (
      match (Matching.term_value theta x, Matching.term_value theta y) with
      | Some u, Some v -> not (Value.equal u v)
      | _ -> false)

(* Derived facts of [rule] in semi-naive form: each positive atom in turn draws from
   [delta] (facts new in the last round) while the others draw from [m]. Negations and
   comparisons are judged in [m]. Prepends the derived (predicate, tuple) pairs to [acc]. *)
let fire m delta (h, body) acc =
  let positive = List.filter_map (function Pos a -> Some a | _ -> None) body in
  let others = List.filter (function Pos _ -> false | _ -> true) body in
  let variants =
    if positive = [] then [ [] ]
    else
      List.mapi
        (fun j _ ->
          List.mapi (fun k a -> ((if k = j then delta else m), a)) positive)
        positive
  in
  List.fold_left
    (fun acc sources ->
      List.fold_left
        (fun acc theta ->
          if List.for_all (holds m theta) others then
            match Matching.instantiate theta h.args with
            | Some tu -> (h.pred, tu) :: acc
            | None -> acc
          else acc)
        acc
        (bindings sources Ast.SMap.empty))
    acc variants

let ground a =
  match Matching.instantiate Ast.SMap.empty a.args with
  | Some tu -> tu
  | None -> invalid_arg "Eval.ground: fact is not ground"

let model prog strata =
  let rules =
    List.filter_map (function Rule (h, b) -> Some (h, b) | _ -> None) prog
  in
  let m0 =
    List.fold_left
      (fun db -> function Fact a -> Db.add a.pred (ground a) db | _ -> db)
      Db.empty prog
  in
  (* Each round fires the stratum's rules on the facts new in the previous round;
     the loop stops when a round derives nothing new. *)
  let rec rounds m delta rs =
    let derived = List.fold_left (fun acc r -> fire m delta r acc) [] rs in
    let m' = List.fold_left (fun db (p, tu) -> Db.add p tu db) m derived in
    let delta' =
      List.fold_left
        (fun d (p, tu) -> if Db.mem p tu m then d else Db.add p tu d)
        Db.empty derived
    in
    if Db.size delta' = 0 then m' else rounds m' delta' rs
  in
  let rec stratum_loop m i =
    if i > Stratify.max_stratum strata then m
    else
      let rs =
        List.filter (fun (h, _) -> Stratify.stratum strata h.pred = i) rules
      in
      stratum_loop (rounds m m rs) (i + 1)
  in
  stratum_loop m0 0
