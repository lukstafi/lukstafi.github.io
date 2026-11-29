(* The output lines for one query under SPEC section 6: the header line, then the yes, no or tuple lines. *)
val answer : Db.t -> Ast.atom -> string list

(* The normal form of an atom as printed in a header, e.g. "path(a, X)" or "go". *)
val atom_to_string : Ast.atom -> string
