(* Output lines for queries (SPEC section 6). *)

(* The output lines of one query against the model, without line feeds: the
   header "?- atom." followed by "yes", "no", or one line per distinct tuple of
   named-variable values in ascending order. *)
val lines : Eval.model -> Types.atom -> string list
