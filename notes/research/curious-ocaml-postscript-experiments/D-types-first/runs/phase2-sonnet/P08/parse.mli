(** Raised on any lexical or grammatical error. *)
exception Parse_error
(** [program s] parses the whole input into clauses, or raises [Parse_error]. *)
val program : string -> Types.program
