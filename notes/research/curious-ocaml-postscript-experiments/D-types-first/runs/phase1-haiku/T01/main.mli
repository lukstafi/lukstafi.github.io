(** Entry point (section 1). *)

val main : unit -> unit
(** Reads all of standard input as a program. On a static error, prints [error: <category>] and exits with status 1.
    Otherwise prints the answers to the queries in program order and exits with status 0. *)
