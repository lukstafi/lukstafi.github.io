import { Clause, ErrorCategory, Model, Program, Token, Value, Atom } from "./types";

// Splits bytes into tokens; throws ParseError on any lexical error.
export type Lex = (src: Uint8Array) => Token[];

// Parses tokens into a program; throws ParseError on grammar violations.
export type Parse = (toks: Token[]) => Program;

// Returns the highest-priority static error category of a program, or null if none.
export type Analyze = (prog: Program) => ErrorCategory | null;

// Assigns each predicate a stratum number satisfying section 5 (program must be valid).
export type Stratify = (prog: Program) => Map<string, number>;

// Computes the model of a valid program.
export type Evaluate = (prog: Program) => Model;

// Answers one query against the model, returning output lines (header included).
export type AnswerQuery = (q: Atom, model: Model, count?: boolean) => string[];

// Total order on values: integers by value, then identifiers by byte code.
export type CompareValues = (a: Value, b: Value) => number;

// Prints a value as in section 6.
export type ShowValue = (v: Value) => string;

// Runs the whole pipeline on input bytes; returns stdout text and exit status.
export type Run = (src: Uint8Array) => { out: string; status: number };

export type { Clause };
