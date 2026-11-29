(* Operations on ground values and tuples of values (SPEC section 5 and 6). *)

(* Total order on values: every integer precedes every identifier; integers by
   numeric value; identifiers by byte-wise comparison with prefixes first. *)
val compare : Types.value -> Types.value -> int

(* Equality of values: same integer, or identifiers with the same spelling. *)
val equal : Types.value -> Types.value -> bool

(* Lexicographic order on tuples of values, using [compare] on components. *)
val compare_tuple : Types.value list -> Types.value list -> int

(* Printed form: decimal with no leading zeros for integers, the spelling for identifiers. *)
val to_string : Types.value -> string
