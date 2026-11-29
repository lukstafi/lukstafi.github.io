import * as fs from "fs";
import { check, stratify } from "./checks";
import { evaluate } from "./eval";
import { lex } from "./lexer";
import { render } from "./output";
import { parse } from "./parser";
import { StaticError } from "./types";

const main = (): void => {
  const src = fs.readFileSync(0).toString("latin1");
  try {
    const prog = parse(lex(src));
    const err = check(prog);
    if (err) throw new StaticError(err);
    const out = render(prog, evaluate(prog, stratify(prog)));
    fs.writeSync(1, out);
  } catch (e) {
    if (e instanceof StaticError) { fs.writeSync(1, "error: " + e.category + "\n"); process.exitCode = 1; }
    else throw e;
  }
};
main();
