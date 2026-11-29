(* Stratification (SPEC sections 4 and 5). *)

(* A stratification: [stratum p] is the least stratum of predicate name [p] (0 for a name that no rule mentions); [top] is the largest stratum of any name. *)
type t = { stratum : string -> int; top : int }

(* [stratify p] is [Some s] with [s] a stratification of [p], or [None] when [p] has a cycle through a negative edge (SPEC section 4, unstratifiable). *)
val stratify : Ast.program -> t option
