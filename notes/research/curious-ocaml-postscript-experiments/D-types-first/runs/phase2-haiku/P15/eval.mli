(* The computed model: set of ground facts per predicate. *)
type model
(* [compute cs] is the model of an error-free program. *)
val compute : Types.clause list -> model
(* [compare_value a b] is the total order on values: integers first, then identifiers bytewise. *)
val compare_value : Types.value -> Types.value -> int
(* [answer m q] is the output lines (header included, no newlines) for query atom [q]. *)
val answer : model -> Types.atom -> string list
(* [count m q] is the output lines (header and count line) for counting query atom [q]. *)
val count : model -> Types.atom -> string list
