(** A value a constant denotes: an integer or an identifier. *)
type value = Int of int | Id of string | Str of string

(** A term: a constant, a named variable, or the anonymous variable. *)
type term = Const of value | Var of string | Anon

(** An atom: predicate name and argument list (empty list = arity 0). *)
type atom = { pred : string; args : term list }

(** A body literal. *)
type literal = Pos of atom | Neg of atom | Eq of term * term | Neq of term * term | Lt of term * term | Le of term * term

(** A top-level clause. *)
type clause = Fact of atom | Rule of atom * literal list | Query of atom | Count of atom

(** Total order on values: integers first by numeric value, then identifiers bytewise. *)
val compare_value : value -> value -> int

(** Prints a value as in the spec (identifier as written, integer in decimal). *)
val string_of_value : value -> string

(** Prints a term: constant, variable name, or "_". *)
val string_of_term : term -> string
