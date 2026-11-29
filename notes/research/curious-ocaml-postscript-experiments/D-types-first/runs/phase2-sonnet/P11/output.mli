(* Render a value as printed in headers and answers. *)
val show_value : Types.value -> string
(* The output lines (header and answers) for one query against a model. *)
val answer : Types.db -> Types.atom -> string list
(* Header and count line of a counting query. *)
val count : Types.db -> Types.atom -> string list
