(* Parses a whole program under SPEC sections 2 and 3. Error "parse" for any input that breaks them, including an unfinished last clause. *)
val parse : string -> (Ast.program, string) result
