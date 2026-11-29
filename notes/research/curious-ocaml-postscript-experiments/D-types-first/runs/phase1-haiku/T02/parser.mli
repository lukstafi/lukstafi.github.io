(* Recursive-descent parser for the grammar of SPEC.md section 3. *)

(* Parses the whole input as a program; raises Ast.Parse_error if it is not a sequence of well-formed clauses (including a missing final "."). *)
val parse : string -> Ast.program
