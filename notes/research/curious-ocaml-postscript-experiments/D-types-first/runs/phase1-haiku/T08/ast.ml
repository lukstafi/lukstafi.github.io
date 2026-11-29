type term =
  | Var of string
  | Anon
  | Const of Value.t

type atom = { pred : string; args : term list }

type comparison =
  | Eq of term * term
  | Neq of term * term

type literal =
  | Pos of atom
  | Neg of atom
  | Cmp of comparison

type clause =
  | Fact of atom
  | Rule of atom * literal list
  | Query of atom

type program = clause list

let atoms_of_clause = function
  | Fact a | Query a -> [ a ]
  | Rule (h, body) ->
    h :: List.filter_map (function Pos a | Neg a -> Some a | Cmp _ -> None) body

let named_vars terms =
  let rec go seen = function
    | [] -> List.rev seen
    | Var x :: rest -> if List.mem x seen then go seen rest else go (x :: seen) rest
    | _ :: rest -> go seen rest
  in
  go [] terms
