// Types and module interfaces for the Datalog interpreter. No implementations here.

export type Value = { k: "int"; n: bigint } | { k: "id"; s: string } | { k: "str"; s: string };

export type Term =
  | { k: "const"; v: Value }
  | { k: "var"; name: string; idx: number } // idx: per-clause index of the named variable
  | { k: "anon" };

export interface Atom { pred: string; args: Term[] }

export type Literal =
  | { k: "pos"; atom: Atom }
  | { k: "neg"; atom: Atom }
  | { k: "eq"; l: Term; r: Term }
  | { k: "neq"; l: Term; r: Term }
  | { k: "lt"; l: Term; r: Term }
  | { k: "le"; l: Term; r: Term };

export interface Rule { head: Atom; body: Literal[]; nvars: number }
export interface Fact { pred: string; args: Value[] }

// Clauses in program order (facts with variables are kept as rules-free "badFact" to be reported unsafe).
export type Clause =
  | { k: "fact"; atom: Atom; nvars: number }
  | { k: "rule"; rule: Rule }
  | { k: "query"; atom: Atom; count?: boolean };

export type Token =
  | { t: "lower" | "upper"; s: string }
  | { t: "int"; n: bigint }
  | { t: "str"; s: string }
  | { t: "not" | "anon" | "(" | ")" | "," | "." | ":-" | "?-" | "=" | "!=" | "<" | "<=" | "count" };

export type ErrorCategory = "parse" | "arity" | "undefined" | "unsafe" | "unstratifiable";

export interface Lexer {
  /** Splits the input bytes into tokens; returns null if there is a lexical error. */
  tokenize(input: Uint8Array): Token[] | null;
}

export interface Parser {
  /** Parses tokens into clauses; returns null on a parse error. */
  parse(tokens: Token[]): Clause[] | null;
}

export interface Checker {
  /** Returns the first static error category (arity, unsafe, unstratifiable) or null if the program is fine. */
  check(clauses: Clause[]): ErrorCategory | null;
  /** Gives each predicate name its stratum number; only valid for a checked program. */
  stratify(clauses: Clause[]): Map<string, number>;
}

export type Model = Map<string, Fact[]>;

export interface Evaluator {
  /** Computes the stratified model of a checked program. */
  evaluate(clauses: Clause[], strata: Map<string, number>): Model;
}

export interface Printer {
  /** Total order on values: integers by value first, then identifiers by byte code. */
  compareValues(a: Value, b: Value): number;
  /** Prints a value as written in output. */
  showValue(v: Value): string;
  /** Answers one query against the model: header line and answer lines. */
  answer(query: Atom, model: Model, count?: boolean): string[];
}
