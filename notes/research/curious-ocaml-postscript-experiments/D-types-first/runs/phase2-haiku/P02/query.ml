open Ast

let escape_string s =
  let b = Buffer.create (String.length s + 2) in
  String.iter (function
      | '\\' -> Buffer.add_string b "\\\\"
      | '"' -> Buffer.add_string b "\\\""
      | c -> Buffer.add_char b c) s;
  Buffer.contents b

let value_to_string = function
  | Id s -> s
  | Int n -> string_of_int n
  | Str s -> "\"" ^ escape_string s ^ "\""

let term_to_string = function
  | Const v -> value_to_string v
  | Var x -> x
  | Anon -> "_"

let rec compare_tuple a b =
  match a, b with
  | [], [] -> 0
  | x :: xs, y :: ys -> let c = compare_value x y in if c <> 0 then c else compare_tuple xs ys
  | [], _ -> -1
  | _, [] -> 1

let atom_to_string a =
  a.pred
  ^ (if a.args = [] then ""
     else "(" ^ String.concat ", " (List.map term_to_string a.args) ^ ")")

(* Distinct named variables in order of first occurrence, and the distinct matching tuples. *)
let matches m a =
  let vars =
    List.fold_left (fun acc t -> match t with
        | Var x when not (List.mem x acc) -> acc @ [x]
        | _ -> acc) [] a.args in
  let tuples =
    List.filter_map (fun f ->
        match Eval.unify [] a.args f with
        | Some env -> Some (List.map (fun x -> List.assoc x env) vars)
        | None -> None) (Eval.facts m a.pred) in
  (vars, List.sort_uniq compare_tuple tuples)

let answer m a =
  let header = "?- " ^ atom_to_string a ^ "." in
  let vars, tuples = matches m a in
  let lines =
    if vars = [] then [if tuples = [] then "no" else "yes"]
    else if tuples = [] then ["no"]
    else List.map (fun t ->
        String.concat ", "
          (List.map2 (fun x v -> x ^ " = " ^ value_to_string v) vars t)) tuples in
  header :: lines

let count_answer m a =
  let header = "?- count " ^ atom_to_string a ^ "." in
  let vars, tuples = matches m a in
  let n =
    if vars = [] then (if tuples = [] then 0 else 1)
    else List.length tuples in
  [header; "count = " ^ string_of_int n]
