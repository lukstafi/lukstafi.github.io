open Types

let show_value = function Int n -> string_of_int n | Sym s -> s
  | Str s ->
    let b = Buffer.create 16 in
    Buffer.add_char b '"';
    String.iter (function '"' -> Buffer.add_string b "\\\"" | '\\' -> Buffer.add_string b "\\\\"
                        | c -> Buffer.add_char b c) s;
    Buffer.add_char b '"';
    Buffer.contents b

let show_term = function Const c -> show_value c | Var v -> v | Anon -> "_"

let header_of prefix (q : atom) =
  prefix ^ q.pred
  ^ (if q.args = [] then ""
     else "(" ^ String.concat ", " (List.map show_term q.args) ^ ")")
  ^ "."

let tuples_of (db : db) (q : atom) =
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
  (vars, List.sort_uniq compare_tuple tuples)

let count (db : db) (q : atom) : string list =
  let vars, tuples = tuples_of db q in
  let n = if vars = [] then (if tuples <> [] then 1 else 0) else List.length tuples in
  [ header_of "?- count " q; "count = " ^ string_of_int n ]

let answer (db : db) (q : atom) : string list =
  let header = header_of "?- " q in
  let vars, tuples = tuples_of db q in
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
