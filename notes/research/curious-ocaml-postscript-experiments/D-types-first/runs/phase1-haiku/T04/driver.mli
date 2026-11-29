(* The whole program run (SPEC section 1). *)

(* [run input] is the complete standard output for the Datalog program [input], with a line feed after every line, and the exit status: 1 with the single line [error: <category>] for a static error, otherwise 0. *)
val run : string -> string * int
