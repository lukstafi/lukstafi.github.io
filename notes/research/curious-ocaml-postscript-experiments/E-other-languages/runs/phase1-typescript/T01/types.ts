// Core data types of the Datalog interpreter.

export type Value = { k: "id"; s: string } | { k: "int"; n: bigint };

export type Term =
  | { k: "const"; v: Value }
  | { k: "var"; name: string }
  | { k: "anon" };

export interface Atom { pred: string; args: Term[] }

export type Literal =
  | { k: "pos"; atom: Atom }
  | { k: "neg"; atom: Atom }
  | { k: "eq"; l: Term; r: Term }
  | { k: "neq"; l: Term; r: Term };

export interface Rule { head: Atom; body: Literal[] }

export interface Program {
  facts: Atom[];   // the program's facts (may contain variables before checking)
  rules: Rule[];
  queries: Atom[]; // in program order
}

export type ErrorCategory = "parse" | "arity" | "unsafe" | "unstratifiable";

export type Tuple = Value[];

/** A model: for each predicate name, its ground facts keyed by canonical string. */
export type Model = Map<string, Map<string, Tuple>>;
