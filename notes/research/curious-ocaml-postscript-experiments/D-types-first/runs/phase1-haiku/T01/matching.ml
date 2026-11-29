type subst = Value.t Ast.SMap.t

let term_value theta = function
  | Ast.Id s -> Some (Value.Ident s)
  | Ast.Num n -> Some (Value.Int n)
  | Ast.Var v -> Ast.SMap.find_opt v theta
  | Ast.Anon -> None

let match_args theta ts tu =
  if List.length ts <> List.length tu then None
  else
    let rec go theta ts tu =
      match (ts, tu) with
      | [], [] -> Some theta
      | t :: ts, v :: tu -> (
          match t with
          | Ast.Anon -> go theta ts tu
          | Ast.Var x -> (
              match Ast.SMap.find_opt x theta with
              | Some w -> if Value.equal w v then go theta ts tu else None
              | None -> go (Ast.SMap.add x v theta) ts tu)
          | Ast.Id _ | Ast.Num _ -> (
              match term_value theta t with
              | Some w when Value.equal w v -> go theta ts tu
              | _ -> None))
      | _ -> None
    in
    go theta ts tu

let instantiate theta ts =
  let rec go acc = function
    | [] -> Some (List.rev acc)
    | t :: rest -> (
        match term_value theta t with
        | Some v -> go (v :: acc) rest
        | None -> None)
  in
  go [] ts
