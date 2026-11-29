(* Shared data types of the Datalog interpreter (SPEC sections 2 to 4). *)

(* A constant value. *)
type value =
  | Int of int  (* an integer, by its numeric value *)
  | Id of string  (* a lowercase identifier, by its spelling *)

(* A term in an atom or a comparison. *)
type term =
  | Const of value  (* a LOWER or INT constant *)
  | Var of string  (* a named variable (UPPER token), spelling as written *)
  | Wild  (* the anonymous variable [_] *)

(* An atom: a predicate name and its arguments; [args = []] for arity 0. *)
type atom = { pred : string; args : term list }

(* A body literal. *)
type literal =
  | Atom of atom  (* a positive atom *)
  | Negated of atom  (* [not] applied to an atom *)
  | Cmp_eq of term * term  (* [t1 = t2] *)
  | Cmp_neq of term * term  (* [t1 != t2] *)

(* A clause of the program. *)
type clause =
  | Fact of atom  (* an atom followed by a dot *)
  | Rule of atom * literal list  (* a head and a non-empty body *)
  | Query of atom  (* [?- atom.] *)

(* A program is its clauses in source order. *)
type program = clause list

(* A lexical token. *)
type token =
  | Lower of string  (* a LOWER token, spelling as written *)
  | Upper of string  (* an UPPER token, spelling as written *)
  | Anon  (* the token [_] *)
  | Integer of int  (* an INT token, by its value *)
  | Not  (* the reserved word [not] *)
  | Lparen  (* [(] *)
  | Rparen  (* [)] *)
  | Comma  (* [,] *)
  | Dot  (* [.] *)
  | Neck  (* [:-] *)
  | Ask  (* [?-] *)
  | Equal  (* [=] *)
  | Unequal  (* [!=] *)

(* A static error category, in priority order (SPEC section 4). *)
type category =
  | Parse  (* the input breaks sections 2 and 3 *)
  | Arity  (* a predicate name is used with two arities *)
  | Unsafe  (* a rule or fact breaks a safety condition *)
  | Unstratifiable  (* a negative edge lies on a cycle *)
