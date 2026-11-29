import * as fs from "node:fs";

type Tok = { k: string; s: string };
class ParseError extends Error {}

function lex(src: string): Tok[] {
  const toks: Tok[] = [];
  const n = src.length;
  let i = 0;
  const isL = (c: string) => c >= "a" && c <= "z";
  const isU = (c: string) => c >= "A" && c <= "Z";
  const isD = (c: string) => c >= "0" && c <= "9";
  while (i < n) {
    const c = src[i];
    if (c === " " || c === "\t" || c === "\n" || c === "\r") { i++; continue; }
    if (c === "%") { while (i < n && src[i] !== "\n") i++; continue; }
    if (isL(c) || isU(c)) {
      let j = i + 1;
      while (j < n && (isL(src[j]) || isU(src[j]) || isD(src[j]) || src[j] === "_")) j++;
      const w = src.slice(i, j);
      toks.push({ k: isU(c) ? "UPPER" : w === "not" ? "not" : w === "count" ? "count" : "LOWER", s: w });
      i = j; continue;
    }
    if (c === "_") {
      if (i + 1 < n && (isL(src[i + 1]) || isU(src[i + 1]) || isD(src[i + 1]) || src[i + 1] === "_")) throw new ParseError();
      toks.push({ k: "ANON", s: "_" }); i++; continue;
    }
    if (isD(c)) {
      let j = i + 1;
      while (j < n && isD(src[j])) j++;
      if (j - i > 18) throw new ParseError();
      toks.push({ k: "INT", s: src.slice(i, j) }); i = j; continue;
    }
    if (c === '"') {
      let j = i + 1; let b = "";
      for (;;) {
        if (j >= n || src[j] === "\n") throw new ParseError();
        const d = src[j];
        if (d === '"') { j++; break; }
        if (d === "\\") {
          if (j + 1 >= n || (src[j + 1] !== '"' && src[j + 1] !== "\\")) throw new ParseError();
          b += src[j + 1]; j += 2; continue;
        }
        b += d; j++;
      }
      toks.push({ k: "STRING", s: b }); i = j; continue;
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

// Terms: kind "c" constant (v = value id), "v" named variable (name), "a" anon
type Term = { t: "c"; v: number } | { t: "v"; name: string } | { t: "a" };
type Atom = { pred: string; args: Term[]; count?: boolean };
type Lit =
  | { kind: "pos"; atom: Atom }
  | { kind: "neg"; atom: Atom }
  | { kind: "eq" | "ne" | "lt" | "le"; l: Term; r: Term };
type Rule = { head: Atom; body: Lit[] };

// value interning
const vals: { int: boolean; str: boolean; s: string; n: bigint }[] = [];
const valMap = new Map<string, number>();
function intern(int: boolean, text: string, str = false): number {
  const norm = int ? BigInt(text).toString() : text;
  const key = (int ? "i" : str ? "q" : "s") + norm;
  let id = valMap.get(key);
  if (id === undefined) {
    id = vals.length;
    vals.push({ int, str, s: norm, n: int ? BigInt(norm) : 0n });
    valMap.set(key, id);
  }
  return id;
}
function cmpVal(a: number, b: number): number {
  if (a === b) return 0;
  const x = vals[a], y = vals[b];
  if (x.int && y.int) return x.n < y.n ? -1 : x.n > y.n ? 1 : 0;
  if (x.int) return -1;
  if (y.int) return 1;
  if (x.str !== y.str) return x.str ? 1 : -1;
  return x.s < y.s ? -1 : x.s > y.s ? 1 : 0;
}

const OPK: Record<string, "eq" | "ne" | "lt" | "le"> = { "=": "eq", "!=": "ne", "<": "lt", "<=": "le" };
function parse(toks: Tok[]) {
  let p = 0;
  const peek = (o = 0) => toks[p + o];
  const next = () => { if (p >= toks.length) throw new ParseError(); return toks[p++]; };
  const expect = (k: string) => { const t = next(); if (t.k !== k) throw new ParseError(); return t; };
  const term = (): Term => {
    const t = next();
    if (t.k === "LOWER") return { t: "c", v: intern(false, t.s) };
    if (t.k === "STRING") return { t: "c", v: intern(false, t.s, true) };
    if (t.k === "INT") return { t: "c", v: intern(true, t.s) };
    if (t.k === "UPPER") return { t: "v", name: t.s };
    if (t.k === "ANON") return { t: "a" };
    throw new ParseError();
  };
  const atom = (): Atom => {
    const name = expect("LOWER").s;
    const args: Term[] = [];
    if (peek() && peek().k === "(") {
      next();
      args.push(term());
      while (peek() && peek().k === ",") { next(); args.push(term()); }
      expect(")");
    }
    return { pred: name, args };
  };
  const facts: Atom[] = [], rules: Rule[] = [], queries: Atom[] = [];
  while (p < toks.length) {
    if (peek().k === "?-") {
      next();
      let cnt = false;
      if (peek() && peek().k === "count") { next(); cnt = true; }
      const a = atom(); a.count = cnt; expect("."); queries.push(a);
      continue;
    }
    const h = atom();
    const t = next();
    if (t.k === ".") { facts.push(h); continue; }
    if (t.k !== ":-") throw new ParseError();
    const body: Lit[] = [];
    for (;;) {
      const f = peek();
      if (!f) throw new ParseError();
      if (f.k === "not") { next(); body.push({ kind: "neg", atom: atom() }); }
      else if (f.k === "LOWER" && peek(1) && (peek(1).k === "=" || peek(1).k === "!=" || peek(1).k === "<" || peek(1).k === "<=")) {
        const l = term(); const op = next().k; const r = term();
        body.push({ kind: OPK[op], l, r });
      } else if (f.k === "LOWER") body.push({ kind: "pos", atom: atom() });
      else {
        const l = term(); const o = next();
        if (!(o.k in OPK)) throw new ParseError();
        const r = term();
        body.push({ kind: OPK[o.k], l, r });
      }
      const s = next();
      if (s.k === ".") break;
      if (s.k !== ",") throw new ParseError();
    }
    rules.push({ head: h, body });
  }
  return { facts, rules, queries };
}

function fail(cat: string): never {
  process.stdout.write("error: " + cat + "\n");
  process.exit(1);
}

class Relation {
  tuples: number[][] = [];
  keys = new Set<string>();
  idx = new Map<string, Map<string, number[][]>>();
  add(t: number[]): boolean {
    const k = t.join(",");
    if (this.keys.has(k)) return false;
    this.keys.add(k);
    this.tuples.push(t);
    for (const [mask, m] of this.idx) {
      const ik = ikey(t, mask);
      const l = m.get(ik);
      if (l) l.push(t); else m.set(ik, [t]);
    }
    return true;
  }
  lookup(mask: string, key: string): number[][] {
    let m = this.idx.get(mask);
    if (!m) {
      m = new Map();
      for (const t of this.tuples) {
        const ik = ikey(t, mask);
        const l = m.get(ik);
        if (l) l.push(t); else m.set(ik, [t]);
      }
      this.idx.set(mask, m);
    }
    return m.get(key) ?? EMPTY;
  }
}
const EMPTY: number[][] = [];
function ikey(t: number[], mask: string): string {
  let s = "";
  for (let i = 0; i < mask.length; i++) if (mask[i] === "1") s += t[i] + ",";
  return s;
}

function main() {
  const src = fs.readFileSync(0).toString("latin1");
  let prog;
  try { prog = parse(lex(src)); } catch (e) { if (e instanceof ParseError) fail("parse"); throw e; }
  const { facts, rules, queries } = prog;

  // arity
  const arity = new Map<string, number>();
  let arityBad = false;
  const noteAtom = (a: Atom) => {
    const x = arity.get(a.pred);
    if (x === undefined) arity.set(a.pred, a.args.length);
    else if (x !== a.args.length) arityBad = true;
  };
  facts.forEach(noteAtom); queries.forEach(noteAtom);
  for (const r of rules) { noteAtom(r.head); for (const l of r.body) if (l.kind === "pos" || l.kind === "neg") noteAtom(l.atom); }
  if (arityBad) fail("arity");

  // undefined
  const defd = new Set<string>();
  for (const f of facts) defd.add(f.pred);
  for (const r of rules) defd.add(r.head.pred);
  for (const q of queries) if (!defd.has(q.pred)) fail("undefined");
  for (const r of rules) for (const l of r.body) if ((l.kind === "pos" || l.kind === "neg") && !defd.has(l.atom.pred)) fail("undefined");

  // safety
  let unsafe = false;
  for (const f of facts) if (f.args.some(a => a.t !== "c")) unsafe = true;
  for (const r of rules) {
    if (r.head.args.some(a => a.t === "a")) unsafe = true;
    const posVars = new Set<string>();
    for (const l of r.body) if (l.kind === "pos") for (const a of l.atom.args) if (a.t === "v") posVars.add(a.name);
    const check = (ts: Term[]) => { for (const a of ts) if (a.t === "v" && !posVars.has(a.name)) unsafe = true; };
    check(r.head.args);
    for (const l of r.body) {
      if (l.kind === "neg") check(l.atom.args);
      else if (l.kind !== "pos") {
        if (l.l.t === "a" || l.r.t === "a") unsafe = true;
        check([l.l, l.r]);
      }
    }
  }
  if (unsafe) fail("unsafe");

  // stratification
  const edges = new Map<string, { to: string; neg: boolean }[]>();
  for (const r of rules) {
    let l = edges.get(r.head.pred);
    if (!l) { l = []; edges.set(r.head.pred, l); }
    for (const b of r.body) if (b.kind === "pos" || b.kind === "neg") l.push({ to: b.atom.pred, neg: b.kind === "neg" });
  }
  const reach = (from: string, target: string): boolean => {
    const seen = new Set<string>([from]); const st = [from];
    while (st.length) {
      const x = st.pop()!;
      if (x === target) return true;
      for (const e of edges.get(x) ?? []) if (!seen.has(e.to)) { seen.add(e.to); st.push(e.to); }
    }
    return false;
  };
  for (const [h, l] of edges) for (const e of l) if (e.neg && reach(e.to, h)) fail("unstratifiable");

  const preds = [...arity.keys()];
  const strat = new Map<string, number>();
  for (const p of preds) strat.set(p, 0);
  for (let changed = true; changed;) {
    changed = false;
    for (const [h, l] of edges) for (const e of l) {
      const need = strat.get(e.to)! + (e.neg ? 1 : 0);
      if (need > strat.get(h)!) { strat.set(h, need); changed = true; }
    }
  }

  // compile rules
  type CAtom = { pred: string; args: number[]; /* >=0 var slot, -1 anon, <=-2 const (-2 - id) */ };
  type CLit = { kind: "pos" | "neg"; a: CAtom } | { kind: "eq"; l: number; r: number } | { kind: "ne"; l: number; r: number } | { kind: "lt"; l: number; r: number } | { kind: "le"; l: number; r: number };
  type CRule = { head: CAtom; body: CLit[]; nvars: number; stratum: number };
  const rels = new Map<string, Relation>();
  const rel = (p: string) => { let r = rels.get(p); if (!r) { r = new Relation(); rels.set(p, r); } return r; };
  for (const f of facts) rel(f.pred).add(f.args.map(a => (a as { v: number }).v));

  const crules: CRule[] = rules.map(r => {
    const slots = new Map<string, number>();
    const enc = (t: Term): number => {
      if (t.t === "a") return -1;
      if (t.t === "c") return -2 - t.v;
      let s = slots.get(t.name);
      if (s === undefined) { s = slots.size; slots.set(t.name, s); }
      return s;
    };
    const ca = (a: Atom): CAtom => ({ pred: a.pred, args: a.args.map(enc) });
    const pos: CLit[] = [], other: CLit[] = [];
    for (const l of r.body) {
      if (l.kind === "pos") pos.push({ kind: "pos", a: ca(l.atom) });
      else if (l.kind === "neg") other.push({ kind: "neg", a: ca(l.atom) });
      else other.push({ kind: l.kind, l: enc(l.l), r: enc(l.r) } as CLit);
    }
    const head = ca(r.head);
    return { head, body: [...pos, ...other], nvars: slots.size, stratum: strat.get(r.head.pred)! };
  });

  const maxS = Math.max(0, ...crules.map(r => r.stratum));
  for (let s = 0; s <= maxS; s++) {
    const rs = crules.filter(r => r.stratum === s);
    if (!rs.length) continue;
    // delta relations for predicates in this stratum
    let delta = new Map<string, Relation>();
    const newFacts = new Map<string, Relation>();
    const run = (r: CRule, deltaIdx: number, dm: Map<string, Relation>) => {
      const env = new Array<number>(r.nvars).fill(-1);
      const out: number[][] = [];
      const val = (x: number) => x >= 0 ? env[x] : -2 - x;
      const go = (i: number) => {
        if (i === r.body.length) { out.push(r.head.args.map(val)); return; }
        const l = r.body[i];
        if (l.kind === "eq") { if (val(l.l) === val(l.r)) go(i + 1); return; }
        if (l.kind === "ne") { if (val(l.l) !== val(l.r)) go(i + 1); return; }
        if (l.kind === "lt") { if (cmpVal(val(l.l), val(l.r)) < 0) go(i + 1); return; }
        if (l.kind === "le") { if (cmpVal(val(l.l), val(l.r)) <= 0) go(i + 1); return; }
        const R = (i === deltaIdx ? dm.get(l.a.pred) : rels.get(l.a.pred));
        if (l.kind === "neg") {
          if (!R) { go(i + 1); return; }
          let mask = "", key = "";
          const a = l.a.args;
          for (let j = 0; j < a.length; j++) {
            if (a[j] === -1) mask += "0"; else { mask += "1"; key += val(a[j]) + ","; }
          }
          if (R.lookup(mask, key).length === 0) go(i + 1);
          return;
        }
        if (!R) return;
        const a = l.a.args;
        let mask = "", key = "", any = false;
        for (let j = 0; j < a.length; j++) {
          const x = a[j];
          if (x === -1 || (x >= 0 && env[x] < 0)) mask += "0";
          else { mask += "1"; key += val(x) + ","; any = true; }
        }
        const cands = any ? R.lookup(mask, key) : R.tuples;
        const n = cands.length;
        for (let c = 0; c < n; c++) {
          const t = cands[c];
          const bound: number[] = [];
          let ok = true;
          for (let j = 0; j < a.length; j++) {
            const x = a[j];
            if (x >= 0) {
              if (env[x] < 0) { env[x] = t[j]; bound.push(x); }
              else if (env[x] !== t[j]) { ok = false; break; }
            }
          }
          if (ok) go(i + 1);
          for (const x of bound) env[x] = -1;
        }
      };
      go(0);
      return out;
    };
    const commit = (r: CRule, out: number[][], nd: Map<string, Relation>) => {
      for (const t of out) {
        if (rel(r.head.pred).add(t)) {
          let d = nd.get(r.head.pred);
          if (!d) { d = new Relation(); nd.set(r.head.pred, d); }
          d.add(t);
        }
      }
    };
    let nd = new Map<string, Relation>();
    for (const r of rs) commit(r, run(r, -1, delta), nd);
    delta = nd;
    while (delta.size) {
      nd = new Map();
      for (const r of rs) {
        for (let i = 0; i < r.body.length; i++) {
          const l = r.body[i];
          if (l.kind !== "pos" || strat.get(l.a.pred) !== s || !delta.has(l.a.pred)) continue;
          commit(r, run(r, i, delta), nd);
        }
      }
      delta = nd;
    }
  }

  // queries
  const fmt = (v: number) => vals[v].str ? '"' + vals[v].s.replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"' : vals[v].s;
  const outp: string[] = [];
  for (const q of queries) {
    const hdr = "?- " + (q.count ? "count " : "") + q.pred + (q.args.length ? "(" + q.args.map(a => a.t === "c" ? fmt(a.v) : a.t === "v" ? a.name : "_").join(", ") + ")" : "") + ".";
    outp.push(hdr);
    const names: string[] = [];
    for (const a of q.args) if (a.t === "v" && !names.includes(a.name)) names.push(a.name);
    const R = rels.get(q.pred);
    const res = new Map<string, number[]>();
    if (R) for (const t of R.tuples) {
      const th = new Map<string, number>();
      let ok = true;
      for (let j = 0; j < q.args.length && ok; j++) {
        const a = q.args[j];
        if (a.t === "c") ok = a.v === t[j];
        else if (a.t === "v") { const o = th.get(a.name); if (o === undefined) th.set(a.name, t[j]); else ok = o === t[j]; }
      }
      if (ok) { const tup = names.map(n => th.get(n)!); res.set(tup.join(","), tup); }
    }
    if (q.count) { outp.push("count = " + res.size); continue; }
    if (res.size === 0) { outp.push("no"); continue; }
    if (names.length === 0) { outp.push("yes"); continue; }
    const tups = [...res.values()].sort((x, y) => {
      for (let i = 0; i < x.length; i++) { const c = cmpVal(x[i], y[i]); if (c) return c; }
      return 0;
    });
    for (const t of tups) outp.push(names.map((n, i) => n + " = " + fmt(t[i])).join(", "));
  }
  if (outp.length) fs.writeSync(1, Buffer.from(outp.join("\n") + "\n", "latin1"));
}
main();
