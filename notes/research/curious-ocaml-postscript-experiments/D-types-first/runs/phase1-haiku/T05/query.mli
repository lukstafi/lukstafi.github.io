(* Answers to one query against the model, as output lines (SPEC 6). *)

(* The lines for the query: the header "?- ..." followed by the answer lines, without
   line feeds. *)
val render : Db.t -> Syntax.atom -> string list
