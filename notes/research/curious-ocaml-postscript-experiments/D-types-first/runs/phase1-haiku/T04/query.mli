(* Answers to queries (SPEC section 6). *)

(* [answer db q] is the output lines for the query atom [q] against the model [db]: the header line, then the answer lines, each without its line feed. *)
val answer : Db.t -> Ast.atom -> string list
