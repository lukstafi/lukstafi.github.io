import * as fs from "fs";

type Tok = { k: string; s: string };
class ParseError extends Error {}

function lex(src: string): Tok[] {
  const toks: Tok[] = [];
  let i = 0;
  const n = src.length;
  const isLetter = (c: string) => /[A-Za-z0-9_]/.test(c);
  while (i < n) {
    const c = src[i];
    if (c === " " || c === "\t" || c === "\n" || c === "\r") { i++; continue; }
    if (c === "%") { while (i < n && src[i] !== "\n") i++; continue; }
    if (c >= "a" && c <= "z") {
      let j = i + 1;
      while (j < n && isLetter(src[j])) j++;
      const w = src.slice(i, j);
      toks.push({ k: w === "not" ? "not" : w === "count" ? "count" : "LOWER", s: w });
      i = j; continue;
    }
    if (c >= "A" && c <= "Z") {
      let j = i + 1;
      while (j < n && isLetter(src[j])) j++;
      toks.push({ k: "UPPER", s: src.slice(i, j) });
      i = j; continue;
    }
    if (c === "_") {
      if (i + 1 < n && isLetter(src[i + 1])) throw new ParseError();
      toks.push({ k: "ANON", s: "_" }); i++; continue;
    }
    if (c >= "0" && c <= "9") {
      let j = i;
      while (j < n && src[j] >= "0" && src[j] <= "9") j++;
      if (j - i > 18) throw new ParseError();
      toks.push({ k: "INT", s: src.slice(i, j) });
      i = j; continue;
    }
    if (c === "\"") {
      let j = i + 1;
      let body = "";
      for (;;) {
        if (j >= n || src[j] === "\n") throw new ParseError();
        const d = src[j];
        if (d === "\"") { j++; break; }
        if (d === "\\") {
          const e = src[j + 1];
          if (e === "\"" || e === "\\") { body += e; j += 2; continue; }
          throw new ParseError();
        }
        body += d; j++;
      }
      toks.push({ k: "STRING", s: body });
      i = j; continue;
    }
    if (c === "<") {
      if (src[i + 1] === "=") { toks.push({ k: "<=", s: "<=" }); i += 2; }
      else { toks.push({ k: "<", s: "<" }); i++; }
      continue;
    }
    if (c === ":" && src[i + 1] === "-") { toks.push({ k: ":-", s: ":-" }); i += 2; continue; }
    if (c === "?" && src[i + 1] === "-") { toks.push({ k: "?-", s: "?-" }); i += 2; continue; }
    if (c === "!" && src[i + 1] === "=") { toks.push({ k: "!=", s: "!=" }); i += 2; continue; }
    if (c === "(" || c === ")" || c === "," || c === "." || c === "=") { toks.push({ k: c, s: c }); i++; continue; }
    throw new ParseError();
  }
  return toks;
}

type Term = { t: "c"; v: string } | { t: "v"; name: string } | { t: "a" };
type Atom = { pred: string; args: Term[] };
type Lit =
  | { t: "pos"; atom: Atom }
  | { t: "neg"; atom: Atom }
  | { t: "eq" | "ne" | "lt" | "le"; l: Term; r: Term };
type Clause =
  | { t: "fact"; atom: Atom }
  | { t: "rule"; head: Atom; body: Lit[] }
  | { t: "query"; atom: Atom; count: boolean };

const cmpOps: Record<string, "eq" | "ne" | "lt" | "le"> = { "=": "eq", "!=": "ne", "<": "lt", "<=": "le" };
function parse(toks: Tok[]): Clause[] {
  let p = 0;
  const peek = (o = 0) => toks[p + o];
  const expect = (k: string): Tok => {
    const t = toks[p];
    if (!t || t.k !== k) throw new ParseError();
    p++; return t;
  };
  const term = (): Term => {
    const t = toks[p];
    if (!t) throw new ParseError();
    p++;
    if (t.k === "LOWER") return { t: "c", v: "a" + t.s };
    if (t.k === "STRING") return { t: "c", v: "s" + t.s };
    if (t.k === "INT") return { t: "c", v: "#" + BigInt(t.s).toString() };
    if (t.k === "UPPER") return { t: "v", name: t.s };
    if (t.k === "ANON") return { t: "a" };
    throw new ParseError();
  };
  const atom = (): Atom => {
    const name = expect("LOWER").s;
    const args: Term[] = [];
    if (peek() && peek().k === "(") {
      p++;
      args.push(term());
      while (peek() && peek().k === ",") { p++; args.push(term()); }
      expect(")");
    }
    return { pred: name, args };
  };
  const clauses: Clause[] = [];
  while (p < toks.length) {
    const t = toks[p];
    if (t.k === "?-") {
      p++;
      let count = false;
      if (peek() && peek().k === "count") { p++; count = true; }
      const a = atom();
      expect(".");
      clauses.push({ t: "query", atom: a, count });
      continue;
    }
    const head = atom();
    const nx = peek();
    if (nx && nx.k === ".") { p++; clauses.push({ t: "fact", atom: head }); continue; }
    expect(":-");
    const body: Lit[] = [];
    for (;;) {
      const t0 = peek();
      if (!t0) throw new ParseError();
      if (t0.k === "not") {
        p++;
        body.push({ t: "neg", atom: atom() });
      } else if (t0.k === "LOWER" && peek(1) && cmpOps[peek(1).k]) {
        const l = term();
        const op = toks[p++].k;
        const r = term();
        body.push({ t: cmpOps[op], l, r });
      } else if (t0.k === "LOWER") {
        body.push({ t: "pos", atom: atom() });
      } else {
        const l = term();
        const o = peek();
        if (!o || !cmpOps[o.k]) throw new ParseError();
        p++;
        const r = term();
        body.push({ t: cmpOps[o.k], l, r });
      }
      const s = peek();
      if (s && s.k === ",") { p++; continue; }
      expect(".");
      break;
    }
    clauses.push({ t: "rule", head, body });
  }
  return clauses;
}

function fail(cat: string): never {
  process.stdout.write("error: " + cat + "\n");
  process.exit(1);
}

function cmpVal(a: string, b: string): number {
  const ai = a[0] === "#", bi = b[0] === "#";
  if (ai !== bi) return ai ? -1 : 1;
  if (ai) {
    const x = BigInt(a.slice(1)), y = BigInt(b.slice(1));
    return x < y ? -1 : x > y ? 1 : 0;
  }
  return a < b ? -1 : a > b ? 1 : 0;
}
const show = (v: string) =>
  v[0] === "s" ? "\"" + v.slice(1).replace(/\\/g, "\\\\").replace(/"/g, "\\\"") + "\"" : v.slice(1);
const showTerm = (t: Term) => (t.t === "c" ? show(t.v) : t.t === "v" ? t.name : "_");
const showAtom = (a: Atom) =>
  a.pred + (a.args.length ? "(" + a.args.map(showTerm).join(", ") + ")" : "");

// ---- evaluation ----
type CTerm = { c: string } | { v: number } | null;
type CAtom = { pred: string; args: CTerm[] };
type CRule = {
  head: CAtom; pos: CAtom[]; nvars: number;
  filtersAfter: Array<Array<(env: (string | undefined)[]) => boolean>>; // index i: after i positive atoms matched
};

class Rel {
  facts: string[][] = [];
  keys = new Set<string>();
  idx: Map<string, string[][]>[] = [];
  add(f: string[]): boolean {
    const k = f.join("\u0100");
    if (this.keys.has(k)) return false;
    this.keys.add(k);
    this.facts.push(f);
    for (let c = 0; c < this.idx.length; c++) {
      const m = this.idx[c];
      if (!m) continue;
      let l = m.get(f[c]);
      if (!l) { l = []; m.set(f[c], l); }
      l.push(f);
    }
    return true;
  }
  index(c: number): Map<string, string[][]> {
    let m = this.idx[c];
    if (!m) {
      m = new Map();
      for (const f of this.facts) {
        let l = m.get(f[c]);
        if (!l) { l = []; m.set(f[c], l); }
        l.push(f);
      }
      this.idx[c] = m;
    }
    return m;
  }
}

function main() {
  const src = fs.readFileSync(0).toString("latin1");
  let clauses: Clause[];
  try { clauses = parse(lex(src)); } catch (e) {
    if (e instanceof ParseError) fail("parse");
    throw e;
  }
  // arity
  const arity = new Map<string, number>();
  let arityBad = false;
  const noteAtom = (a: Atom) => {
    const x = arity.get(a.pred);
    if (x === undefined) arity.set(a.pred, a.args.length);
    else if (x !== a.args.length) arityBad = true;
  };
  for (const c of clauses) {
    if (c.t === "rule") { noteAtom(c.head); for (const l of c.body) if (l.t === "pos" || l.t === "neg") noteAtom(l.atom); }
    else noteAtom(c.atom);
  }
  if (arityBad) fail("arity");
  const defined = new Set<string>();
  for (const c of clauses) {
    if (c.t === "fact") defined.add(c.atom.pred);
    else if (c.t === "rule") defined.add(c.head.pred);
  }
  for (const c of clauses) {
    if (c.t === "query") { if (!defined.has(c.atom.pred)) fail("undefined"); }
    else if (c.t === "rule") for (const l of c.body) if ((l.t === "pos" || l.t === "neg") && !defined.has(l.atom.pred)) fail("undefined");
  }
  // safety
  let unsafe = false;
  for (const c of clauses) {
    if (c.t === "fact") {
      if (c.atom.args.some(a => a.t !== "c")) unsafe = true;
    } else if (c.t === "rule") {
      const pv = new Set<string>();
      for (const l of c.body) if (l.t === "pos") for (const a of l.atom.args) if (a.t === "v") pv.add(a.name);
      const chk = (ts: Term[], noAnon: boolean, needVar: boolean) => {
        for (const a of ts) {
          if (a.t === "a" && noAnon) unsafe = true;
          if (a.t === "v" && needVar && !pv.has(a.name)) unsafe = true;
        }
      };
      chk(c.head.args, true, true);
      for (const l of c.body) {
        if (l.t === "neg") chk(l.atom.args, false, true);
        else if (l.t !== "pos") chk([l.l, l.r], true, true);
      }
    }
  }
  if (unsafe) fail("unsafe");
  // stratification
  const preds = [...arity.keys()];
  const edges: Array<[string, string, boolean]> = [];
  const adj = new Map<string, Set<string>>();
  for (const p of preds) adj.set(p, new Set());
  for (const c of clauses) if (c.t === "rule") {
    for (const l of c.body) if (l.t === "pos" || l.t === "neg") {
      edges.push([c.head.pred, l.atom.pred, l.t === "neg"]);
      adj.get(c.head.pred)!.add(l.atom.pred);
    }
  }
  const reach = (from: string, to: string): boolean => {
    const seen = new Set<string>([from]);
    const st = [from];
    while (st.length) {
      const x = st.pop()!;
      if (x === to) return true;
      for (const y of adj.get(x)!) if (!seen.has(y)) { seen.add(y); st.push(y); }
    }
    return false;
  };
  for (const [h, q, neg] of edges) if (neg && reach(q, h)) fail("unstratifiable");
  const stratum = new Map<string, number>();
  for (const p of preds) stratum.set(p, 0);
  for (let changed = true; changed;) {
    changed = false;
    for (const [h, q, neg] of edges) {
      const need = stratum.get(q)! + (neg ? 1 : 0);
      if (stratum.get(h)! < need) { stratum.set(h, need); changed = true; }
    }
  }
  let maxS = 0;
  for (const v of stratum.values()) maxS = Math.max(maxS, v);

  const rels = new Map<string, Rel>();
  const rel = (p: string) => { let r = rels.get(p); if (!r) { r = new Rel(); rels.set(p, r); } return r; };
  for (const c of clauses) if (c.t === "fact") rel(c.atom.pred).add(c.atom.args.map(a => (a as any).v));

  const rulesByStratum: CRule[][] = [];
  for (let i = 0; i <= maxS; i++) rulesByStratum.push([]);
  for (const c of clauses) if (c.t === "rule") {
    const vars = new Map<string, number>();
    const ct = (t: Term): CTerm => {
      if (t.t === "c") return { c: t.v };
      if (t.t === "a") return null;
      let i = vars.get(t.name);
      if (i === undefined) { i = vars.size; vars.set(t.name, i); }
      return { v: i };
    };
    const pos: CAtom[] = [];
    for (const l of c.body) if (l.t === "pos") pos.push({ pred: l.atom.pred, args: l.atom.args.map(ct) });
    const head: CAtom = { pred: c.head.pred, args: c.head.args.map(ct) };
    const bound = new Set<number>();
    const filtersAfter: CRule["filtersAfter"] = [];
    for (let i = 0; i <= pos.length; i++) filtersAfter.push([]);
    // order of binding
    const boundAfter: Set<number>[] = [new Set()];
    for (let i = 0; i < pos.length; i++) {
      for (const a of pos[i].args) if (a && "v" in a) bound.add(a.v);
      boundAfter.push(new Set(bound));
    }
    const place = (vs: number[]): number => {
      for (let i = 0; i <= pos.length; i++) if (vs.every(v => boundAfter[i].has(v))) return i;
      return pos.length;
    };
    const val = (t: CTerm, env: (string | undefined)[]) => (t === null ? "" : "c" in t ? t.c : env[t.v]!);
    for (const l of c.body) {
      if (l.t === "pos") continue;
      if (l.t === "neg") {
        const args = l.atom.args.map(ct);
        const pr = l.atom.pred;
        const vs = args.filter((a): a is { v: number } => !!a && "v" in a).map(a => a.v);
        filtersAfter[place(vs)].push(env => {
          const r = rels.get(pr);
          if (!r) return true;
          const hasAnon = args.some(a => a === null);
          if (!hasAnon) return !r.keys.has(args.map(a => val(a, env)).join("\u0100"));
          for (const f of r.facts) {
            let ok = true;
            for (let k = 0; k < args.length; k++) if (args[k] !== null && f[k] !== val(args[k], env)) { ok = false; break; }
            if (ok) return false;
          }
          return true;
        });
      } else {
        const L = ct(l.l), R = ct(l.r);
        const vs = [L, R].filter((a): a is { v: number } => !!a && "v" in a).map(a => a.v);
        const op = l.t;
        filtersAfter[place(vs)].push(env => {
          const x = val(L, env), y = val(R, env);
          if (op === "eq") return x === y;
          if (op === "ne") return x !== y;
          const d = cmpVal(x, y);
          return op === "lt" ? d < 0 : d <= 0;
        });
      }
    }
    rulesByStratum[stratum.get(c.head.pred)!].push({ head, pos, nvars: vars.size, filtersAfter });
  }

  for (let s = 0; s <= maxS; s++) {
    const rules = rulesByStratum[s];
    if (!rules.length) continue;
    // delta per predicate
    let delta = new Map<string, string[][]>();
    const runRule = (r: CRule, deltaPos: number, out: Map<string, string[][]>) => {
      const env: (string | undefined)[] = new Array(r.nvars).fill(undefined);
      const emit = () => {
        const f = r.head.args.map(a => (a === null ? "" : "c" in a ? a.c : env[a.v]!));
        const k = f.join("\u0100");
        const R = rel(r.head.pred);
        if (R.keys.has(k)) return;
        let l = out.get(r.head.pred);
        if (!l) { l = []; out.set(r.head.pred, l); }
        l.push(f);
      };
      const go = (i: number) => {
        for (const fl of r.filtersAfter[i]) if (!fl(env)) return;
        if (i === r.pos.length) { emit(); return; }
        const a = r.pos[i];
        let cands: string[][];
        if (i === deltaPos) cands = delta.get(a.pred) || [];
        else {
          const R = rels.get(a.pred);
          if (!R) return;
          cands = R.facts;
          for (let c = 0; c < a.args.length; c++) {
            const t = a.args[c];
            if (t === null) continue;
            const v = "c" in t ? t.c : env[t.v];
            if (v !== undefined) { cands = R.index(c).get(v) || []; break; }
          }
        }
        const n = cands.length; // snapshot (facts only added after rounds anyway)
        for (let ci = 0; ci < n; ci++) {
          const f = cands[ci];
          const bound: number[] = [];
          let ok = true;
          for (let c = 0; c < a.args.length; c++) {
            const t = a.args[c];
            if (t === null) continue;
            if ("c" in t) { if (f[c] !== t.c) { ok = false; break; } }
            else if (env[t.v] === undefined) { env[t.v] = f[c]; bound.push(t.v); }
            else if (env[t.v] !== f[c]) { ok = false; break; }
          }
          if (ok) go(i + 1);
          for (const b of bound) env[b] = undefined;
        }
      };
      go(0);
    };
    const merge = (out: Map<string, string[][]>) => {
      const nd = new Map<string, string[][]>();
      for (const [p, fs] of out) {
        const R = rel(p);
        for (const f of fs) if (R.add(f)) {
          let l = nd.get(p);
          if (!l) { l = []; nd.set(p, l); }
          l.push(f);
        }
      }
      return nd;
    };
    let out = new Map<string, string[][]>();
    for (const r of rules) runRule(r, -1, out);
    delta = merge(out);
    while (delta.size) {
      out = new Map();
      for (const r of rules)
        for (let i = 0; i < r.pos.length; i++)
          if (stratum.get(r.pos[i].pred) === s && delta.has(r.pos[i].pred)) runRule(r, i, out);
      delta = merge(out);
    }
  }

  // queries
  const lines: string[] = [];
  for (const c of clauses) if (c.t !== "query") continue; else {
    const a = c.atom;
    lines.push("?- " + (c.count ? "count " : "") + showAtom(a) + ".");
    const names: string[] = [];
    for (const t of a.args) if (t.t === "v" && !names.includes(t.name)) names.push(t.name);
    const R = rels.get(a.pred);
    const tuples = new Map<string, string[]>();
    if (R) for (const f of R.facts) {
      const env = new Map<string, string>();
      let ok = true;
      for (let k = 0; k < a.args.length && ok; k++) {
        const t = a.args[k];
        if (t.t === "c") ok = f[k] === t.v;
        else if (t.t === "v") {
          const e = env.get(t.name);
          if (e === undefined) env.set(t.name, f[k]); else ok = e === f[k];
        }
      }
      if (ok) { const tp = names.map(n => env.get(n)!); tuples.set(tp.join("\u0100"), tp); }
    }
    if (c.count) lines.push("count = " + (names.length === 0 ? (tuples.size ? 1 : 0) : tuples.size));
    else if (names.length === 0) lines.push(tuples.size ? "yes" : "no");
    else if (!tuples.size) lines.push("no");
    else {
      const arr = [...tuples.values()].sort((x, y) => {
        for (let k = 0; k < x.length; k++) { const d = cmpVal(x[k], y[k]); if (d) return d; }
        return 0;
      });
      for (const tp of arr) lines.push(names.map((n, k) => n + " = " + show(tp[k])).join(", "));
    }
  }
  process.stdout.write(Buffer.from(lines.length ? lines.join("\n") + "\n" : "", "latin1"));
}
main();
