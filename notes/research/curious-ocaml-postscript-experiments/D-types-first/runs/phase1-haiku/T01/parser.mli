(** Grammar of section 3. *)

val parse : string -> (Ast.program, string) result
(** The program in the input, or [Error msg] when the input is not a program (a lexical or syntactic error).
    Does not check arity, safety or stratification. *)
