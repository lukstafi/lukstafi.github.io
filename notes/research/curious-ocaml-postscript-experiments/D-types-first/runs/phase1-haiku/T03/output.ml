open Types

let compare_value a b =
  match (a, b) with
  | Int x, Int y -> compare x y
  | Ident x, Ident y -> String.compare x y
  | Int _, Ident _ -> -1
  | Ident _, Int _ -> 1

let rec compare_tuple a b =
  match (a, b) with
  | [], [] -> 0
  | [], _ -> -1
  | _, [] -> 1
  | x :: xs, y :: ys ->
      let c = compare_value x y in
      if c <> 0 then c else compare_tuple xs ys

let value_to_string = function
  | Int n -> string_of_int n
  | Ident s -> s

let term_to_string = function
  | Const v -> value_to_string v
  | Var s -> s
  | Anon -> "_"

let header (a : atom) =
  let args =
    if a.args = [] then ""
    else "(" ^ String.concat ", " (List.map term_to_string a.args) ^ ")"
  in
  "?- " ^ a.pred ^ args ^ "."

(* Named variables of the query in order of first occurrence, without duplicates. *)
let named_in_order terms =
  List.fold_left
    (fun acc t ->
      match t with
      | Var v when not (List.mem v acc) -> acc @ [ v ]
      | _ -> acc)
    [] terms

let render_query (m : Eval.model) (a : atom) : string list =
  let matches =
    List.filter_map (fun tup -> Eval.unify a.args tup []) (Eval.tuples m a.pred)
  in
  let names = named_in_order a.args in
  let body =
    if matches = [] then [ "no" ]
    else if names = [] then [ "yes" ]
    else begin
      let rows =
        List.map (fun s -> List.map (fun x -> List.assoc x s) names) matches
        |> List.sort_uniq compare_tuple
      in
      List.map
        (fun row ->
          String.concat ", "
            (List.map2 (fun x v -> x ^ " = " ^ value_to_string v) names row))
        rows
    end
  in
  header a :: body
