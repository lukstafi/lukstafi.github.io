(* A stratification: level p is s(p) for each predicate name, top the largest level in use. Names without rules have level 0. *)
type strata = { level : string -> int; top : int }

(* A stratification of the program's rules, or Error "unstratifiable" when a negative dependency lies on a cycle. *)
val stratify : Ast.program -> (strata, string) result
