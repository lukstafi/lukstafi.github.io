(* Render a value as printed in headers and answers. *)
val show_value : Types.value -> string
(* The output lines (header and answers) for one query against a model. *)
val answer : Types.db -> Types.atom -> string list
(* The output lines (header and count) for one counting query against a model. *)
val count_answer : Types.db -> Types.atom -> string list
