import { Parser, Token, Program, Clause, Atom, Term, Literal, ParseError } from "./types";

export const parser: Parser = {
  parse(toks: Token[]): Program {
    let i = 0;
    const fail = (): never => { throw new ParseError("syntax"); };
    const isP = (s: string, at = i) => {
      const t = toks[at];
      return t !== undefined && t.t === "punct" && t.s === s;
    };
    const expect = (s: string) => { if (!isP(s)) fail(); i++; };
    const term = (): Term => {
      const t = toks[i];
      if (t === undefined) return fail();
      i++;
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
      const t = toks[i];
      if (t === undefined || t.t !== "lower") return fail();
      i++;
      const args: Term[] = [];
      if (isP("(")) {
        i++;
        args.push(term());
        while (isP(",")) { i++; args.push(term()); }
        expect(")");
      }
      return { pred: t.s, args };
    };
    const literal = (): Literal => {
      const t = toks[i];
      if (t === undefined) return fail();
      if (t.t === "not") { i++; return { k: "neg", atom: atom() }; }
      if (t.t === "lower" && !(isP("=", i + 1) || isP("!=", i + 1) || isP("<", i + 1) || isP("<=", i + 1))) {
        return { k: "pos", atom: atom() };
      }
      const l = term();
      let k: "eq" | "neq" | "lt" | "le";
      if (isP("=")) k = "eq"; else if (isP("!=")) k = "neq"; else if (isP("<")) k = "lt"; else if (isP("<=")) k = "le"; else return fail();
      i++;
      return { k, l, r: term() };
    };
    const prog: Clause[] = [];
    while (i < toks.length) {
      if (isP("?-")) {
        i++;
        let count = false;
        if (toks[i] !== undefined && toks[i].t === "count") { count = true; i++; }
        const a = atom();
        expect(".");
        prog.push({ k: "query", atom: a, count });
        continue;
      }
      const head = atom();
      if (isP(".")) { i++; prog.push({ k: "fact", atom: head }); continue; }
      expect(":-");
      const body: Literal[] = [literal()];
      while (isP(",")) { i++; body.push(literal()); }
      expect(".");
      prog.push({ k: "rule", head, body });
    }
    return prog;
  },
};
