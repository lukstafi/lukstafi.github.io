type model
(* [compute cs] is the stratified model of an error-free program. *)
val compute : Ast.clause list -> model
(* [facts m p] lists the tuples of predicate p in the model (empty if unknown). *)
val facts : model -> string -> Ast.value list list
(* [unify env args vs] extends env so every non-anonymous term equals the matching value, or None. *)
val unify : Ast.env -> Ast.term list -> Ast.value list -> Ast.env option
