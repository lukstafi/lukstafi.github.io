import { readFileSync } from "node:fs";
import { parser, ParseFailure } from "./parser.ts";
import { checker } from "./check.ts";
import { evaluator } from "./eval.ts";
import { output } from "./output.ts";

function run(): [string, number] {
  const input = readFileSync(0);
  let prog;
  try {
    prog = parser.parse(input);
  } catch (e) {
    if (e instanceof ParseFailure) return ["error: parse\n", 1];
    throw e;
  }
  const err = checker.check(prog);
  if (err) return [`error: ${err}\n`, 1];
  const model = evaluator.evaluate(prog, checker.stratify(prog));
  return [output.answer(prog, model), 0];
}

const [text, code] = run();
process.stdout.write(Buffer.from(text, "latin1"),() => process.exit(code));
