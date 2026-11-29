import * as fs from "fs";
import { ParseError, ErrorCategory } from "./types";
import { lexer } from "./lexer";
import { parser } from "./parser";
import { checker } from "./checker";
import { evaluator } from "./evaluator";
import { printer } from "./printer";

function run(): { out: string; code: number } {
  const src = fs.readFileSync(0).toString("latin1");
  let prog;
  try {
    prog = parser.parse(lexer.tokenize(src));
  } catch (e) {
    if (e instanceof ParseError) return { out: "error: parse\n", code: 1 };
    throw e;
  }
  const err: ErrorCategory | null = checker.check(prog);
  if (err !== null) return { out: "error: " + err + "\n", code: 1 };
  const model = evaluator.model(prog, checker.stratify(prog));
  return { out: printer.answers(prog, model), code: 0 };
}

const r = run();
fs.writeSync(1, r.out);
process.exitCode = r.code;
