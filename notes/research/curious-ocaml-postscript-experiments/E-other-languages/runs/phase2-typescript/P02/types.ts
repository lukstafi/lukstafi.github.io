// Domain types and module interfaces for the Datalog interpreter. No implementation.

export type Value = { k: "int"; n: bigint } | { k: "id"; s: string } | { k: "str"; s: string };

export type Term =
  | { k: "const"; v: Value }
  | { k: "var"; name: string }
  | { k: "anon" };

export interface Atom { pred: string; args: Term[] }

export type Literal =
  | { k: "pos"; atom: Atom }
  | { k: "neg"; atom: Atom }
  | { k: "eq"; l: Term; r: Term }
  | { k: "neq"; l: Term; r: Term }
  | { k: "lt"; l: Term; r: Term }
  | { k: "le"; l: Term; r: Term };

export type Clause =
  | { k: "fact"; atom: Atom }
  | { k: "rule"; head: Atom; body: Literal[] }
  | { k: "query"; atom: Atom; count?: boolean };

export type Program = Clause[];

export type Token =
  | { t: "lower"; s: string }
  | { t: "not" }
  | { t: "count" }
  | { t: "str"; s: string }
  | { t: "upper"; s: string }
  | { t: "anon" }
  | { t: "int"; n: bigint }
  | { t: "punct"; s: "(" | ")" | "," | "." | ":-" | "?-" | "=" | "!=" | "<" | "<=" };

export type ErrorCategory = "parse" | "arity" | "undefined" | "unsafe" | "unstratifiable";

/** A ground fact: predicate plus values. */
export interface Fact { pred: string; vals: Value[] }

export interface Lexer {
  /** Splits input into tokens; throws ParseError on any lexical error. */
  tokenize(src: string): Token[];
}
export interface Parser {
  /** Parses tokens into clauses per the grammar; throws ParseError on syntax error. */
  parse(tokens: Token[]): Program;
}
export interface Checker {
  /** Returns the highest-priority static error category of the program, or null. */
  check(p: Program): ErrorCategory | null;
  /** For an error-free program, gives each predicate its stratum number. */
  stratify(p: Program): Map<string, number>;
}
export interface Evaluator {
  /** Computes the stratified model: predicate name -> facts of that predicate. */
  model(p: Program, strata: Map<string, number>): Map<string, Fact[]>;
}
export interface Printer {
  /** Renders the output text (all queries) against the model. */
  answers(p: Program, model: Map<string, Fact[]>): string;
  /** Total order on values: integers first numerically, then identifiers by bytes. */
  compareValues(a: Value, b: Value): number;
  /** Normal-form text of a value. */
  showValue(v: Value): string;
}

export class ParseError extends Error {}
