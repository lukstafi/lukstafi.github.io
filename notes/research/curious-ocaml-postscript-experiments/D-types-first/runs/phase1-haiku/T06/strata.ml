(* Dependency graph and stratification: see strata.mli. *)

open Types

module SMap = Map.Make (String)
module SSet = Set.Make (String)

(* Edges (head, body predicate, negative?) for every positive and negated body atom. *)
let edges (program : program) : (string * string * bool) list =
  List.concat_map
    (fun c ->
      match c with
      | Rule (h, body) ->
        List.filter_map
          (fun l ->
            match l with
            | Pos a -> Some (h.pred, a.pred, false)
            | Neg a -> Some (h.pred, a.pred, true)
            | Eq _ | Neq _ -> None)
          body
      | Fact _ | Query _ -> [])
    program

(* True when target is reached from source along zero or more edges. *)
let reaches es source target =
  let rec go visited frontier =
    match frontier with
    | [] -> false
    | x :: rest ->
      if x = target then true
      else if SSet.mem x visited then go visited rest
      else
        let next = List.filter_map (fun (h, q, _) -> if h = x then Some q else None) es in
        go (SSet.add x visited) (next @ rest)
  in
  go SSet.empty [ source ]

let unstratifiable program =
  let es = edges program in
  List.exists (fun (h, q, neg) -> neg && reaches es q h) es

let levels program =
  let es = edges program in
  let s = ref SMap.empty in
  let get p = Option.value ~default:0 (SMap.find_opt p !s) in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter
      (fun (h, q, neg) ->
        let need = get q + if neg then 1 else 0 in
        if get h < need then begin
          s := SMap.add h need !s;
          changed := true
        end)
      es
  done;
  let top = SMap.fold (fun _ v acc -> max v acc) !s 0 in
  (get, top)
