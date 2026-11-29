import { ParseError } from "./types.ts";
import type { Atom, Clause, Literal, ParserModule, Program, Term, Token } from "./types.ts";

function parse(toks: Token[]): Program {
  let p = 0;
  const peek = (o = 0): Token | undefined => toks[p + o];
  const fail = (): never => { throw new ParseError("parse"); };
  const expect = (k: Token["k"]): void => {
    if (peek()?.k !== k) fail();
    p++;
  };
  const isTermTok = (t: Token | undefined): boolean =>
    !!t && (t.k === "lower" || t.k === "int" || t.k === "str" || t.k === "upper" || t.k === "anon");

  function term(): Term {
    const t = peek();
    if (!t) return fail();
    p++;
    switch (t.k) {
      case "lower": return { k: "const", val: { k: "id", s: t.s } };
      case "int": return { k: "const", val: { k: "int", v: t.v } };
      case "str": return { k: "const", val: { k: "str", s: t.s } };
      case "upper": return { k: "var", name: t.s };
      case "anon": return { k: "anon" };
      default: return fail();
    }
  }
  function atom(): Atom {
    const t = peek();
    if (!t || t.k !== "lower") return fail();
    p++;
    const args: Term[] = [];
    if (peek()?.k === "(") {
      p++;
      args.push(term());
      while (peek()?.k === ",") { p++; args.push(term()); }
      expect(")");
    }
    return { pred: t.s, args };
  }
  function literal(): Literal {
    const t = peek();
    if (t?.k === "not") { p++; return { k: "neg", atom: atom() }; }
    const n = peek(1)?.k;
    if (isTermTok(t) && (t!.k !== "lower" || n === "=" || n === "!=" || n === "<" || n === "<=")) {
      const l = term();
      const op = peek()?.k;
      if (op !== "=" && op !== "!=" && op !== "<" && op !== "<=") return fail();
      p++;
      const r = term();
      return { k: op === "=" ? "eq" : op === "!=" ? "neq" : op === "<" ? "lt" : "le", l, r };
    }
    return { k: "pos", atom: atom() };
  }

  const prog: Clause[] = [];
  while (p < toks.length) {
    if (peek()!.k === "?-") {
      p++;
      let count = false;
      if (peek()?.k === "count") { p++; count = true; }
      const a = atom();
      expect(".");
      prog.push({ k: "query", atom: a, count });
      continue;
    }
    const head = atom();
    const t = peek();
    if (t?.k === ".") { p++; prog.push({ k: "fact", atom: head }); continue; }
    expect(":-");
    const body: Literal[] = [literal()];
    while (peek()?.k === ",") { p++; body.push(literal()); }
    expect(".");
    prog.push({ k: "rule", rule: { head, body } });
  }
  return prog;
}

export const parser: ParserModule = { parse };
