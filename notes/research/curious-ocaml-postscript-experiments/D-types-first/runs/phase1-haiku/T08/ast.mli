(* A term in an atom or a comparison. *)
type term =
  | Var of string  (* a named variable, name as written *)
  | Anon  (* the anonymous variable _; each occurrence is a distinct, unreported variable *)
  | Const of Value.t  (* a LOWER or INT constant *)

(* A predicate name applied to terms; args is [] for an arity-0 atom. *)
type atom = { pred : string; args : term list }

type comparison =
  | Eq of term * term  (* t1 = t2 *)
  | Neq of term * term  (* t1 != t2 *)

type literal =
  | Pos of atom  (* a positive body atom *)
  | Neg of atom  (* a negated body atom, not p(...) *)
  | Cmp of comparison  (* a comparison in a body *)

type clause =
  | Fact of atom  (* atom. *)
  | Rule of atom * literal list  (* head :- body, with at least one literal, in source order *)
  | Query of atom  (* ?- atom. *)

(* The clauses of a program, in source order. *)
type program = clause list

(* Every atom of a clause: head and body atoms of a rule, the atom of a fact or query. Comparisons give none. *)
val atoms_of_clause : clause -> atom list

(* The distinct named variables among the terms, in order of first occurrence; _ is excluded. *)
val named_vars : term list -> string list
