// Core data types of the Datalog interpreter.

export type Value = { k: "int"; n: bigint } | { k: "id"; s: string } | { k: "str"; s: string };

export type Term =
  | { k: "const"; v: Value }
  | { k: "var"; name: string }
  | { k: "anon" };

export interface Atom {
  pred: string;
  args: Term[];
}

export type Literal =
  | { k: "pos"; atom: Atom }
  | { k: "neg"; atom: Atom }
  | { k: "cmp"; op: "=" | "!=" | "<" | "<="; l: Term; r: Term };

export type Clause =
  | { k: "fact"; atom: Atom }
  | { k: "rule"; head: Atom; body: Literal[] }
  | { k: "query"; atom: Atom; count?: boolean };

export type Program = Clause[];

export type Token =
  | { k: "lower"; s: string }
  | { k: "upper"; s: string }
  | { k: "anon" }
  | { k: "int"; n: bigint }
  | { k: "not" }
  | { k: "count" }
  | { k: "str"; s: string }
  | { k: "punct"; s: "(" | ")" | "," | "." | ":-" | "?-" | "=" | "!=" | "<" | "<=" };

export type ErrorCategory = "parse" | "arity" | "undefined" | "unsafe" | "unstratifiable";

// A ground fact's tuple of values.
export type Tuple = Value[];

// Result of evaluating a program: the model, per predicate.
export interface Model {
  // all tuples of a predicate, as a list
  tuples(pred: string): Tuple[];
}
