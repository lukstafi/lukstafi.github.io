import type { ParserModule } from "./interfaces.js";
import { ParseError } from "./types.js";
import type { Atom, Clause, Literal, Term, Token, TokenKind } from "./types.js";

export const parse: ParserModule["parse"] = (tokens) => {
  let pos = 0;
  const peek = (k = 0): Token | undefined => tokens[pos + k];
  const fail = (): never => { throw new ParseError("syntax"); };
  const expect = (kind: TokenKind): Token => {
    const t = peek();
    if (!t || t.kind !== kind) return fail();
    pos++;
    return t;
  };
  const term = (): Term => {
    const t = peek();
    if (!t) return fail();
    pos++;
    switch (t.kind) {
      case "LOWER": return { kind: "const", v: { kind: "id", name: t.text } };
      case "INT": return { kind: "const", v: { kind: "int", n: BigInt(t.text) } };
      case "STRING": return { kind: "const", v: { kind: "str", s: t.text } };
      case "UPPER": return { kind: "var", name: t.text };
      case "ANON": return { kind: "anon" };
      default: return fail();
    }
  };
  const atom = (): Atom => {
    const name = expect("LOWER").text;
    const args: Term[] = [];
    if (peek()?.kind === "(") {
      pos++;
      args.push(term());
      while (peek()?.kind === ",") { pos++; args.push(term()); }
      expect(")");
    }
    return { pred: name, args };
  };
  const literal = (): Literal => {
    const t = peek();
    if (!t) return fail();
    if (t.kind === "not") { pos++; return { kind: "neg", atom: atom() }; }
    const nk = peek(1)?.kind;
    if (t.kind === "LOWER" && nk !== "=" && nk !== "!=" && nk !== "<" && nk !== "<=") return { kind: "pos", atom: atom() };
    const l = term();
    const op = peek();
    if (!op || (op.kind !== "=" && op.kind !== "!=" && op.kind !== "<" && op.kind !== "<=")) return fail();
    pos++;
    const r = term();
    return { kind: op.kind === "=" ? "eq" : op.kind === "!=" ? "neq" : op.kind === "<" ? "lt" : "le", l, r };
  };
  const clause = (): Clause => {
    if (peek()?.kind === "?-") {
      pos++;
      let count = false;
      if (peek()?.kind === "count") { pos++; count = true; }
      const a = atom();
      expect(".");
      return { kind: "query", atom: a, count };
    }
    const head = atom();
    if (peek()?.kind === ":-") {
      pos++;
      const body: Literal[] = [literal()];
      while (peek()?.kind === ",") { pos++; body.push(literal()); }
      expect(".");
      return { kind: "rule", head, body };
    }
    expect(".");
    return { kind: "fact", head };
  };
  const prog: Clause[] = [];
  while (pos < tokens.length) prog.push(clause());
  return prog;
};
