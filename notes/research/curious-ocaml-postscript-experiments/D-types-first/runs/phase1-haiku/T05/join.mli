(* Matching of atoms against a database under an assignment of values to named variables. *)

(* A partial assignment of values to named variables. *)
type subst

(* The assignment that assigns nothing. *)
val empty : subst

(* The value bound to a named variable, if any. *)
val lookup : subst -> string -> Value.t option

(* The value of a term: the constant's value, or the value of a bound named variable;
   None for an unbound named variable and for _. *)
val term_value : subst -> Syntax.term -> Value.t option

(* All extensions of the assignment under which the atom matches some fact of the database
   (SPEC 5: each _ matches any value). Empty when no fact matches. *)
val extend : Db.t -> subst -> Syntax.atom -> subst list

(* True iff no fact of the database matches the atom under the assignment; the negation
   test of SPEC 5. The atom's named variables must be bound by the assignment. *)
val no_match : Db.t -> subst -> Syntax.atom -> bool
