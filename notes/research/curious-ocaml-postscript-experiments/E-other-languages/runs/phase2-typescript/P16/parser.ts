import { Parse } from "./interfaces";
import { ParseError } from "./lexer";
import { Atom, Clause, Literal, Term, Token } from "./types";

export const parse: Parse = (toks) => {
  let p = 0;
  const peek = (o = 0): Token | undefined => toks[p + o];
  const fail = (): never => { throw new ParseError("parse"); };
  const isP = (t: Token | undefined, s: string) => t !== undefined && t.k === "punct" && t.s === s;
  const expectP = (s: string) => { if (!isP(peek(), s)) fail(); p++; };

  const term = (): Term => {
    const t = peek();
    if (!t) return fail();
    p++;
    switch (t.k) {
      case "lower": return { k: "const", v: { k: "id", s: t.s } };
      case "str": return { k: "const", v: { k: "str", s: t.s } };
      case "int": return { k: "const", v: { k: "int", n: t.n } };
      case "upper": return { k: "var", name: t.s };
      case "anon": return { k: "anon" };
      default: return fail();
    }
  };
  const atom = (): Atom => {
    const t = peek();
    if (!t || t.k !== "lower") return fail();
    p++;
    const args: Term[] = [];
    if (isP(peek(), "(")) {
      p++;
      args.push(term());
      while (isP(peek(), ",")) { p++; args.push(term()); }
      expectP(")");
    }
    return { pred: t.s, args };
  };
  const literal = (): Literal => {
    const t = peek();
    if (!t) return fail();
    if (t.k === "not") { p++; return { k: "neg", atom: atom() }; }
    const nx = peek(1);
    const cmpNext = isP(nx, "=") || isP(nx, "!=") || isP(nx, "<") || isP(nx, "<=");
    if (t.k === "lower" && !cmpNext) return { k: "pos", atom: atom() };
    const l = term();
    const o = peek();
    if (!(isP(o, "=") || isP(o, "!=") || isP(o, "<") || isP(o, "<="))) return fail();
    p++;
    const r = term();
    return { k: "cmp", op: (o as { s: "=" | "!=" | "<" | "<=" }).s, l, r };
  };

  const prog: Clause[] = [];
  while (p < toks.length) {
    if (isP(peek(), "?-")) {
      p++;
      let count = false;
      if (peek()?.k === "count") { p++; count = true; }
      const a = atom();
      expectP(".");
      prog.push({ k: "query", atom: a, count });
      continue;
    }
    const head = atom();
    if (isP(peek(), ".")) { p++; prog.push({ k: "fact", atom: head }); continue; }
    expectP(":-");
    const body: Literal[] = [literal()];
    while (isP(peek(), ",")) { p++; body.push(literal()); }
    expectP(".");
    prog.push({ k: "rule", head, body });
  }
  return prog;
};
