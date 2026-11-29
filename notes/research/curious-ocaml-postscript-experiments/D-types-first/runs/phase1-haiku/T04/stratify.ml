open Ast

type t = { stratum : string -> int; top : int }

let stratify prog =
  (* edges (head, body predicate, negative?) for every atom of every rule body *)
  let edges =
    List.concat_map
      (function
        | Rule (h, body) ->
          List.filter_map
            (function
              | Atom a -> Some (h.pred, a.pred, false)
              | Negated a -> Some (h.pred, a.pred, true)
              | Cmp_eq _ | Cmp_neq _ -> None)
            body
        | Fact _ | Query _ -> [])
      prog
  in
  let s : (string, int) Hashtbl.t = Hashtbl.create 16 in
  List.iter
    (fun c -> List.iter (fun a -> Hashtbl.replace s a.pred 0) (
        match c with
        | Fact a | Query a -> [ a ]
        | Rule (h, body) -> h :: List.filter_map (function Atom a | Negated a -> Some a | _ -> None) body))
    prog;
  let n = Hashtbl.length s in
  let find p = match Hashtbl.find_opt s p with Some k -> k | None -> 0 in
  (* Raise strata until no edge is violated; a stratum above n means a cycle through a negative edge. *)
  let rec relax () =
    let changed = ref false in
    let over = ref false in
    List.iter
      (fun (h, q, neg) ->
        let need = find q + if neg then 1 else 0 in
        if need > find h then begin
          Hashtbl.replace s h need;
          changed := true;
          if need > n then over := true
        end)
      edges;
    if !over then false else if !changed then relax () else true
  in
  if relax () then
    let top = Hashtbl.fold (fun _ k acc -> max k acc) s 0 in
    Some { stratum = find; top }
  else None
