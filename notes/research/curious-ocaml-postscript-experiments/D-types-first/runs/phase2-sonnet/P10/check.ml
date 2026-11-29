open Types

let atoms_of_clause = function
  | Fact a | Query a | CountQuery a -> [ a ]
  | Rule (h, b) ->
    h :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) b

let arity_ok prog =
  let tbl = Hashtbl.create 16 in
  List.for_all (fun c ->
      List.for_all (fun a ->
          let n = List.length a.args in
          match Hashtbl.find_opt tbl a.pred with
          | None -> Hashtbl.add tbl a.pred n; true
          | Some m -> m = n)
        (atoms_of_clause c))
    prog

let has_anon = List.exists (fun t -> t = Anon)
let vars ts = List.filter_map (function Var v -> Some v | _ -> None) ts

let rule_safe h body =
  let pos = List.concat_map (function Pos a -> vars a.args | _ -> []) body in
  let needed =
    vars h.args
    @ List.concat_map (function
        | Neg a -> vars a.args
        | Eq (x, y) | Neq (x, y) | Lt (x, y) | Le (x, y) -> vars [ x; y ]
        | Pos _ -> []) body
  in
  (not (has_anon h.args))
  && List.for_all (function
      | Eq (x, y) | Neq (x, y) | Lt (x, y) | Le (x, y) -> not (has_anon [ x; y ])
      | _ -> true) body
  && List.for_all (fun v -> List.mem v pos) needed

let safe prog =
  List.for_all (function
      | Fact a -> vars a.args = [] && not (has_anon a.args)
      | Query _ | CountQuery _ -> true
      | Rule (h, b) -> rule_safe h b) prog

(* edges: (head, body pred, negative) *)
let edges prog =
  List.concat_map (function
      | Rule (h, b) ->
        List.filter_map (function
            | Pos a -> Some (h.pred, a.pred, false)
            | Neg a -> Some (h.pred, a.pred, true)
            | _ -> None) b
      | _ -> []) prog

let defined_ok prog =
  let d = Hashtbl.create 16 in
  List.iter (function
      | Fact a | Rule (a, _) -> Hashtbl.replace d a.pred ()
      | _ -> ()) prog;
  List.for_all (function
      | Fact _ -> true
      | Query a | CountQuery a -> Hashtbl.mem d a.pred
      | Rule (_, b) ->
        List.for_all (function
            | Pos a | Neg a -> Hashtbl.mem d a.pred
            | _ -> true) b) prog

let check prog =
  if not (arity_ok prog) then Error Arity
  else if not (defined_ok prog) then Error Undefined
  else if not (safe prog) then Error Unsafe
  else begin
    let es = edges prog in
    let reach = Hashtbl.create 64 in
    let succ = Hashtbl.create 64 in
    List.iter (fun (h, q, _) -> Hashtbl.add succ h q) es;
    let rec dfs src n =
      if not (Hashtbl.mem reach (src, n)) then begin
        Hashtbl.add reach (src, n) ();
        List.iter (dfs src) (Hashtbl.find_all succ n)
      end
    in
    let srcs = List.sort_uniq compare (List.map (fun (_, q, _) -> q) es) in
    List.iter (fun q -> dfs q q) srcs;
    if List.exists (fun (h, q, neg) -> neg && Hashtbl.mem reach (q, h)) es
    then Error Unstratifiable
    else begin
      let st = Hashtbl.create 64 in
      let get p = try Hashtbl.find st p with Not_found -> 0 in
      let changed = ref true in
      while !changed do
        changed := false;
        List.iter (fun (h, q, neg) ->
            let need = get q + (if neg then 1 else 0) in
            if get h < need then (Hashtbl.replace st h need; changed := true))
          es
      done;
      Ok get
    end
  end
