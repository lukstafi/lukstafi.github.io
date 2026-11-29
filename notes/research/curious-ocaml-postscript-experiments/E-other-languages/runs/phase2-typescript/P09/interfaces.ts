import type { Atom, ErrorCategory, Model, Program, Token, Value, Tuple } from "./types.js";

export interface LexerModule {
  /** Splits bytes into tokens (longest match); throws ParseError on lexical errors. */
  tokenize(input: Uint8Array): Token[];
}

export interface ParserModule {
  /** Parses tokens into a program per the grammar; throws ParseError. */
  parse(tokens: readonly Token[]): Program;
}

export interface CheckerModule {
  /** Returns the highest-priority static error category of a parsed program, or null. */
  check(p: Program): ErrorCategory | null;
}

export interface EvalModule {
  /** Computes the stratified model of an error-free program. */
  evaluate(p: Program): Model;
}

export interface ValuesModule {
  /** Total order: ints by value before ids by byte order; negative/zero/positive. */
  compareValues(a: Value, b: Value): number;
  /** Unique string key for a value. */
  valueKey(v: Value): string;
  /** Printed form of a value. */
  showValue(v: Value): string;
  /** Equality of values. */
  equalValues(a: Value, b: Value): boolean;
}

export interface QueryModule {
  /** Output lines (header and answers) for a query atom against a model. */
  answer(q: Atom, m: Model, count?: boolean): string[];
}

export interface MainModule {
  /** Whole pipeline: input bytes to [stdout text, exit status]. */
  run(input: Uint8Array): [string, number];
}

export type _Unused = Tuple;
