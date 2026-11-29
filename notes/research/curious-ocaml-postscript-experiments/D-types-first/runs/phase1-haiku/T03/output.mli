val compare_value : Types.value -> Types.value -> int
(* Total order of section 6: integers before identifiers, integers by value, identifiers bytewise. *)

val compare_tuple : Types.tuple -> Types.tuple -> int
(* Lexicographic extension of compare_value to two tuples. *)

val render_query : Eval.model -> Types.atom -> string list
(* The output lines for one query (header first, then answers), each without its line feed. *)
