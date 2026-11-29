(* output.mli: the lines printed for queries (SPEC section 6). *)

(* The total order on values of SPEC section 6: integers before identifiers, integers by value, identifiers by bytes. *)
val compare_value : Types.value -> Types.value -> int

(* The lines for one query against the model: the header `?- ...` first, then the answer lines, without line feeds. *)
val answer_lines : Eval.model -> Types.atom -> string list
