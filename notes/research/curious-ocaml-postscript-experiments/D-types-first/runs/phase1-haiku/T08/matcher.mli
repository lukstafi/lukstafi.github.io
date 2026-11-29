(* An assignment of values to named variables. *)
type env = (string * Value.t) list

(* Matches terms against values pairwise under env: constants and bound variables must equal, unbound variables are bound, _ matches anything. None on mismatch. *)
val match_args : env -> Ast.term list -> Value.t list -> env option

(* The value of a term under env: a constant's value or a bound variable's value; None for _ and unbound variables. *)
val value_of : env -> Ast.term -> Value.t option
