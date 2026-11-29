type env = (string * Value.t) list

let rec match_args env terms vals =
  match terms, vals with
  | [], [] -> Some env
  | t :: ts, v :: vs ->
    (match t with
     | Ast.Anon -> match_args env ts vs
     | Ast.Const c -> if Value.equal c v then match_args env ts vs else None
     | Ast.Var x ->
       (match List.assoc_opt x env with
        | Some w -> if Value.equal w v then match_args env ts vs else None
        | None -> match_args ((x, v) :: env) ts vs))
  | _ -> None

let value_of env = function
  | Ast.Const c -> Some c
  | Ast.Var x -> List.assoc_opt x env
  | Ast.Anon -> None
