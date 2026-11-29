(* Bottom-up evaluation of the model (SPEC.md section 5). *)

(* The model: the facts of every predicate name, after evaluation. *)
type db

(* Computes the model from the program's facts and rules, stratum by stratum, given a stratification; assumes the program passed Check.check. *)
val run : Ast.program -> (string -> int) -> db

(* The argument lists of all facts of a predicate in the model, each fact once, in no particular order; [] for an empty predicate. *)
val facts : db -> string -> Ast.value list list
