(* Vocabulary of the Datalog interpreter: values, terms, literals, clauses, tokens, errors. *)

type value =
  | Int of int          (* an integer constant, leading zeros already removed by value *)
  | Ident of string     (* a lowercase constant, spelled as written *)

type term =
  | Const of value      (* a constant denoting a value *)
  | Var of string       (* a named variable, spelled as written *)
  | Anon                (* the anonymous variable _, a distinct variable at each occurrence *)

type atom = {
  pred : string;        (* predicate name; the same name always has the same arity *)
  args : term list;     (* arguments; [] for an atom of arity zero *)
}

type literal =
  | Pos of atom                 (* a positive body atom *)
  | Neg of atom                 (* a negated body atom *)
  | Eq of term * term           (* a comparison t1 = t2 *)
  | Neq of term * term          (* a comparison t1 != t2 *)

type clause =
  | Fact of atom                (* a fact: atom followed by a full stop *)
  | Rule of atom * literal list (* a rule: head and a non-empty body *)
  | Query of atom               (* a query: ?- atom *)

type program = clause list      (* the clauses in source order *)

type tuple = value list         (* the argument values of a ground fact *)

type token =
  | LOWER of string             (* a lowercase word other than not *)
  | NOT                         (* the reserved word not *)
  | UPPER of string             (* a named variable *)
  | ANON                        (* the token _ *)
  | INT of int                  (* a digit sequence of at most 18 digits *)
  | LPAREN
  | RPAREN
  | COMMA
  | DOT
  | IMPLIES                     (* :- *)
  | QUERY                       (* ?- *)
  | EQ                          (* = *)
  | NEQ                         (* != *)

type category =
  | Parse                       (* the input breaks the lexical or grammatical rules *)
  | Arity                       (* one predicate name used with two arities *)
  | Unsafe                      (* a variable rule of section 4 is violated *)
  | Unstratifiable              (* a negative edge lies on a cycle *)
