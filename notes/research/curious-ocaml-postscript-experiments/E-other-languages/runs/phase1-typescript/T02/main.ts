import * as fs from "node:fs";
import { ParseError } from "./types.ts";
import type { ErrorCategory, Program } from "./types.ts";
import { lexer } from "./lexer.ts";
import { parser } from "./parser.ts";
import { checker } from "./checker.ts";
import { evaluator } from "./eval.ts";
import { queries } from "./query.ts";

function main(): number {
  const src = fs.readFileSync(0).toString("latin1");
  let prog: Program;
  let err: ErrorCategory | null = null;
  try {
    prog = parser.parse(lexer.tokenize(src));
  } catch (e) {
    if (!(e instanceof ParseError)) throw e;
    process.stdout.write("error: parse\n");
    return 1;
  }
  err = checker.check(prog);
  if (err) {
    process.stdout.write("error: " + err + "\n");
    return 1;
  }
  const db = evaluator.evaluate(prog, checker.stratify(prog));
  const lines = queries.answerQueries(prog, db);
  if (lines.length) fs.writeSync(1, Buffer.from(lines.join("\n") + "\n", "latin1"));
  return 0;
}

process.exitCode = main();
