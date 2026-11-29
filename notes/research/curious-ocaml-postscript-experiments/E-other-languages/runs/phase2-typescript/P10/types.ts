// Domain types and module interfaces for the Datalog interpreter. No implementations here.

export type Value = { k: "int"; v: bigint } | { k: "id"; s: string } | { k: "str"; s: string };

export type Term =
  | { k: "const"; val: Value }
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

export interface Rule { head: Atom; body: Literal[] }

export type Clause =
  | { k: "fact"; atom: Atom }
  | { k: "rule"; rule: Rule }
  | { k: "query"; atom: Atom; count?: boolean };

export type Program = Clause[];

export type ErrorCategory = "parse" | "arity" | "undefined" | "unsafe" | "unstratifiable";

export type Token =
  | { k: "lower" | "upper"; s: string }
  | { k: "int"; v: bigint }
  | { k: "str"; s: string }
  | { k: "count" | "<" | "<="
    | "not" | "anon" | "(" | ")" | "," | "." | ":-" | "?-" | "=" | "!=" };

/** A ground tuple of values. */
export type Tuple = Value[];

/** A set of tuples of one predicate, with insertion and lookup by bound columns. */
export interface Relation {
  readonly tuples: Tuple[];
  /** Adds the tuple; returns true iff it was new. */
  add(t: Tuple): boolean;
  has(t: Tuple): boolean;
  /** Tuples agreeing with `pattern` at every non-null position. */
  lookup(pattern: (Value | null)[]): Tuple[];
}

/** predicate name -> relation */
export type Database = Map<string, Relation>;

export interface LexerModule {
  /** Splits bytes (as a latin1 string) into tokens; throws ParseError on a lexical error. */
  tokenize(src: string): Token[];
}
export interface ParserModule {
  /** Parses tokens into a program; throws ParseError on a grammar error. */
  parse(tokens: Token[]): Program;
}
export interface CheckerModule {
  /** Returns the first static error category in priority order, or null. */
  check(p: Program): ErrorCategory | null;
  /** Stratum number of each predicate for a program without static errors. */
  stratify(p: Program): Map<string, number>;
}
export interface ValueModule {
  /** Total order: ints before ids, ints numerically, ids bytewise. */
  compareValues(a: Value, b: Value): number;
  /** Canonical string key; equal values have equal keys. */
  valueKey(v: Value): string;
  /** Printed form of a value. */
  showValue(v: Value): string;
  /** Creates an empty relation. */
  newRelation(arity: number): Relation;
}
export interface EvalModule {
  /** Computes the model of a checked program. */
  evaluate(p: Program, strata: Map<string, number>): Database;
}
export interface QueryModule {
  /** Output lines (header and answers) for all queries, in program order. */
  answerQueries(p: Program, db: Database): string[];
}

export class ParseError extends Error {}
