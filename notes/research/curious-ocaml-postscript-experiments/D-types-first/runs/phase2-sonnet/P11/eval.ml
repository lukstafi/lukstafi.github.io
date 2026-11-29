open Types

let get (db : db) p = try Hashtbl.find db p with Not_found -> TupleSet.empty

(* Match terms against a tuple extending subst; None on mismatch. *)
let match_args subst args tup =
  let rec go subst args tup =
    match args, tup with
    | [], [] -> Some subst
    | Anon :: a, _ :: t -> go subst a t
    | Const c :: a, v :: t -> if compare_value c v = 0 then go subst a t else None
    | Var x :: a, v :: t ->
      (match List.assoc_opt x subst with
       | Some w -> if compare_value w v = 0 then go subst a t else None
       | None -> go ((x, v) :: subst) a t)
    | _ -> None
  in
  go subst args tup

let value_of subst = function
  | Const c -> c
  | Var x -> List.assoc x subst
  | Anon -> assert false

let model (strata : strata) clauses : db =
  let db : db = Hashtbl.create 16 in
  let add p t = Hashtbl.replace db p (TupleSet.add t (get db p)) in
  let rules = ref [] in
  List.iter
    (function
      | Fact a ->
        add a.pred (List.map (function Const c -> c | _ -> assert false) a.args)
      | Rule (h, b) -> rules := (h, b) :: !rules
      | Query _ | CountQuery _ -> ())
    clauses;
  let stratum p = try List.assoc p strata with Not_found -> 0 in
  let k = List.fold_left (fun m (_, s) -> max m s) 0 strata in
  for i = 0 to k do
    let rs = List.filter (fun (h, _) -> stratum h.pred = i) !rules in
    (* delta: facts new in the last round, per predicate; initially everything *)
    let delta = ref (Hashtbl.copy db) in
    let first = ref true in
    while !first || Hashtbl.length !delta > 0 do
      first := false;
      let newf : (string * tuple, unit) Hashtbl.t = Hashtbl.create 64 in
      List.iter
        (fun (h, body) ->
           let poss = List.filter_map (function Pos a -> Some a | _ -> None) body in
           let rest = List.filter (function Pos _ -> false | _ -> true) body in
           let check subst =
             List.for_all
               (function
                 | Neg a ->
                   not (TupleSet.exists
                          (fun t -> match_args subst a.args t <> None) (get db a.pred))
                 | Eq (a, b) -> compare_value (value_of subst a) (value_of subst b) = 0
                 | Neq (a, b) -> compare_value (value_of subst a) (value_of subst b) <> 0
                 | Lt (a, b) -> compare_value (value_of subst a) (value_of subst b) < 0
                 | Le (a, b) -> compare_value (value_of subst a) (value_of subst b) <= 0
                 | Pos _ -> true)
               rest
           in
           let emit subst =
             if check subst then begin
               let t = List.map (value_of subst) h.args in
               if not (TupleSet.mem t (get db h.pred)) then Hashtbl.replace newf (h.pred, t) ()
             end
           in
           let rec join j atoms idx subst =
             match atoms with
             | [] -> emit subst
             | a :: more ->
               let src = if idx = j then get !delta a.pred else get db a.pred in
               TupleSet.iter
                 (fun t ->
                    match match_args subst a.args t with
                    | Some s -> join j more (idx + 1) s
                    | None -> ())
                 src
           in
           if poss = [] then emit []
           else List.iteri (fun j _ -> join j poss 0 []) poss)
        rs;
      let nd : db = Hashtbl.create 16 in
      Hashtbl.iter
        (fun (p, t) () ->
           add p t;
           Hashtbl.replace nd p (TupleSet.add t (get nd p)))
        newf;
      delta := nd
    done
  done;
  db
