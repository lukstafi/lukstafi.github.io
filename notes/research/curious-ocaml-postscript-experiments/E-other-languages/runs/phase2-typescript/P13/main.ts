import * as fs from "fs";
import { checkProgram, stratify } from "./check";
import { computeModel } from "./eval";
import { answerQuery } from "./output";
import { parseProgram } from "./parse";
import { ParseError, Program } from "./types";

const src = fs.readFileSync(0).toString("latin1");
let prog: Program;
try {
  prog = parseProgram(src);
} catch (e) {
  if (!(e instanceof ParseError)) throw e;
  process.stdout.write("error: parse\n");
  process.exit(1);
}
const err = checkProgram(prog);
if (err) {
  process.stdout.write("error: " + err + "\n");
  process.exit(1);
}
const model = computeModel(prog, stratify(prog));
let out = "";
for (const c of prog) if (c.k === "query") out += answerQuery(c.atom, model, c.count === true);
process.stdout.write(Buffer.from(out, "latin1"));
