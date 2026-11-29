(** Syntax trees of a parsed program (sections 2 to 4). *)

module SMap : Map.S with type key = string
(** Maps keyed by predicate name. *)

(** A term in an atom, a comparison or a query. *)
type term =
  | Id of string    (** a LOWER constant, e.g. [a] *)
  | Num of int      (** an INT constant, value only; [007] is [Num 7] *)
  | Var of string   (** a named variable, e.g. [X] *)
  | Anon            (** the anonymous variable [_]; each occurrence is distinct *)

(** An atom. The arity is [List.length args]; an atom without parentheses has [args = []]. *)
type atom = { pred : string; args : term list }

(** A body literal. *)
type literal =
  | Pos of atom          (** a positive atom *)
  | Neg of atom          (** a negated atom: [not p(...)] *)
  | Eq of term * term    (** a comparison [t1 = t2] *)
  | Neq of term * term   (** a comparison [t1 != t2] *)

(** A clause, in input order. *)
type clause =
  | Fact of atom                      (** [atom .] *)
  | Rule of atom * literal list       (** [atom :- literal, ... .]; the body is non-empty *)
  | Query of atom                     (** [?- atom .] *)

type program = clause list

(** The static error categories of section 4, in priority order. *)
type category =
  | Parse
  | Arity
  | Unsafe
  | Unstratifiable

val category_name : category -> string
(** ["parse"], ["arity"], ["unsafe"] or ["unstratifiable"], as printed after [error: ]. *)
