import * as fs from "node:fs";
import type { MainModule } from "./interfaces.js";
import { ParseError } from "./types.js";
import type { ErrorCategory, Program } from "./types.js";
import { tokenize } from "./lexer.js";
import { parse } from "./parser.js";
import { check } from "./checker.js";
import { evaluate } from "./eval.js";
import { answer } from "./query.js";

export const run: MainModule["run"] = (input) => {
  let prog: Program;
  try {
    prog = parse(tokenize(input));
  } catch (e) {
    if (e instanceof ParseError) return ["error: parse\n", 1];
    throw e;
  }
  const err: ErrorCategory | null = check(prog);
  if (err) return ["error: " + err + "\n", 1];
  const model = evaluate(prog);
  const lines: string[] = [];
  for (const c of prog) if (c.kind === "query") lines.push(...answer(c.atom, model, c.count));
  return [lines.map((l) => l + "\n").join(""), 0];
};

const [text, status] = run(fs.readFileSync(0));
fs.writeSync(1, text);
process.exitCode = status;
