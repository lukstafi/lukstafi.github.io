(* Answers to queries and their output lines (SPEC.md section 6). *)

(* The total order of section 6: every integer before every identifier; integers by value; identifiers by byte codes, a proper prefix first. *)
val compare_value : Ast.value -> Ast.value -> int

(* The printed form of a value: decimal integer without leading zeros, or the identifier as written. *)
val show_value : Ast.value -> string

(* The output lines for one query against the model: the header "?- ..." followed by the answer lines, without line feeds. *)
val answer : Eval.db -> Ast.atom -> string list
