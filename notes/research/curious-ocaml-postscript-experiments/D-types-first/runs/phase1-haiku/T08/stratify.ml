open Ast

type strata = { level : string -> int; top : int }

exception Unstrat

let stratify prog =
  let edges =
    List.concat_map
      (function
        | Rule (h, body) ->
          List.filter_map
            (function
              | Pos a -> Some (h.pred, a.pred, false)
              | Neg a -> Some (h.pred, a.pred, true)
              | Cmp _ -> None)
            body
        | Fact _ | Query _ -> [])
      prog
  in
  let names =
    List.sort_uniq String.compare
      (List.map (fun a -> a.pred) (List.concat_map atoms_of_clause prog))
  in
  let n = List.length names in
  let s = Hashtbl.create 16 in
  let get p = match Hashtbl.find_opt s p with Some v -> v | None -> 0 in
  let rec relax () =
    let changed = ref false in
    List.iter
      (fun (h, q, neg) ->
         let need = get q + if neg then 1 else 0 in
         if need >= n then raise Unstrat;
         if get h < need then begin
           Hashtbl.replace s h need;
           changed := true
         end)
      edges;
    if !changed then relax ()
  in
  try
    relax ();
    let top = List.fold_left (fun acc p -> max acc (get p)) 0 names in
    Ok { level = get; top }
  with Unstrat -> Error "unstratifiable"
