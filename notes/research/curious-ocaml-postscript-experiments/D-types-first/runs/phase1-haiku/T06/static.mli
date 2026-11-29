(* Static checks on a parsed program (SPEC section 4). *)

(* The first failing category in the order arity, unsafe, unstratifiable, or None
   when the program passes all three checks. Parse errors are not reported here. *)
val check : Types.program -> Types.category option
