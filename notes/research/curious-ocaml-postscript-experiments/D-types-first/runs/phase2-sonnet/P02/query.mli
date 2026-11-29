(* [value_to_string v] prints a value in normal form. *)
val value_to_string : Ast.value -> string
(* [answer m a] is the output lines (header included) for query atom a against model m. *)
val answer : Eval.model -> Ast.atom -> string list
val count_answer : Eval.model -> Ast.atom -> string list
