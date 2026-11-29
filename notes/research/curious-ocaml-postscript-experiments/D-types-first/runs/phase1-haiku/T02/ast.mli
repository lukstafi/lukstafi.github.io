(* Abstract syntax of Datalog programs (SPEC.md sections 2 and 3). *)

(* A ground constant. *)
type value =
  | Ident of string  (* an identifier, spelling as written in the input *)
  | Int of int       (* an integer; leading zeros are not represented *)

(* A term in an atom or a comparison. *)
type term =
  | Const of value   (* a LOWER or INT constant *)
  | Var of string    (* a named variable (UPPER token), name as written *)
  | Anon             (* the anonymous variable "_" *)

(* An atom; arity is the length of args, and zero when args is empty. *)
type atom = { pred : string; args : term list }

(* A body literal. *)
type literal =
  | Pos of atom          (* p(t1, ..., tn) *)
  | Neg of atom          (* not p(t1, ..., tn) *)
  | Eq of term * term    (* t1 = t2 *)
  | Neq of term * term   (* t1 != t2 *)

(* A rule; body is never empty. *)
type rule = { head : atom; body : literal list }

(* A clause of a program. *)
type clause =
  | Fact of atom     (* a fact, ending in "." *)
  | Rule of rule     (* a rule *)
  | Query of atom    (* a query, "?- atom." *)

(* A program: its clauses in input order. *)
type program = clause list

(* Raised by Lexer and Parser on any input that violates sections 2 and 3. *)
exception Parse_error
