import * as fs from "fs";
import { Run } from "./interfaces";
import { lex, ParseError } from "./lexer";
import { parse } from "./parser";
import { analyze } from "./analyze";
import { evaluate, answerQuery } from "./eval";

export const run: Run = (src) => {
  let prog;
  try {
    prog = parse(lex(src));
  } catch (e) {
    if (e instanceof ParseError) return { out: "error: parse\n", status: 1 };
    throw e;
  }
  const err = analyze(prog);
  if (err) return { out: "error: " + err + "\n", status: 1 };
  const model = evaluate(prog);
  const lines: string[] = [];
  for (const c of prog) if (c.k === "query") lines.push(...answerQuery(c.atom, model, c.count));
  return { out: lines.map((l) => l + "\n").join(""), status: 0 };
};

const r = run(fs.readFileSync(0));
process.stdout.write(Buffer.from(r.out, "latin1"));
process.exitCode = r.status;
