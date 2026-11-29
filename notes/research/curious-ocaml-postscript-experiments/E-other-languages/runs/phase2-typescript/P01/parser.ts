import type { Atom, Clause, Literal, Parser, Term, Token } from "./interfaces";

class Fail extends Error {}

export const parser: Parser = {
  parse(tokens) {
    let p = 0;
    let vars = new Map<string, number>();
    const peek = (o = 0): Token | undefined => tokens[p + o];
    const fail = (): never => { throw new Fail(); };
    const expect = (t: Token["t"]) => { const x = peek(); if (!x || x.t !== t) fail(); p++; };

    const term = (): Term => {
      const x = peek();
      if (!x) return fail();
      p++;
      switch (x.t) {
        case "lower": return { k: "const", v: { k: "id", s: x.s } };
        case "str": return { k: "const", v: { k: "str", s: x.s } };
        case "int": return { k: "const", v: { k: "int", n: x.n } };
        case "anon": return { k: "anon" };
        case "upper": {
          let idx = vars.get(x.s);
          if (idx === undefined) { idx = vars.size; vars.set(x.s, idx); }
          return { k: "var", name: x.s, idx };
        }
        default: return fail();
      }
    };
    const atom = (): Atom => {
      const x = peek();
      if (!x || x.t !== "lower") return fail();
      p++;
      const args: Term[] = [];
      if (peek()?.t === "(") {
        p++;
        args.push(term());
        while (peek()?.t === ",") { p++; args.push(term()); }
        expect(")");
      }
      return { pred: x.s, args };
    };
    const literal = (): Literal => {
      const x = peek();
      if (!x) return fail();
      if (x.t === "not") { p++; return { k: "neg", atom: atom() }; }
      const nx = peek(1)?.t;
      if (x.t === "lower" && nx !== "=" && nx !== "!=" && nx !== "<" && nx !== "<=") return { k: "pos", atom: atom() };
      const l = term();
      const op = peek();
      if (!op || (op.t !== "=" && op.t !== "!=" && op.t !== "<" && op.t !== "<=")) return fail();
      p++;
      const r = term();
      return { k: op.t === "=" ? "eq" : op.t === "!=" ? "neq" : op.t === "<" ? "lt" : "le", l, r };
    };

    const out: Clause[] = [];
    try {
      while (p < tokens.length) {
        vars = new Map();
        const x = peek()!;
        if (x.t === "?-") {
          p++;
          let count = false;
          if (peek()?.t === "count") { p++; count = true; }
          const a = atom();
          expect(".");
          out.push({ k: "query", atom: a, count });
          continue;
        }
        const head = atom();
        const y = peek();
        if (y?.t === ".") { p++; out.push({ k: "fact", atom: head, nvars: vars.size }); continue; }
        expect(":-");
        const body: Literal[] = [literal()];
        while (peek()?.t === ",") { p++; body.push(literal()); }
        expect(".");
        out.push({ k: "rule", rule: { head, body, nvars: vars.size } });
      }
    } catch (e) {
      if (e instanceof Fail) return null;
      throw e;
    }
    return out;
  },
};
