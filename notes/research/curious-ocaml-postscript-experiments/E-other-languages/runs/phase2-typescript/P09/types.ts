// Data types of the Datalog problem.

/** A value: an identifier or an integer (at most 18 digits, so bigint). */
export type Value =
  | { readonly kind: "id"; readonly name: string }
  | { readonly kind: "int"; readonly n: bigint }
  | { readonly kind: "str"; readonly s: string };

export type Term =
  | { readonly kind: "const"; readonly v: Value }
  | { readonly kind: "var"; readonly name: string }
  | { readonly kind: "anon" };

export interface Atom {
  readonly pred: string;
  readonly args: readonly Term[];
}

export type Literal =
  | { readonly kind: "pos"; readonly atom: Atom }
  | { readonly kind: "neg"; readonly atom: Atom }
  | { readonly kind: "eq"; readonly l: Term; readonly r: Term }
  | { readonly kind: "neq"; readonly l: Term; readonly r: Term }
  | { readonly kind: "lt"; readonly l: Term; readonly r: Term }
  | { readonly kind: "le"; readonly l: Term; readonly r: Term };

export type Clause =
  | { readonly kind: "fact"; readonly head: Atom }
  | { readonly kind: "rule"; readonly head: Atom; readonly body: readonly Literal[] }
  | { readonly kind: "query"; readonly atom: Atom; readonly count?: boolean };

export type Program = readonly Clause[];

export type ErrorCategory = "parse" | "arity" | "undefined" | "unsafe" | "unstratifiable";

export type TokenKind =
  | "LOWER" | "UPPER" | "ANON" | "INT" | "not"
  | "(" | ")" | "," | "." | ":-" | "?-" | "=" | "!=" | "STRING" | "<" | "<=" | "count";

export interface Token {
  readonly kind: TokenKind;
  readonly text: string;
}

/** Thrown by the lexer and parser on a parse error. */
export class ParseError extends Error {}

/** A ground fact's argument tuple. */
export type Tuple = readonly Value[];

/** The model: predicate name -> its distinct tuples. */
export type Model = ReadonlyMap<string, readonly Tuple[]>;
