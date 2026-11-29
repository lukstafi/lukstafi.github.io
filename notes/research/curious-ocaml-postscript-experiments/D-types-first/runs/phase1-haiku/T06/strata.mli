(* The predicate dependency graph and stratification (SPEC sections 4 and 5). *)

(* True when some negative dependency edge from h to q lies on a cycle, i.e. h is
   reachable from q along zero or more edges. Only rules contribute edges. *)
val unstratifiable : Types.program -> bool

(* The minimal stratification of a program that is stratifiable: a stratum
   function on predicate names (0 for names that are not in the graph) and the
   largest stratum value. *)
val levels : Types.program -> (string -> int) * int
