import * as fs from "node:fs";

type Tok = { k: string; s: string }; // k: LOWER UPPER ANON INT not ( ) , . :- ?- = !=
class ParseError extends Error {}

function lex(buf: Buffer): Tok[] {
  const out: Tok[] = [];
  const n = buf.length;
  let i = 0;
  const isDigit = (c: number) => c >= 48 && c <= 57;
  const isLow = (c: number) => c >= 97 && c <= 122;
  const isUp = (c: number) => c >= 65 && c <= 90;
  const isWord = (c: number) => isDigit(c) || isLow(c) || isUp(c) || c === 95;
  while (i < n) {
    const c = buf[i];
    if (c === 32 || c === 9 || c === 10 || c === 13) { i++; continue; }
    if (c === 37) { while (i < n && buf[i] !== 10) i++; continue; }
    if (isLow(c) || isUp(c)) {
      let j = i + 1;
      while (j < n && isWord(buf[j])) j++;
      const s = buf.toString("latin1", i, j);
      if (isUp(c)) out.push({ k: "UPPER", s });
      else if (s === "not") out.push({ k: "not", s });
      else if (s === "count") out.push({ k: "count", s });
      else out.push({ k: "LOWER", s });
      i = j; continue;
    }
    if (c === 95) {
      if (i + 1 < n && isWord(buf[i + 1])) throw new ParseError();
      out.push({ k: "ANON", s: "_" }); i++; continue;
    }
    if (isDigit(c)) {
      let j = i;
      while (j < n && isDigit(buf[j])) j++;
      if (j - i > 18) throw new ParseError();
      let s = buf.toString("latin1", i, j).replace(/^0+/, "");
      if (s === "") s = "0";
      out.push({ k: "INT", s }); i = j; continue;
    }
    if (c === 34) {
      let j = i + 1;
      let s = '"';
      for (;;) {
        if (j >= n) throw new ParseError();
        const d = buf[j];
        if (d === 10) throw new ParseError();
        if (d === 34) { j++; break; }
        if (d === 92) {
          if (j + 1 >= n || (buf[j + 1] !== 34 && buf[j + 1] !== 92)) throw new ParseError();
          s += String.fromCharCode(buf[j + 1]); j += 2; continue;
        }
        s += String.fromCharCode(d); j++;
      }
      out.push({ k: "STRING", s }); i = j; continue;
    }
    if (c === 60) {
      if (buf[i + 1] === 61) { out.push({ k: "<=", s: "<=" }); i += 2; }
      else { out.push({ k: "<", s: "<" }); i++; }
      continue;
    }
    const ch = String.fromCharCode(c);
    if (ch === "(" || ch === ")" || ch === "," || ch === "." || ch === "=") { out.push({ k: ch, s: ch }); i++; continue; }
    if (ch === ":" && buf[i + 1] === 45) { out.push({ k: ":-", s: ":-" }); i += 2; continue; }
    if (ch === "?" && buf[i + 1] === 45) { out.push({ k: "?-", s: "?-" }); i += 2; continue; }
    if (ch === "!" && buf[i + 1] === 61) { out.push({ k: "!=", s: "!=" }); i += 2; continue; }
    throw new ParseError();
  }
  return out;
}

// term: {t:"c", v} value string; {t:"v", name}; {t:"a"}
type Term = { t: "c"; v: string } | { t: "v"; name: string } | { t: "a" };
type Atom = { pred: string; args: Term[] };
type Lit = { kind: "pos" | "neg"; atom: Atom } | { kind: "eq" | "ne" | "lt" | "le"; a: Term; b: Term };
type Rule = { head: Atom; body: Lit[] };
type Clause = { kind: "fact"; atom: Atom } | { kind: "rule"; rule: Rule } | { kind: "query"; atom: Atom; count: boolean };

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
    if (t.k === "LOWER") return { t: "c", v: t.s };
    if (t.k === "INT") return { t: "c", v: "#" + t.s };
    if (t.k === "STRING") return { t: "c", v: t.s };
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
    if (peek().k === "?-") {
      p++;
      let cnt = false;
      if (peek() && peek().k === "count") { p++; cnt = true; }
      const a = atom();
      expect(".");
      clauses.push({ kind: "query", atom: a, count: cnt });
      continue;
    }
    const head = atom();
    if (peek() && peek().k === ".") { p++; clauses.push({ kind: "fact", atom: head }); continue; }
    expect(":-");
    const body: Lit[] = [];
    for (;;) {
      const t = peek();
      if (!t) throw new ParseError();
      if (t.k === "not") {
        p++;
        body.push({ kind: "neg", atom: atom() });
      } else if (t.k === "LOWER" && peek(1) && peek(1).k !== "=" && peek(1).k !== "!=" && peek(1).k !== "<" && peek(1).k !== "<=") {
        body.push({ kind: "pos", atom: atom() });
      } else {
        const a = term();
        const op = peek();
        if (!op || (op.k !== "=" && op.k !== "!=" && op.k !== "<" && op.k !== "<=")) throw new ParseError();
        p++;
        const b = term();
        body.push({ kind: op.k === "=" ? "eq" : op.k === "!=" ? "ne" : op.k === "<" ? "lt" : "le", a, b });
      }
      const n = peek();
      if (n && n.k === ",") { p++; continue; }
      break;
    }
    expect(".");
    clauses.push({ kind: "rule", rule: { head, body } });
  }
  return clauses;
}

function main(): void {
  const input = fs.readFileSync(0);
  const fail = (cat: string): never => {
    process.stdout.write("error: " + cat + "\n");
    process.exit(1);
  };
  let clauses: Clause[];
  try { clauses = parse(lex(input)); } catch (e) {
    if (e instanceof ParseError) return fail("parse");
    throw e;
  }
  // arity
  const arity = new Map<string, number>();
  let arityErr = false;
  const noteAtom = (a: Atom) => {
    const x = arity.get(a.pred);
    if (x === undefined) arity.set(a.pred, a.args.length);
    else if (x !== a.args.length) arityErr = true;
  };
  for (const c of clauses) {
    if (c.kind === "rule") {
      noteAtom(c.rule.head);
      for (const l of c.rule.body) if (l.kind === "pos" || l.kind === "neg") noteAtom(l.atom);
    } else noteAtom(c.atom);
  }
  if (arityErr) return fail("arity");
  {
    const defined = new Set<string>();
    for (const c of clauses) {
      if (c.kind === "fact") defined.add(c.atom.pred);
      else if (c.kind === "rule") defined.add(c.rule.head.pred);
    }
    for (const c of clauses) {
      if (c.kind === "query") { if (!defined.has(c.atom.pred)) return fail("undefined"); }
      else if (c.kind === "rule")
        for (const l of c.rule.body) if ((l.kind === "pos" || l.kind === "neg") && !defined.has(l.atom.pred)) return fail("undefined");
    }
  }
  // unsafe
  let unsafe = false;
  for (const c of clauses) {
    if (c.kind === "fact") {
      if (c.atom.args.some(t => t.t !== "c")) unsafe = true;
    } else if (c.kind === "rule") {
      const r = c.rule;
      if (r.head.args.some(t => t.t === "a")) unsafe = true;
      const bound = new Set<string>();
      for (const l of r.body) if (l.kind === "pos") for (const t of l.atom.args) if (t.t === "v") bound.add(t.name);
      const need = (t: Term) => {
        if (t.t === "v" && !bound.has(t.name)) unsafe = true;
      };
      r.head.args.forEach(need);
      for (const l of r.body) {
        if (l.kind === "neg") l.atom.args.forEach(need);
        else if ("a" in l) {
          if (l.a.t === "a" || l.b.t === "a") unsafe = true;
          need(l.a); need(l.b);
        }
      }
    }
  }
  if (unsafe) return fail("unsafe");
  // stratification
  const preds = new Set<string>(arity.keys());
  const edges: { h: string; q: string; neg: boolean }[] = [];
  for (const c of clauses) if (c.kind === "rule")
    for (const l of c.rule.body) if (l.kind === "pos" || l.kind === "neg")
      edges.push({ h: c.rule.head.pred, q: l.atom.pred, neg: l.kind === "neg" });
  const adj = new Map<string, string[]>();
  for (const e of edges) { if (!adj.has(e.h)) adj.set(e.h, []); adj.get(e.h)!.push(e.q); }
  const reach = (from: string, to: string): boolean => {
    const seen = new Set<string>([from]);
    const st = [from];
    while (st.length) {
      const x = st.pop()!;
      if (x === to) return true;
      for (const y of adj.get(x) ?? []) if (!seen.has(y)) { seen.add(y); st.push(y); }
    }
    return false;
  };
  for (const e of edges) if (e.neg && reach(e.q, e.h)) return fail("unstratifiable");
  const strat = new Map<string, number>();
  for (const p of preds) strat.set(p, 0);
  for (let changed = true; changed;) {
    changed = false;
    for (const e of edges) {
      const need = strat.get(e.q)! + (e.neg ? 1 : 0);
      if (strat.get(e.h)! < need) { strat.set(e.h, need); changed = true; }
    }
  }

  const show = (v: string) => (v[0] === "#" ? v.slice(1) : v[0] === '"' ? '"' + v.slice(1).replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"' : v);
  const rank = (x: string) => (x[0] === "#" ? 0 : x[0] === '"' ? 2 : 1);
  const cmpVal = (x: string, y: string): number => {
    const rx = rank(x), ry = rank(y);
    if (rx !== ry) return rx - ry;
    if (rx === 0) {
      if (x.length !== y.length) return x.length - y.length;
      return x < y ? -1 : x > y ? 1 : 0;
    }
    return x < y ? -1 : x > y ? 1 : 0;
  };
  // evaluation
  class Rel {
    rows: string[][] = [];
    keys = new Set<string>();
    idx = new Map<number, Map<string, string[][]>>();
    add(r: string[]): boolean {
      const k = r.join("\u0100");
      if (this.keys.has(k)) return false;
      this.keys.add(k);
      this.rows.push(r);
      for (const [col, m] of this.idx) {
        const l = m.get(r[col]);
        if (l) l.push(r); else m.set(r[col], [r]);
      }
      return true;
    }
    index(col: number): Map<string, string[][]> {
      let m = this.idx.get(col);
      if (!m) {
        m = new Map();
        for (const r of this.rows) {
          const l = m.get(r[col]);
          if (l) l.push(r); else m.set(r[col], [r]);
        }
        this.idx.set(col, m);
      }
      return m;
    }
  }
  const rels = new Map<string, Rel>();
  const rel = (p: string) => { let r = rels.get(p); if (!r) { r = new Rel(); rels.set(p, r); } return r; };
  for (const c of clauses) if (c.kind === "fact") rel(c.atom.pred).add(c.atom.args.map(t => (t as any).v as string));

  type CT = { c: string } | { v: number } | { a: true };
  type CA = { pred: string; args: CT[] };
  type CR = { head: CA; pos: CA[]; neg: CA[]; cmp: { op: string; a: CT; b: CT }[]; nv: number; stratum: number };
  const crules: CR[] = [];
  for (const c of clauses) {
    if (c.kind !== "rule") continue;
    const vm = new Map<string, number>();
    const ct = (t: Term): CT => {
      if (t.t === "c") return { c: t.v };
      if (t.t === "a") return { a: true };
      let i = vm.get(t.name);
      if (i === undefined) { i = vm.size; vm.set(t.name, i); }
      return { v: i };
    };
    const ca = (a: Atom): CA => ({ pred: a.pred, args: a.args.map(ct) });
    const r = c.rule;
    const cr: CR = { head: null as any, pos: [], neg: [], cmp: [], nv: 0, stratum: strat.get(r.head.pred)! };
    for (const l of r.body) {
      if (l.kind === "pos") cr.pos.push(ca(l.atom));
      else if (l.kind === "neg") cr.neg.push(ca(l.atom));
    }
    for (const l of r.body) if ("a" in l) cr.cmp.push({ op: l.kind, a: ct(l.a), b: ct(l.b) });
    cr.head = ca(r.head);
    cr.nv = vm.size;
    crules.push(cr);
  }
  let maxS = 0;
  for (const v of strat.values()) if (v > maxS) maxS = v;

  const val = (t: CT, env: (string | undefined)[]): string | undefined =>
    "c" in t ? t.c : "v" in t ? env[t.v] : undefined;

  const negHolds = (a: CA, env: (string | undefined)[]): boolean => {
    const r = rels.get(a.pred);
    if (!r) return true;
    outer: for (const row of r.rows) {
      for (let i = 0; i < a.args.length; i++) {
        const t = a.args[i];
        if ("a" in t) continue;
        if (row[i] !== val(t, env)) continue outer;
      }
      return false;
    }
    return true;
  };

  const fire = (cr: CR, deltaIdx: number, delta: Map<string, string[][]>, out: string[][], outPred: string[]) => {
    const env: (string | undefined)[] = new Array(cr.nv).fill(undefined);
    const emit = () => {
      for (const c of cr.cmp) {
        const x = val(c.a, env)!, y = val(c.b, env)!;
        if (c.op === "eq") { if (x !== y) return; }
        else if (c.op === "ne") { if (x === y) return; }
        else {
          const d = cmpVal(x, y);
          if (c.op === "lt" ? d >= 0 : d > 0) return;
        }
      }
      for (const a of cr.neg) if (!negHolds(a, env)) return;
      out.push(cr.head.args.map(t => val(t, env)!));
      outPred.push(cr.head.pred);
    };
    const go = (k: number) => {
      if (k === cr.pos.length) { emit(); return; }
      const a = cr.pos[k];
      let rows: string[][];
      if (k === deltaIdx) rows = delta.get(a.pred) ?? [];
      else {
        const r = rels.get(a.pred);
        if (!r) return;
        rows = r.rows;
        for (let i = 0; i < a.args.length; i++) {
          const v = val(a.args[i], env);
          if (v !== undefined) { rows = r.index(i).get(v) ?? []; break; }
        }
      }
      const n = rows.length;
      for (let ri = 0; ri < n; ri++) {
        const row = rows[ri];
        const set: number[] = [];
        let ok = true;
        for (let i = 0; i < a.args.length; i++) {
          const t = a.args[i];
          if ("a" in t) continue;
          if ("c" in t) { if (row[i] !== t.c) { ok = false; break; } }
          else if (env[t.v] === undefined) { env[t.v] = row[i]; set.push(t.v); }
          else if (env[t.v] !== row[i]) { ok = false; break; }
        }
        if (ok) go(k + 1);
        for (const v of set) env[v] = undefined;
      }
    };
    go(0);
  };

  for (let s = 0; s <= maxS; s++) {
    const rs = crules.filter(r => r.stratum === s);
    if (rs.length === 0) continue;
    let delta = new Map<string, string[][]>();
    for (const [p, r] of rels) delta.set(p, r.rows.slice());
    let first = true;
    for (;;) {
      const out: string[][] = [], outP: string[] = [];
      for (const cr of rs) {
        if (cr.pos.length === 0) { if (first) fire(cr, -1, delta, out, outP); continue; }
        for (let k = 0; k < cr.pos.length; k++) {
          const d = delta.get(cr.pos[k].pred);
          if (!d || d.length === 0) continue;
          fire(cr, k, delta, out, outP);
        }
      }
      first = false;
      const nd = new Map<string, string[][]>();
      for (let i = 0; i < out.length; i++) {
        if (rel(outP[i]).add(out[i])) {
          let l = nd.get(outP[i]);
          if (!l) { l = []; nd.set(outP[i], l); }
          l.push(out[i]);
        }
      }
      if (nd.size === 0) break;
      delta = nd;
    }
  }

  // queries
  const lines: string[] = [];
  for (const c of clauses) {
    if (c.kind !== "query") continue;
    const a = c.atom;
    const targ = (t: Term) => (t.t === "c" ? show(t.v) : t.t === "v" ? t.name : "_");
    lines.push("?- " + (c.count ? "count " : "") + a.pred + (a.args.length ? "(" + a.args.map(targ).join(", ") + ")" : "") + ".");
    const vars: string[] = [];
    for (const t of a.args) if (t.t === "v" && !vars.includes(t.name)) vars.push(t.name);
    const r = rels.get(a.pred);
    const tuples: string[][] = [];
    const seen = new Set<string>();
    let any = false;
    if (r) for (const row of r.rows) {
      const env = new Map<string, string>();
      let ok = true;
      for (let i = 0; i < a.args.length && ok; i++) {
        const t = a.args[i];
        if (t.t === "a") continue;
        if (t.t === "c") { if (row[i] !== t.v) ok = false; }
        else if (env.has(t.name)) { if (env.get(t.name) !== row[i]) ok = false; }
        else env.set(t.name, row[i]);
      }
      if (!ok) continue;
      any = true;
      const tup = vars.map(v => env.get(v)!);
      const key = tup.join("\u0100");
      if (!seen.has(key)) { seen.add(key); tuples.push(tup); }
    }
    if (c.count) { lines.push("count = " + (vars.length === 0 ? (any ? 1 : 0) : tuples.length)); continue; }
    if (vars.length === 0) { lines.push(any ? "yes" : "no"); continue; }
    if (tuples.length === 0) { lines.push("no"); continue; }
    tuples.sort((p, q) => {
      for (let i = 0; i < p.length; i++) { const d = cmpVal(p[i], q[i]); if (d) return d; }
      return 0;
    });
    for (const t of tuples) lines.push(vars.map((v, i) => v + " = " + show(t[i])).join(", "));
  }
  if (lines.length) process.stdout.write(Buffer.from(lines.join("\n") + "\n", "latin1"));
}
main();
