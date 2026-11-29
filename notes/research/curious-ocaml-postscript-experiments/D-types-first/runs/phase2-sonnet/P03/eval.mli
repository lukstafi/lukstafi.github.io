(* The final set of ground facts. *)
type model
(* [compute cs strata] is the model of the program's facts and rules under the given stratification. *)
val compute : Types.clause list -> (string -> int) -> model
(* [answer m q] is the output lines (header first) for query atom [q] against [m]. *)
val answer : model -> Types.atom -> string list

(* [answer_count m q] is the output lines for the counting query on atom [q]. *)
val answer_count : model -> Types.atom -> string list
