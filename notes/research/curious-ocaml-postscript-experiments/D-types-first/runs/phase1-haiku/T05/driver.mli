(* The whole program run (SPEC 1): from the input text to the standard output and status. *)

(* Runs the program given as text. Returns the complete standard output (every line ends
   with a line feed) and the exit status: 1 with "error: <category>" for a static error,
   otherwise 0 with the answers to the queries in program order. *)
val run : string -> string * int
