(* Static checks of SPEC 4 on a parsed program, and stratification (SPEC 5). *)

(* A stratification: a stratum number for each predicate name of the program. *)
type stratification

(* Stratum of a predicate name; 0 for a name that does not occur in the program. *)
val level : stratification -> string -> int

(* Largest stratum number of the stratification. *)
val top : stratification -> int

(* True iff every predicate name is used with one arity throughout the program. *)
val check_arity : Syntax.program -> bool

(* True iff every rule and fact satisfies the safety conditions 1 to 4 of SPEC 4. *)
val check_safety : Syntax.program -> bool

(* A minimal stratification of the program, or None if it is unstratifiable. *)
val stratify : Syntax.program -> stratification option

(* The first static error by priority arity, unsafe, unstratifiable (SPEC 4), or the
   stratification when there is none. Parse errors are not reported here. *)
val check : Syntax.program -> (stratification, Syntax.category) result
