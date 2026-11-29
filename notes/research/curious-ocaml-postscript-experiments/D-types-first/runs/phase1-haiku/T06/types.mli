(* Data of the Datalog interpreter: tokens, the syntax tree, values, and the
   two error exceptions used by the phases. There are no functions here. *)

(* A token kind from the lexical structure (SPEC section 2). *)
type token =
  | LOWER of string   (* a lowercase word other than "not" *)
  | NOT               (* the reserved word "not" *)
  | UPPER of string   (* a named variable *)
  | ANON              (* the anonymous variable "_" *)
  | INT of int        (* an integer constant, value already decoded *)
  | LPAREN            (* "(" *)
  | RPAREN            (* ")" *)
  | COMMA             (* "," *)
  | DOT               (* "." *)
  | COLONDASH         (* ":-" *)
  | QUERY             (* "?-" *)
  | EQ                (* "=" *)
  | NEQ               (* "!=" *)
  | EOF               (* end of input, added by the lexer as the last token *)

(* A ground value: an identifier (by its spelling) or an integer. *)
type value =
  | Int of int        (* an integer; always nonnegative since INT tokens are digits *)
  | Ident of string   (* an identifier; spelling as written in the input *)

(* A term in argument or comparison position. *)
type term =
  | Const of value    (* a LOWER or INT constant *)
  | Var of string     (* a named variable, spelling as written *)
  | Anon              (* the anonymous variable "_" *)

(* An atom: predicate name with its argument terms. Arity is the list length;
   a zero-arity atom has the empty list. *)
type atom = { pred : string; args : term list }

(* A body literal. *)
type literal =
  | Pos of atom       (* a positive atom *)
  | Neg of atom       (* "not" applied to an atom *)
  | Eq of term * term (* a comparison "t1 = t2" *)
  | Neq of term * term (* a comparison "t1 != t2" *)

(* A clause of a program. *)
type clause =
  | Fact of atom                    (* "atom ." *)
  | Rule of atom * literal list     (* "atom :- literal, ... ." with at least one literal *)
  | Query of atom                   (* "?- atom ." *)

(* A whole program: its clauses in input order. *)
type program = clause list

(* The static error categories of SPEC section 4, in priority order. *)
type category =
  | Parse
  | Arity
  | Unsafe
  | Unstratifiable

(* Raised by the lexer and the parser when the input is not a valid program. *)
exception Parse_error
