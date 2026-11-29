(* check.mli: static checks and stratification (SPEC section 4). *)

(* The name printed after `error: ` for a category: "parse", "arity", "unsafe" or "unstratifiable". *)
val category_name : Types.category -> string

(* The first category of static error in the order parse, arity, unsafe, unstratifiable, or None if the program has none. Parse errors are never reported here; they are raised by Parser. *)
val check : Types.program -> Types.category option

(* A stratification with the least strata, giving a stratum to every predicate name occurring in the program; only meaningful when check returns None. *)
val stratify : Types.program -> Types.strata
