type strata = int Ast.SMap.t

let edges prog =
  List.concat_map
    (function
      | Ast.Rule (h, body) ->
          List.filter_map
            (function
              | Ast.Pos a -> Some (h.Ast.pred, a.Ast.pred, false)
              | Ast.Neg a -> Some (h.Ast.pred, a.Ast.pred, true)
              | Ast.Eq _ | Ast.Neq _ -> None)
            body
      | Ast.Fact _ | Ast.Query _ -> [])
    prog

let stratum s p = match Ast.SMap.find_opt p s with Some v -> v | None -> 0

let max_stratum s = Ast.SMap.fold (fun _ v acc -> max v acc) s 0

let compute prog =
  let es = edges prog in
  let names =
    List.sort_uniq String.compare (List.concat_map (fun (h, q, _) -> [ h; q ]) es)
  in
  let n = List.length names in
  (* Relax s(h) >= s(q) (+1 for a negative edge) until stable. A stable assignment
     is a stratification; if some value exceeds n the constraints cycle through a
     negative edge, so no stratification exists. *)
  let rec loop s =
    let changed = ref false in
    let s' =
      List.fold_left
        (fun s (h, q, neg) ->
          let need = stratum s q + if neg then 1 else 0 in
          if stratum s h < need then begin
            changed := true;
            Ast.SMap.add h need s
          end
          else s)
        s es
    in
    if not !changed then Some s'
    else if Ast.SMap.exists (fun _ v -> v > n) s' then None
    else loop s'
  in
  loop Ast.SMap.empty
