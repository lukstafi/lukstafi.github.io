(* types.ml: the kinds of things in the problem, as type definitions only. *)

(* A value: an identifier spelled as written, or an integer. *)
type value =
  | Id of string  (* an identifier (LOWER constant), spelled as written *)
  | Int of int    (* an integer (INT constant), leading zeros already dropped *)

(* A term in an atom or in a comparison. *)
type term =
  | Const of value  (* a constant with a fixed value *)
  | Var of string   (* a named variable (UPPER token) *)
  | Anon            (* the anonymous variable `_` *)

(* An atom: a predicate name and its arguments; arity zero means no arguments. *)
type atom = { pred : string; args : term list }

(* The two comparison operators. *)
type cmp_op = Eq | Neq

(* A body literal. *)
type literal =
  | Pos of atom               (* a positive atom *)
  | Neg of atom               (* a negated atom: `not atom` *)
  | Cmp of term * cmp_op * term  (* a comparison `t1 = t2` or `t1 != t2` *)

(* A clause of a program. *)
type clause =
  | Fact of atom                (* a fact: `atom.` *)
  | Rule of atom * literal list (* a rule: `head :- literal, ..., literal.` with a non-empty body *)
  | Query of atom               (* a query: `?- atom.` *)

(* A program is its clauses in source order. *)
type program = clause list

(* The categories of static error, in reporting priority order. *)
type category = Parse | Arity | Unsafe | Unstratifiable

(* A stratification: a stratum for each predicate name of the program. *)
type strata = (string * int) list

(* A lexical token. *)
type token =
  | LOWER of string  (* a lowercase word that is not `not` *)
  | KW_NOT           (* the reserved word `not` *)
  | UPPER of string  (* a named variable *)
  | ANON             (* `_` *)
  | INT of int       (* a decimal integer of at most 18 digits *)
  | LPAREN           (* `(` *)
  | RPAREN           (* `)` *)
  | COMMA            (* `,` *)
  | DOT              (* `.` *)
  | COLON_DASH       (* `:-` *)
  | QUERY_DASH       (* `?-` *)
  | EQ               (* `=` *)
  | NEQ              (* `!=` *)
  | EOF              (* the end of the input *)

(* Raised by the lexer and the parser on any input that violates sections 2 and 3. *)
exception Parse_error
