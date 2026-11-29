import type { Program, Atom, Term, Literal, Rule } from "./types.ts";
import type { ParserModule } from "./interfaces.ts";

export class ParseFailure extends Error {}

type Tok =
  | { t: "lower" | "upper"; s: string }
  | { t: "int"; n: bigint }
  | { t: "str"; s: string }
  | { t: "not" | "count" | "<" | "<=" | "anon" | "(" | ")" | "," | "." | ":-" | "?-" | "=" | "!=" };

const fail = (): never => { throw new ParseFailure("parse"); };
const isDigit = (c: number) => c >= 48 && c <= 57;
const isLower = (c: number) => c >= 97 && c <= 122;
const isUpper = (c: number) => c >= 65 && c <= 90;
const isWord = (c: number) => isDigit(c) || isLower(c) || isUpper(c) || c === 95;

function tokenize(b: Uint8Array): Tok[] {
  const out: Tok[] = [];
  let i = 0;
  const n = b.length;
  while (i < n) {
    const c = b[i];
    if (c === 32 || c === 9 || c === 10 || c === 13) { i++; continue; }
    if (c === 37) { while (i < n && b[i] !== 10) i++; continue; }
    if (isLower(c) || isUpper(c)) {
      let j = i + 1;
      while (j < n && isWord(b[j])) j++;
      const s = Buffer.from(b.subarray(i, j)).toString("latin1");
      if (isUpper(c)) out.push({ t: "upper", s });
      else if (s === "not") out.push({ t: "not" });
      else if (s === "count") out.push({ t: "count" });
      else out.push({ t: "lower", s });
      i = j; continue;
    }
    if (c === 95) {
      if (i + 1 < n && isWord(b[i + 1])) fail();
      out.push({ t: "anon" }); i++; continue;
    }
    if (isDigit(c)) {
      let j = i;
      while (j < n && isDigit(b[j])) j++;
      if (j - i > 18) fail();
      out.push({ t: "int", n: BigInt(Buffer.from(b.subarray(i, j)).toString("latin1")) });
      i = j; continue;
    }
    if (c === 34) {
      let j = i + 1;
      const bytes: number[] = [];
      for (;;) {
        if (j >= n) fail();
        const d = b[j];
        if (d === 10) fail();
        if (d === 34) { j++; break; }
        if (d === 92) {
          const e = b[j + 1];
          if (e === 34 || e === 92) { bytes.push(e); j += 2; continue; }
          fail();
        }
        bytes.push(d); j++;
      }
      out.push({ t: "str", s: Buffer.from(bytes).toString("latin1") });
      i = j; continue;
    }
    if (c === 60) {
      if (b[i + 1] === 61) { out.push({ t: "<=" }); i += 2; } else { out.push({ t: "<" }); i++; }
      continue;
    }
    if (c === 40) { out.push({ t: "(" }); i++; continue; }
    if (c === 41) { out.push({ t: ")" }); i++; continue; }
    if (c === 44) { out.push({ t: "," }); i++; continue; }
    if (c === 46) { out.push({ t: "." }); i++; continue; }
    if (c === 61) { out.push({ t: "=" }); i++; continue; }
    if (c === 58 && b[i + 1] === 45) { out.push({ t: ":-" }); i += 2; continue; }
    if (c === 63 && b[i + 1] === 45) { out.push({ t: "?-" }); i += 2; continue; }
    if (c === 33 && b[i + 1] === 61) { out.push({ t: "!=" }); i += 2; continue; }
    fail();
  }
  return out;
}

function parse(input: Uint8Array): Program {
  const toks = tokenize(input);
  let p = 0;
  const peek = (): Tok | undefined => toks[p];
  const next = (): Tok => { const t = toks[p++]; if (!t) fail(); return t as Tok; };
  const expect = (t: string): void => { if (next().t !== t) fail(); };

  const term = (): Term => {
    const t = next();
    switch (t.t) {
      case "lower": return { k: "const", v: { k: "id", s: t.s } };
      case "str": return { k: "const", v: { k: "str", s: t.s } };
      case "int": return { k: "const", v: { k: "int", n: t.n } };
      case "upper": return { k: "var", name: t.s };
      case "anon": return { k: "anon" };
      default: return fail();
    }
  };
  const atom = (): Atom => {
    const t = next();
    if (t.t !== "lower") fail();
    const pred = (t as { s: string }).s;
    const args: Term[] = [];
    if (peek()?.t === "(") {
      p++;
      args.push(term());
      while (peek()?.t === ",") { p++; args.push(term()); }
      expect(")");
    }
    return { pred, args };
  };
  const literal = (): Literal => {
    const t = peek();
    if (!t) return fail();
    if (t.t === "not") { p++; return { k: "neg", atom: atom() }; }
    const after = toks[p + 1]?.t;
    if (t.t === "lower" && after !== "=" && after !== "!=" && after !== "<" && after !== "<=") return { k: "pos", atom: atom() };
    const l = term();
    const op = next();
    if (op.t !== "=" && op.t !== "!=" && op.t !== "<" && op.t !== "<=") return fail();
    const r = term();
    return { k: op.t === "=" ? "eq" : op.t === "!=" ? "neq" : op.t === "<" ? "lt" : "le", l, r };
  };

  const prog: Program = { facts: [], rules: [], queries: [], counts: [] };
  while (p < toks.length) {
    if (peek()!.t === "?-") {
      p++;
      let cnt = false;
      if (peek()?.t === "count") { p++; cnt = true; }
      prog.queries.push(atom());
      prog.counts.push(cnt);
      expect(".");
      continue;
    }
    const head = atom();
    const t = next();
    if (t.t === ".") { prog.facts.push(head); continue; }
    if (t.t !== ":-") fail();
    const body: Literal[] = [literal()];
    while (peek()?.t === ",") { p++; body.push(literal()); }
    expect(".");
    const r: Rule = { head, body };
    prog.rules.push(r);
  }
  return prog;
}

export const parser: ParserModule = { parse };
