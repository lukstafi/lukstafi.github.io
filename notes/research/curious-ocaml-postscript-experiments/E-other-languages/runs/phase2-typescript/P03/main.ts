import * as fs from "fs";

type Term = { k: "c"; v: string } | { k: "v"; n: string } | { k: "a" };
interface Atom { pred: string; args: Term[] }
type Lit =
  | { t: "pos"; atom: Atom }
  | { t: "neg"; atom: Atom }
  | { t: "cmp"; op: string; l: Term; r: Term };
interface Rule { head: Atom; body: Lit[] }

class ParseError extends Error {}

// values: "i<decimal>" or "s<name>"
type Tok = { t: string; s: string };

function lex(src: string): Tok[] {
  const toks: Tok[] = [];
  let i = 0;
  const n = src.length;
  const isLetter = (c: string) => (c >= "a" && c <= "z") || (c >= "A" && c <= "Z");
  const isDigit = (c: string) => c >= "0" && c <= "9";
  while (i < n) {
    const c = src[i];
    if (c === " " || c === "\t" || c === "\n" || c === "\r") { i++; continue; }
    if (c === "%") { while (i < n && src[i] !== "\n") i++; continue; }
    if (c >= "a" && c <= "z") {
      let j = i + 1;
      while (j < n && (isLetter(src[j]) || isDigit(src[j]) || src[j] === "_")) j++;
      const w = src.slice(i, j);
      toks.push({ t: w === "not" ? "not" : w === "count" ? "count" : "lower", s: w });
      i = j; continue;
    }
    if (c >= "A" && c <= "Z") {
      let j = i + 1;
      while (j < n && (isLetter(src[j]) || isDigit(src[j]) || src[j] === "_")) j++;
      toks.push({ t: "upper", s: src.slice(i, j) });
      i = j; continue;
    }
    if (c === "_") {
      const d = src[i + 1];
      if (d !== undefined && (isLetter(d) || isDigit(d) || d === "_")) throw new ParseError();
      toks.push({ t: "anon", s: "_" });
      i++; continue;
    }
    if (isDigit(c)) {
      let j = i;
      while (j < n && isDigit(src[j])) j++;
      if (j - i > 18) throw new ParseError();
      toks.push({ t: "int", s: BigInt(src.slice(i, j)).toString() });
      i = j; continue;
    }
    if (c === ":" && src[i + 1] === "-") { toks.push({ t: ":-", s: ":-" }); i += 2; continue; }
    if (c === "?" && src[i + 1] === "-") { toks.push({ t: "?-", s: "?-" }); i += 2; continue; }
    if (c === "!" && src[i + 1] === "=") { toks.push({ t: "!=", s: "!=" }); i += 2; continue; }
    if (c === "\"") {
      let j = i + 1;
      let content = "";
      for (;;) {
        if (j >= n) throw new ParseError();
        const d = src[j];
        if (d === "\n") throw new ParseError();
        if (d === "\"") { j++; break; }
        if (d === "\\") {
          const e = src[j + 1];
          if (e === "\"" || e === "\\") { content += e; j += 2; continue; }
          throw new ParseError();
        }
        content += d; j++;
      }
      toks.push({ t: "str", s: content });
      i = j; continue;
    }
    if (c === "<") {
      if (src[i + 1] === "=") { toks.push({ t: "<=", s: "<=" }); i += 2; }
      else { toks.push({ t: "<", s: "<" }); i++; }
      continue;
    }
    if (c === "(" || c === ")" || c === "," || c === "." || c === "=") {
      toks.push({ t: c, s: c }); i++; continue;
    }
    throw new ParseError();
  }
  return toks;
}

interface Query { atom: Atom; count: boolean }
interface Program { facts: Atom[]; rules: Rule[]; queries: Query[]; allAtoms: Atom[] }

function parse(toks: Tok[]): Program {
  let p = 0;
  const peek = (o = 0) => toks[p + o];
  const expect = (t: string): Tok => {
    const k = toks[p];
    if (!k || k.t !== t) throw new ParseError();
    p++;
    return k;
  };
  const term = (): Term => {
    const k = toks[p];
    if (!k) throw new ParseError();
    p++;
    if (k.t === "lower") return { k: "c", v: "s" + k.s };
    if (k.t === "str") return { k: "c", v: "t" + k.s };
    if (k.t === "int") return { k: "c", v: "i" + k.s };
    if (k.t === "upper") return { k: "v", n: k.s };
    if (k.t === "anon") return { k: "a" };
    throw new ParseError();
  };
  const atom = (): Atom => {
    const name = expect("lower").s;
    const args: Term[] = [];
    if (peek() && peek().t === "(") {
      p++;
      args.push(term());
      while (peek() && peek().t === ",") { p++; args.push(term()); }
      expect(")");
    }
    return { pred: name, args };
  };
  const prog: Program = { facts: [], rules: [], queries: [], allAtoms: [] };
  while (p < toks.length) {
    if (peek().t === "?-") {
      p++;
      let cnt = false;
      if (peek() && peek().t === "count") { p++; cnt = true; }
      const a = atom();
      expect(".");
      prog.queries.push({ atom: a, count: cnt });
      prog.allAtoms.push(a);
      continue;
    }
    const head = atom();
    prog.allAtoms.push(head);
    if (peek() && peek().t === ".") { p++; prog.facts.push(head); continue; }
    expect(":-");
    const body: Lit[] = [];
    for (;;) {
      const k = peek();
      if (!k) throw new ParseError();
      if (k.t === "not") {
        p++;
        const a = atom();
        prog.allAtoms.push(a);
        body.push({ t: "neg", atom: a });
      } else if (k.t === "lower" && !(peek(1) && (["=", "!=", "<", "<="].includes(peek(1).t)))) {
        const a = atom();
        prog.allAtoms.push(a);
        body.push({ t: "pos", atom: a });
      } else {
        const l = term();
        const op = peek();
        if (!op || !["=", "!=", "<", "<="].includes(op.t)) throw new ParseError();
        p++;
        const r = term();
        body.push({ t: "cmp", op: op.t, l, r });
      }
      if (peek() && peek().t === ",") { p++; continue; }
      break;
    }
    expect(".");
    prog.rules.push({ head, body });
  }
  return prog;
}

function checkStatic(prog: Program): string | null {
  const ar = new Map<string, number>();
  for (const a of prog.allAtoms) {
    const e = ar.get(a.pred);
    if (e === undefined) ar.set(a.pred, a.args.length);
    else if (e !== a.args.length) return "arity";
  }
  const defined = new Set<string>();
  for (const f of prog.facts) defined.add(f.pred);
  for (const r of prog.rules) defined.add(r.head.pred);
  for (const r of prog.rules) for (const l of r.body) if (l.t !== "cmp" && !defined.has(l.atom.pred)) return "undefined";
  for (const q of prog.queries) if (!defined.has(q.atom.pred)) return "undefined";
  let unsafe = false;
  for (const f of prog.facts) if (f.args.some(t => t.k !== "c")) unsafe = true;
  for (const r of prog.rules) {
    if (r.head.args.some(t => t.k === "a")) unsafe = true;
    const posVars = new Set<string>();
    for (const l of r.body) if (l.t === "pos") for (const t of l.atom.args) if (t.k === "v") posVars.add(t.n);
    const need = (t: Term) => { if (t.k === "v" && !posVars.has(t.n)) unsafe = true; };
    for (const t of r.head.args) need(t);
    for (const l of r.body) {
      if (l.t === "neg") l.atom.args.forEach(need);
      else if (l.t === "cmp") {
        if (l.l.k === "a" || l.r.k === "a") unsafe = true;
        need(l.l); need(l.r);
      }
    }
  }
  if (unsafe) return "unsafe";
  const edges = new Map<string, string[]>();
  const negEdges: [string, string][] = [];
  for (const r of prog.rules) {
    for (const l of r.body) {
      if (l.t === "cmp") continue;
      const h = r.head.pred, q = l.atom.pred;
      if (!edges.has(h)) edges.set(h, []);
      edges.get(h)!.push(q);
      if (l.t === "neg") negEdges.push([h, q]);
    }
  }
  const reach = (from: string, to: string): boolean => {
    const seen = new Set<string>([from]);
    const st = [from];
    while (st.length) {
      const x = st.pop()!;
      if (x === to) return true;
      for (const y of edges.get(x) ?? []) if (!seen.has(y)) { seen.add(y); st.push(y); }
    }
    return false;
  };
  for (const [h, q] of negEdges) if (reach(q, h)) return "unstratifiable";
  return null;
}

class Rel {
  tuples: string[][] = [];
  set = new Set<string>();
  idx = new Map<number, Map<string, string[][]>>();
  add(t: string[]): boolean {
    const k = t.join("\u0100");
    if (this.set.has(k)) return false;
    this.set.add(k);
    this.tuples.push(t);
    for (const [mask, m] of this.idx) {
      const key = keyOf(t, mask);
      const l = m.get(key);
      if (l) l.push(t); else m.set(key, [t]);
    }
    return true;
  }
  get(mask: number, key: string): string[][] {
    if (mask === 0) return this.tuples;
    let m = this.idx.get(mask);
    if (!m) {
      m = new Map();
      for (const t of this.tuples) {
        const k = keyOf(t, mask);
        const l = m.get(k);
        if (l) l.push(t); else m.set(k, [t]);
      }
      this.idx.set(mask, m);
    }
    return m.get(key) ?? EMPTY;
  }
}
const EMPTY: string[][] = [];
function keyOf(t: string[], mask: number): string {
  let s = "";
  for (let i = 0; i < t.length; i++) if (mask & (1 << i)) s += t[i] + "\u0100";
  return s;
}

type CT = { k: "c"; v: string } | { k: "v"; i: number } | { k: "a" };
interface CAtom { pred: string; args: CT[] }
type CLit =
  | { t: "pos"; atom: CAtom }
  | { t: "neg"; atom: CAtom }
  | { t: "cmp"; op: string; l: CT; r: CT };
interface CRule { head: CAtom; body: CLit[]; nv: number }

function compileRule(r: Rule): CRule {
  const m = new Map<string, number>();
  const ct = (t: Term): CT => {
    if (t.k === "c") return t;
    if (t.k === "a") return t;
    if (!m.has(t.n)) m.set(t.n, m.size);
    return { k: "v", i: m.get(t.n)! };
  };
  const ca = (a: Atom): CAtom => ({ pred: a.pred, args: a.args.map(ct) });
  const pos: CLit[] = [], rest: CLit[] = [];
  for (const l of r.body) {
    if (l.t === "pos") pos.push({ t: "pos", atom: ca(l.atom) });
    else if (l.t === "neg") rest.push({ t: "neg", atom: ca(l.atom) });
    else rest.push({ t: "cmp", op: l.op, l: ct(l.l), r: ct(l.r) });
  }
  const head = ca(r.head);
  return { head, body: [...pos, ...rest], nv: m.size };
}

function cmpVal(a: string, b: string): number {
  const ai = a[0] === "i", bi = b[0] === "i";
  if (ai && bi) {
    const x = BigInt(a.slice(1)), y = BigInt(b.slice(1));
    return x < y ? -1 : x > y ? 1 : 0;
  }
  if (ai) return -1;
  if (bi) return 1;
  if (a[0] !== b[0]) return a[0] === "s" ? -1 : 1;
  return a < b ? -1 : a > b ? 1 : 0;
}
const show = (v: string) => v[0] === "t" ? "\"" + v.slice(1).replace(/\\/g, "\\\\").replace(/"/g, "\\\"") + "\"" : v.slice(1);

function main(): void {
  const src = fs.readFileSync(0).toString("latin1");
  let prog: Program;
  try {
    prog = parse(lex(src));
  } catch (e) {
    if (e instanceof ParseError) { process.stdout.write("error: parse\n"); process.exitCode = 1; return; }
    throw e;
  }
  const err = checkStatic(prog);
  if (err) { process.stdout.write("error: " + err + "\n"); process.exitCode = 1; return; }

  // stratification
  const preds = new Set<string>();
  for (const a of prog.allAtoms) preds.add(a.pred);
  const strat = new Map<string, number>();
  for (const p of preds) strat.set(p, 0);
  let changed = true;
  while (changed) {
    changed = false;
    for (const r of prog.rules) {
      for (const l of r.body) {
        if (l.t === "cmp") continue;
        const need = strat.get(l.atom.pred)! + (l.t === "neg" ? 1 : 0);
        if (strat.get(r.head.pred)! < need) { strat.set(r.head.pred, need); changed = true; }
      }
    }
  }
  const rels = new Map<string, Rel>();
  const rel = (p: string) => { let r = rels.get(p); if (!r) { r = new Rel(); rels.set(p, r); } return r; };
  for (const f of prog.facts) rel(f.pred).add(f.args.map(t => (t as { v: string }).v));
  let maxS = 0;
  for (const v of strat.values()) maxS = Math.max(maxS, v);
  const crules = prog.rules.map(r => ({ r: compileRule(r), s: strat.get(r.head.pred)! }));

  for (let s = 0; s <= maxS; s++) {
    const rs = crules.filter(x => x.s === s).map(x => x.r);
    if (!rs.length) continue;
    let again = true;
    while (again) {
      again = false;
      for (const r of rs) {
        const env: (string | null)[] = new Array(r.nv).fill(null);
        const headRel = rel(r.head.pred);
        const go = (i: number): void => {
          if (i === r.body.length) {
            const t = r.head.args.map(a => a.k === "c" ? a.v : env[(a as { i: number }).i]!);
            if (headRel.add(t)) again = true;
            return;
          }
          const l = r.body[i];
          if (l.t === "cmp") {
            const val = (t: CT) => t.k === "c" ? t.v : env[(t as { i: number }).i]!;
            const a = val(l.l), b = val(l.r);
            const c = cmpVal(a, b);
            const okc = l.op === "=" ? c === 0 : l.op === "!=" ? c !== 0 : l.op === "<" ? c < 0 : c <= 0;
            if (okc) go(i + 1);
            return;
          }
          const args = l.atom.args;
          let mask = 0;
          let key = "";
          for (let j = 0; j < args.length; j++) {
            const a = args[j];
            if (a.k === "c") { mask |= 1 << j; key += a.v + "\u0100"; }
            else if (a.k === "v" && env[a.i] !== null) { mask |= 1 << j; key += env[a.i] + "\u0100"; }
          }
          const R = rel(l.atom.pred);
          if (l.t === "neg") {
            if (R.get(mask, key).length === 0) go(i + 1);
            return;
          }
          const cands = R.get(mask, key);
          const n = cands.length;
          for (let c = 0; c < n; c++) {
            const tu = cands[c];
            const bound: number[] = [];
            let ok = true;
            for (let j = 0; j < args.length; j++) {
              const a = args[j];
              if (a.k === "v") {
                if (env[a.i] === null) { env[a.i] = tu[j]; bound.push(a.i); }
                else if (env[a.i] !== tu[j]) { ok = false; break; }
              }
            }
            if (ok) go(i + 1);
            for (const b of bound) env[b] = null;
          }
        };
        go(0);
      }
    }
  }

  const out: string[] = [];
  for (const qq of prog.queries) {
    const q = qq.atom;
    const fmt = (t: Term) => t.k === "c" ? show(t.v) : t.k === "v" ? t.n : "_";
    out.push("?- " + (qq.count ? "count " : "") + q.pred + (q.args.length ? "(" + q.args.map(fmt).join(", ") + ")" : "") + ".");
    const vars: string[] = [];
    for (const t of q.args) if (t.k === "v" && !vars.includes(t.n)) vars.push(t.n);
    const R = rels.get(q.pred);
    const tuples = new Map<string, string[]>();
    if (R) {
      for (const f of R.tuples) {
        const th = new Map<string, string>();
        let ok = true;
        for (let j = 0; j < q.args.length && ok; j++) {
          const a = q.args[j];
          if (a.k === "c") ok = a.v === f[j];
          else if (a.k === "v") {
            const e = th.get(a.n);
            if (e === undefined) th.set(a.n, f[j]); else ok = e === f[j];
          }
        }
        if (ok) {
          const tup = vars.map(v => th.get(v)!);
          tuples.set(tup.join("\u0100"), tup);
        }
      }
    }
    if (qq.count) { out.push("count = " + (vars.length === 0 ? (tuples.size ? 1 : 0) : tuples.size)); continue; }
    if (vars.length === 0) { out.push(tuples.size ? "yes" : "no"); continue; }
    if (tuples.size === 0) { out.push("no"); continue; }
    const arr = [...tuples.values()];
    arr.sort((a, b) => {
      for (let i = 0; i < a.length; i++) { const c = cmpVal(a[i], b[i]); if (c) return c; }
      return 0;
    });
    for (const t of arr) out.push(vars.map((v, i) => v + " = " + show(t[i])).join(", "));
  }
  if (out.length) process.stdout.write(Buffer.from(out.join("\n") + "\n", "latin1"));
}
main();
