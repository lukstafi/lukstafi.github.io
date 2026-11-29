(* Operations on values (SPEC sections 5 and 6). *)

(* [compare a b] orders values: every Int precedes every Id; Ints by value; Ids by byte codes, a proper prefix first. *)
val compare : Ast.value -> Ast.value -> int

(* [to_string v] is [v] as printed in output: an identifier as written, an integer in decimal without leading zeros. *)
val to_string : Ast.value -> string
