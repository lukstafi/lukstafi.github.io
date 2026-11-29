import type { Program, ErrorCategory, Model, Atom, Value, Tuple } from "./types.ts";

/** parser.ts */
export interface ParserModule {
  /** Parses the whole input; returns the program, or throws ParseFailure on any lexical/grammar error. */
  parse(input: Uint8Array): Program;
}

/** check.ts */
export interface CheckModule {
  /** Returns the first static error category (parse excluded) in priority order arity, unsafe, unstratifiable, or null. */
  check(p: Program): ErrorCategory | null;
  /** Stratum number of each predicate name in a stratifiable program. */
  stratify(p: Program): Map<string, number>;
}

/** eval.ts */
export interface EvalModule {
  /** Computes the model of a checked program by stratified semi-naive evaluation. */
  evaluate(p: Program, strata: Map<string, number>): Model;
}

/** output.ts */
export interface OutputModule {
  /** Renders the answers of all queries against the model as output text (with trailing newlines). */
  answer(p: Program, m: Model): string;
  /** Total order on values: integers first by numeric value, then identifiers bytewise. */
  compareValues(a: Value, b: Value): number;
  /** Normal-form text of a value, or of an atom. */
  showAtom(a: Atom): string;
  /** Canonical key of a tuple, used for set membership. */
  tupleKey(t: Tuple): string;
}
