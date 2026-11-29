open Types

let show_value = function Int n -> string_of_int n | Sym s -> s

let show_term = function Const c -> show_value c | Var v -> v | Anon -> "_"

let answer (db : db) (q : atom) : string list =
  let header =
    "?- " ^ q.pred
    ^ (if q.args = [] then ""
       else "(" ^ String.concat ", " (List.map show_term q.args) ^ ")")
    ^ "."
  in
  let vars =
    List.fold_left
      (fun acc t -> match t with Var v when not (List.mem v acc) -> acc @ [ v ] | _ -> acc)
      [] q.args
  in
  let facts = try Hashtbl.find db q.pred with Not_found -> TupleSet.empty in
  let tuples =
    TupleSet.fold
      (fun t acc ->
         match Eval.match_args [] q.args t with
         | Some s -> List.map (fun v -> List.assoc v s) vars :: acc
         | None -> acc)
      facts []
  in
  let tuples = List.sort_uniq compare_tuple tuples in
  let lines =
    if vars = [] then [ (if tuples <> [] then "yes" else "no") ]
    else if tuples = [] then [ "no" ]
    else
      List.map
        (fun t ->
           String.concat ", "
             (List.map2 (fun v x -> v ^ " = " ^ show_value x) vars t))
        tuples
  in
  header :: lines
