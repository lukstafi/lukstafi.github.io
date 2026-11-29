open Ast

let is_anon = function Anon -> true | _ -> false
let is_const = function Const _ -> true | _ -> false

let cmp_terms = function Eq (a, b) | Neq (a, b) -> [ a; b ]

let clause_ok = function
  | Fact a -> List.for_all is_const a.args
  | Query _ -> true
  | Rule (h, body) ->
    let pos_vars =
      List.concat_map (function Pos a -> named_vars a.args | _ -> []) body
    in
    let checked =
      h.args
      @ List.concat_map
        (function Pos _ -> [] | Neg a -> a.args | Cmp c -> cmp_terms c)
        body
    in
    let anon_in_cmp =
      List.exists (function Cmp c -> List.exists is_anon (cmp_terms c) | _ -> false) body
    in
    (not (List.exists is_anon h.args))
    && (not anon_in_cmp)
    && List.for_all (fun v -> List.mem v pos_vars) (named_vars checked)

let check prog =
  if List.for_all clause_ok prog then Ok () else Error "unsafe"
