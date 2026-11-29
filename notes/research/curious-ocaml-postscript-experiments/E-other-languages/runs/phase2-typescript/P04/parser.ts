import { Atom, Literal, ParseFn, Rule, StaticError, Term, Token } from "./types";

export const parse: ParseFn = (toks) => {
  let pos = 0;
  const bad = () => new StaticError("parse");
  const peek = (k = 0): Token | undefined => toks[pos + k];
  const next = (): Token => { const t = toks[pos++]; if (!t) throw bad(); return t; };
  const expect = (t: string) => { if (next().t !== t) throw bad(); };

  const term = (): Term => {
    const t = next();
    switch (t.t) {
      case "lower": return { kind: "const", v: { kind: "id", s: t.s } };
      case "int": return { kind: "const", v: { kind: "int", n: t.n } };
      case "string": return { kind: "const", v: { kind: "str", s: t.s } };
      case "upper": return { kind: "var", name: t.s };
      case "anon": return { kind: "anon" };
      default: throw bad();
    }
  };
  const atom = (): Atom => {
    const t = next();
    if (t.t !== "lower") throw bad();
    const args: Term[] = [];
    if (peek()?.t === "(") {
      pos++;
      args.push(term());
      while (peek()?.t === ",") { pos++; args.push(term()); }
      expect(")");
    }
    return { pred: t.s, args };
  };
  const literal = (): Literal => {
    const t = peek();
    if (!t) throw bad();
    if (t.t === "not") { pos++; return { kind: "neg", atom: atom() }; }
    const n1 = peek(1)?.t;
    if (t.t !== "lower" || n1 === "=" || n1 === "!=" || n1 === "<" || n1 === "<=") {
      const l = term();
      const op = next().t;
      const kinds: Record<string, "eq" | "neq" | "lt" | "le"> = { "=": "eq", "!=": "neq", "<": "lt", "<=": "le" };
      if (!(op in kinds)) throw bad();
      const r = term();
      return { kind: kinds[op], l, r };
    }
    return { kind: "pos", atom: atom() };
  };

  const clauses: Rule[] = [];
  const queries: Atom[] = [];
  const counts: boolean[] = [];
  while (pos < toks.length) {
    if (peek()!.t === "?-") { pos++; let c = false; if (peek()?.t === "count") { pos++; c = true; } counts.push(c); queries.push(atom()); expect("."); continue; }
    const head = atom();
    const t = next();
    if (t.t === ".") { clauses.push({ head, body: [] }); continue; }
    if (t.t !== ":-") throw bad();
    const body = [literal()];
    while (peek()?.t === ",") { pos++; body.push(literal()); }
    expect(".");
    clauses.push({ head, body });
  }
  return { clauses, queries, counts };
};
