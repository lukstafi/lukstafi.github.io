(* Grammar (SPEC 3): from text to a program, with parse errors only. *)

(* Parses the whole input as a sequence of clauses. Error on any lexical or grammatical
   violation, including a missing final period. Does not check arity or safety. *)
val parse_program : string -> (Syntax.program, string) result
