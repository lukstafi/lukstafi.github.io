import { Atom, Clause, Literal, ParseError, ParseProgram, Term } from "./types";

type Tok =
  | { t: "lower" | "upper" | "int"; s: string }
  | { t: "not" | "anon" | "(" | ")" | "," | "." | ":-" | "?-" | "=" | "!=" };

const isDigit = (c: string) => c >= "0" && c <= "9";
const isAlnum = (c: string) =>
  (c >= "a" && c <= "z") || (c >= "A" && c <= "Z") || isDigit(c) || c === "_";

function lex(src: string): Tok[] {
  const toks: Tok[] = [];
  let i = 0;
  const n = src.length;
  while (i < n) {
    const c = src[i];
    if (c === " " || c === "\t" || c === "\n" || c === "\r") { i++; continue; }
    if (c === "%") { while (i < n && src[i] !== "\n") i++; continue; }
    if ((c >= "a" && c <= "z") || (c >= "A" && c <= "Z")) {
      let j = i + 1;
      while (j < n && isAlnum(src[j])) j++;
      const w = src.slice(i, j);
      if (c >= "A" && c <= "Z") toks.push({ t: "upper", s: w });
      else if (w === "not") toks.push({ t: "not" });
      else toks.push({ t: "lower", s: w });
      i = j;
    } else if (c === "_") {
      if (i + 1 < n && isAlnum(src[i + 1])) throw new ParseError("anon");
      toks.push({ t: "anon" });
      i++;
    } else if (isDigit(c)) {
      let j = i + 1;
      while (j < n && isDigit(src[j])) j++;
      if (j - i > 18) throw new ParseError("int too long");
      toks.push({ t: "int", s: src.slice(i, j) });
      i = j;
    } else if (c === "(" || c === ")" || c === "," || c === "." || c === "=") {
      toks.push({ t: c });
      i++;
    } else if (c === ":" && src[i + 1] === "-") { toks.push({ t: ":-" }); i += 2; }
    else if (c === "?" && src[i + 1] === "-") { toks.push({ t: "?-" }); i += 2; }
    else if (c === "!" && src[i + 1] === "=") { toks.push({ t: "!=" }); i += 2; }
    else throw new ParseError("bad byte");
  }
  return toks;
}

export const parseProgram: ParseProgram = (src) => {
  const toks = lex(src);
  let p = 0;
  const peek = (): Tok | undefined => toks[p];
  const fail = (): never => { throw new ParseError("syntax"); };
  const expect = (t: Tok["t"]): void => {
    const k = toks[p];
    if (!k || k.t !== t) fail();
    p++;
  };
  const term = (): Term => {
    const k = toks[p];
    if (!k) return fail();
    p++;
    switch (k.t) {
      case "lower": return { k: "const", v: { k: "id", s: k.s } };
      case "int": return { k: "const", v: { k: "int", n: BigInt(k.s) } };
      case "upper": return { k: "var", name: k.s };
      case "anon": return { k: "anon" };
      default: return fail();
    }
  };
  const atom = (): Atom => {
    const k = toks[p];
    if (!k || k.t !== "lower") return fail();
    p++;
    const args: Term[] = [];
    if (peek()?.t === "(") {
      p++;
      args.push(term());
      while (peek()?.t === ",") { p++; args.push(term()); }
      expect(")");
    }
    return { pred: k.s, args };
  };
  const literal = (): Literal => {
    const k = peek();
    if (!k) return fail();
    if (k.t === "not") { p++; return { k: "neg", atom: atom() }; }
    const nx = toks[p + 1];
    const isCmp = k.t !== "lower" || (nx !== undefined && (nx.t === "=" || nx.t === "!="));
    if (!isCmp) return { k: "pos", atom: atom() };
    const l = term();
    const o = toks[p];
    if (!o || (o.t !== "=" && o.t !== "!=")) return fail();
    p++;
    const r = term();
    return { k: "cmp", op: o.t, l, r };
  };
  const prog: Clause[] = [];
  while (p < toks.length) {
    if (peek()!.t === "?-") {
      p++;
      const a = atom();
      expect(".");
      prog.push({ k: "query", atom: a });
      continue;
    }
    const a = atom();
    if (peek()?.t === ":-") {
      p++;
      const body: Literal[] = [literal()];
      while (peek()?.t === ",") { p++; body.push(literal()); }
      expect(".");
      prog.push({ k: "rule", head: a, body });
    } else {
      expect(".");
      prog.push({ k: "fact", atom: a });
    }
  }
  return prog;
};
