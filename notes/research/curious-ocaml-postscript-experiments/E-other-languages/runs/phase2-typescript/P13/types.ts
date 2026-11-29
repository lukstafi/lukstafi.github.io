// Domain types and module interfaces for the Datalog interpreter. No implementations.

export type Value = { k: "int"; n: bigint } | { k: "id"; s: string } | { k: "str"; s: string };

export type Term =
  | { k: "const"; v: Value }
  | { k: "var"; name: string }
  | { k: "anon" };

export interface Atom { pred: string; args: Term[] }

export type Literal =
  | { k: "pos"; atom: Atom }
  | { k: "neg"; atom: Atom }
  | { k: "cmp"; op: "=" | "!=" | "<" | "<="; l: Term; r: Term };

export type Clause =
  | { k: "fact"; atom: Atom }
  | { k: "rule"; head: Atom; body: Literal[] }
  | { k: "query"; atom: Atom; count?: boolean };

export type Program = Clause[];

export type ErrorCategory = "parse" | "arity" | "undefined" | "unsafe" | "unstratifiable";

/** A ground fact's argument tuple. */
export type Tuple = Value[];

/** Model: predicate name -> set of distinct tuples (insertion order, no duplicates). */
export type Model = Map<string, Tuple[]>;

/** Thrown by the parser on any lexical or grammatical error. */
export class ParseError extends Error {}

// ---- module interfaces ----

/** parse.ts: parses the whole input (one byte per char); throws ParseError on a parse error. */
export type ParseProgram = (src: string) => Program;

/** check.ts: returns the first static error category in priority order arity, unsafe, unstratifiable, or null. */
export type CheckProgram = (p: Program) => ErrorCategory | null;

/** check.ts: a stratum number for each predicate name such that negative edges strictly increase; program must be checked. */
export type Stratify = (p: Program) => Map<string, number>;

/** eval.ts: computes the stratified model of a statically valid program. */
export type ComputeModel = (p: Program, strata: Map<string, number>) => Model;

/** output.ts: total order on values: integers by value, before identifiers by byte order. */
export type CompareValues = (a: Value, b: Value) => number;

/** output.ts: the printed form of a value (identifier as written, integer decimal). */
export type ShowValue = (v: Value) => string;

/** output.ts: the answer text (header and answer lines, each ending in newline) for one query against the model. */
export type AnswerQuery = (q: Atom, m: Model, count?: boolean) => string;
