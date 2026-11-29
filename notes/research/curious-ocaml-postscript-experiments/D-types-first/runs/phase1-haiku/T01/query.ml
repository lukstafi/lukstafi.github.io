open Ast

let arg_text = function
  | Id s -> s
  | Num n -> string_of_int n
  | Var v -> v
  | Anon -> "_"

let header a =
  "?- " ^ a.pred
  ^ (if a.args = [] then ""
     else "(" ^ String.concat ", " (List.map arg_text a.args) ^ ")")
  ^ "."

(* Distinct named variables in order of first occurrence. *)
let distinct_vars ts =
  let rec dedup seen = function
    | [] -> []
    | v :: rest ->
        if List.mem v seen then dedup seen rest else v :: dedup (v :: seen) rest
  in
  dedup [] (List.filter_map (function Var v -> Some v | _ -> None) ts)

let answer db q =
  let vars = distinct_vars q.args in
  let matches =
    List.filter_map
      (fun tu -> Matching.match_args Ast.SMap.empty q.args tu)
      (Db.tuples q.pred db)
  in
  let body =
    if vars = [] then (if matches = [] then [ "no" ] else [ "yes" ])
    else
      let rows =
        List.map (fun th -> List.map (fun v -> Ast.SMap.find v th) vars) matches
        |> List.sort_uniq (List.compare Value.compare)
      in
      if rows = [] then [ "no" ]
      else
        List.map
          (fun row ->
            String.concat ", "
              (List.map2 (fun v x -> v ^ " = " ^ Value.to_string x) vars row))
          rows
  in
  header q :: body
