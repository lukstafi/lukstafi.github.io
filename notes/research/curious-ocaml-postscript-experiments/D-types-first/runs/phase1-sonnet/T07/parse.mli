(** Parse a whole program from raw bytes; [None] on any lexical or grammar error. *)
val program : string -> Types.program option
