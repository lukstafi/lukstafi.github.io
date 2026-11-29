open Types

(* A string is printed in quotes, with backslash and double quote escaped. *)
let show_string s =
  let buf = Buffer.create (String.length s + 2) in
  Buffer.add_char buf '"';
  String.iter
    (fun c ->
       match c with
       | '\\' -> Buffer.add_string buf "\\\\"
       | '"' -> Buffer.add_string buf "\\\""
       | c -> Buffer.add_char buf c)
    s;
  Buffer.add_char buf '"';
  Buffer.contents buf

let show_value = function
  | Int n -> string_of_int n
  | Sym s -> s
  | Str s -> show_string s

let show_term = function Const c -> show_value c | Var v -> v | Anon -> "_"

let header_of ?(prefix = "?- ") (q : atom) =
  prefix ^ q.pred
  ^ (if q.args = [] then ""
     else "(" ^ String.concat ", " (List.map show_term q.args) ^ ")")
  ^ "."

(* The distinct tuples of the named variables that match the query's atom. *)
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

let answer (db : db) (q : atom) : string list =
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
  header_of q :: lines

(* A counting query: the number of answer lines the ordinary query would print, or 0
   for "no". With no named variables the tuple list has at most one (empty) tuple, so the
   same count gives 1 for "yes" and 0 for "no". *)
let count_answer (db : db) (q : atom) : string list =
  let _, tuples = tuples_of db q in
  [ header_of ~prefix:"?- count " q;
    "count = " ^ string_of_int (List.length tuples) ]
