import * as fs from "node:fs";
import { lexer } from "./lexer";
import { parser } from "./parser";
import { checker } from "./checker";
import { evaluator } from "./evaluator";
import { printer } from "./printer";

function main(): number {
  const input = fs.readFileSync(0);
  const toks = lexer.tokenize(input);
  const clauses = toks ? parser.parse(toks) : null;
  if (!clauses) { fs.writeSync(1, "error: parse\n"); return 1; }
  const err = checker.check(clauses);
  if (err) { fs.writeSync(1, "error: " + err + "\n"); return 1; }
  const model = evaluator.evaluate(clauses, checker.stratify(clauses));
  const out: string[] = [];
  for (const c of clauses) if (c.k === "query") out.push(...printer.answer(c.atom, model, c.count));
  if (out.length) fs.writeSync(1, Buffer.from(out.join("\n") + "\n", "latin1"));
  return 0;
}
process.exitCode = main();
