(* Abstract syntax of a parsed program (SPEC 3). Types only. *)

(* A term in an atom, comparison, or query. *)
type term =
  | Const of Value.t  (* a constant: identifier or integer *)
  | Var of string     (* a named variable, name as written (begins with an uppercase letter) *)
  | Anon              (* the anonymous variable _; each occurrence is a distinct variable *)

(* An atom: predicate name and its arguments. Arity zero means no parentheses. *)
type atom = {
  pred : string;   (* predicate name *)
  args : term list (* arguments, in order; [] for arity zero *)
}

(* Comparison operator in a body literal. *)
type cmp =
  | Eq  (* = *)
  | Neq (* != *)

(* A body literal. *)
type literal =
  | Pos of atom               (* a positive atom *)
  | Neg of atom               (* a negated atom: not p(...) *)
  | Cmp of term * cmp * term  (* a comparison: t1 = t2 or t1 != t2 *)

(* A rule: head atom and a nonempty body. *)
type rule = {
  head : atom;
  body : literal list; (* nonempty, in source order *)
}

(* A clause of the program. *)
type clause =
  | Fact of atom  (* an atom followed by a period; may contain variables until checked *)
  | Rule of rule  (* head :- body. *)
  | Query of atom (* ?- atom. *)

(* A program: its clauses in source order. *)
type program = clause list

(* Static error categories (SPEC 4). The order of constructors is the reporting priority. *)
type category =
  | Parse
  | Arity
  | Unsafe
  | Unstratifiable
