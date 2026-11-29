(** A value: integer, identifier, or string. *)
type value = Int of int | Id of string | Str of string
(** A term: constant, named variable, or anonymous variable. *)
type term = Const of value | Var of string | Anon
(** An atom: predicate name and argument terms. *)
type atom = { pred : string; args : term list }
(** A body literal. *)
type literal =
  | Pos of atom | Neg of atom
  | Eq of term * term | Neq of term * term
  | Lt of term * term | Le of term * term
(** A top-level clause. *)
type clause = Fact of atom | Rule of atom * literal list | Query of atom
            | CountQuery of atom
(** A whole program, clauses in source order. *)
type program = clause list
(** A ground tuple. *)
type tuple = value list
(** A set of tuples with insertion-ordered rows. *)
type relation = { set : (tuple, unit) Hashtbl.t; mutable rows : tuple list }
(** The model: predicate name to relation. *)
type model = (string, relation) Hashtbl.t
(** The static error categories. *)
type static_error = Parse | Arity | Undefined | Unsafe | Unstratifiable
