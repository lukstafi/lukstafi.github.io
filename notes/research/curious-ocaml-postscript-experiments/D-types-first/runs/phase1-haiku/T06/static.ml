(* Static checks: see static.mli. *)

open Types

module SMap = Map.Make (String)

(* Every atom of a clause, heads and bodies included. *)
let atoms_of_clause c =
  match c with
  | Fact a | Query a -> [ a ]
  | Rule (h, body) ->
    h :: List.filter_map (fun l -> match l with Pos a | Neg a -> Some a | Eq _ | Neq _ -> None) body

let arity_ok program =
  let table = ref SMap.empty in
  let ok = ref true in
  List.iter
    (fun c ->
      List.iter
        (fun a ->
          let n = List.length a.args in
          match SMap.find_opt a.pred !table with
          | None -> table := SMap.add a.pred n !table
          | Some m -> if m <> n then ok := false)
        (atoms_of_clause c))
    program;
  !ok

let vars_of_terms ts = List.filter_map (fun t -> match t with Var x -> Some x | Const _ | Anon -> None) ts

let safe_clause c =
  match c with
  | Query _ -> true
  | Fact a -> List.for_all (fun t -> match t with Const _ -> true | Var _ | Anon -> false) a.args
  | Rule (h, body) ->
    let positive_vars =
      List.concat_map (fun l -> match l with Pos a -> vars_of_terms a.args | _ -> []) body
    in
    let bound x = List.mem x positive_vars in
    let no_anon ts = not (List.mem Anon ts) in
    no_anon h.args
    && List.for_all bound (vars_of_terms h.args)
    && List.for_all
         (fun l ->
           match l with
           | Pos _ -> true
           | Neg a -> List.for_all bound (vars_of_terms a.args)
           | Eq (t1, t2) | Neq (t1, t2) ->
             no_anon [ t1; t2 ] && List.for_all bound (vars_of_terms [ t1; t2 ]))
         body

let check program =
  if not (arity_ok program) then Some Arity
  else if not (List.for_all safe_clause program) then Some Unsafe
  else if Strata.unstratifiable program then Some Unstratifiable
  else None
