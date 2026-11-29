// Domain types and module interfaces (no implementations).

/** A value: identifier or integer (BigInt, up to 18 digits). */
export type Value = { kind: "int"; n: bigint } | { kind: "id"; s: string } | { kind: "str"; s: string };

/** A term as written in the source. */
export type Term =
  | { kind: "const"; v: Value }
  | { kind: "var"; name: string }
  | { kind: "anon" };

export interface Atom { pred: string; args: Term[] }

export type Literal =
  | { kind: "pos"; atom: Atom }
  | { kind: "neg"; atom: Atom }
  | { kind: "eq"; l: Term; r: Term }
  | { kind: "neq"; l: Term; r: Term }
  | { kind: "lt"; l: Term; r: Term }
  | { kind: "le"; l: Term; r: Term };

/** Facts have an empty body; rules a non-empty one. */
export interface Rule { head: Atom; body: Literal[] }
export interface Program { clauses: Rule[]; queries: Atom[]; counts: boolean[] }

export type Token =
  | { t: "lower" | "upper" | "not" | "string"; s: string }
  | { t: "int"; n: bigint }
  | { t: "anon" | "(" | ")" | "," | "." | ":-" | "?-" | "=" | "!=" | "<" | "<=" | "count" };

export type ErrorCategory = "parse" | "arity" | "undefined" | "unsafe" | "unstratifiable";

/** Ground fact tuple. */
export type Tuple = Value[];
/** Model: predicate name -> set of tuples (keyed by canonical string). */
export type Model = Map<string, Map<string, Tuple>>;

export class StaticError extends Error {
  constructor(public category: ErrorCategory) { super(category); }
}

// ---- module interfaces ----
/** lexer.ts: splits latin1-decoded source into tokens; throws StaticError("parse"). */
export type LexFn = (src: string) => Token[];
/** parser.ts: parses tokens into a Program; throws StaticError("parse"). */
export type ParseFn = (toks: Token[]) => Program;
/** checks.ts: returns first error category in priority order arity, unsafe, unstratifiable, or null. */
export type CheckFn = (p: Program) => ErrorCategory | null;
/** checks.ts: stratum number per predicate for a statically valid program. */
export type StratifyFn = (p: Program) => Map<string, number>;
/** eval.ts: computes the model of a valid program. */
export type EvalFn = (p: Program, strata: Map<string, number>) => Model;
/** output.ts: renders all query answers as output text (lines end with \n). */
export type RenderFn = (p: Program, m: Model) => string;
/** values.ts: total order on values, ints before ids. */
export type CompareFn = (a: Value, b: Value) => number;
/** values.ts: canonical string key of a tuple. */
export type KeyFn = (t: Tuple) => string;
/** values.ts: printed form of a value or term. */
export type ShowValueFn = (v: Value) => string;
