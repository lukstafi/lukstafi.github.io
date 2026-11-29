import * as fs from "node:fs";

type Val = bigint | string;
type Term = { k: "c"; v: Val } | { k: "v"; name: string } | { k: "a" };
type Atom = { pred: string; args: Term[] };
type Lit =
  | { t: "pos"; atom: Atom }
  | { t: "neg"; atom: Atom }
  | { t: "eq"; a: Term; b: Term }
  | { t: "ne"; a: Term; b: Term }
  | { t: "lt"; a: Term; b: Term }
  | { t: "le"; a: Term; b: Term };
type Rule = { head: Atom; body: Lit[] };

class ParseError extends Error {}

type Tok = { k: string; s: string };

function tokenize(buf: Buffer): Tok[] {
  const toks: Tok[] = [];
  const n = buf.length;
  let i = 0;
  const isL = (c: number) => c >= 97 && c <= 122;
  const isU = (c: number) => c >= 65 && c <= 90;
  const isD = (c: number) => c >= 48 && c <= 57;
  const isW = (c: number) => isL(c) || isU(c) || isD(c) || c === 95;
  while (i < n) {
    const c = buf[i];
    if (c === 32 || c === 9 || c === 10 || c === 13) { i++; continue; }
    if (c === 37) { while (i < n && buf[i] !== 10) i++; continue; }
    if (isL(c) || isU(c)) {
      let j = i + 1;
      while (j < n && isW(buf[j])) j++;
      const s = buf.toString("latin1", i, j);
      toks.push({ k: isU(c) ? "UPPER" : s === "not" ? "not" : s === "count" ? "count" : "LOWER", s });
      i = j; continue;
    }
    if (c === 95) {
      if (i + 1 < n && isW(buf[i + 1])) throw new ParseError();
      toks.push({ k: "ANON", s: "_" }); i++; continue;
    }
    if (c === 34) {
      let j = i + 1;
      let out = "\u0001";
      for (;;) {
        if (j >= n) throw new ParseError();
        const d = buf[j];
        if (d === 34) break;
        if (d === 10) throw new ParseError();
        if (d === 92) {
          const e = buf[j + 1];
          if (j + 1 >= n || (e !== 34 && e !== 92)) throw new ParseError();
          out += String.fromCharCode(e); j += 2; continue;
        }
        out += String.fromCharCode(d); j++;
      }
      toks.push({ k: "STRING", s: out });
      i = j + 1; continue;
    }
    if (c === 60) {
      if (buf[i + 1] === 61) { toks.push({ k: "<=", s: "<=" }); i += 2; }
      else { toks.push({ k: "<", s: "<" }); i++; }
      continue;
    }
    if (isD(c)) {
      let j = i;
      while (j < n && isD(buf[j])) j++;
      if (j - i > 18) throw new ParseError();
      toks.push({ k: "INT", s: buf.toString("latin1", i, j) });
      i = j; continue;
    }
    if (c === 40 || c === 41 || c === 44 || c === 46 || c === 61) {
      const s = String.fromCharCode(c);
      toks.push({ k: s, s }); i++; continue;
    }
    if (c === 58 && buf[i + 1] === 45) { toks.push({ k: ":-", s: ":-" }); i += 2; continue; }
    if (c === 63 && buf[i + 1] === 45) { toks.push({ k: "?-", s: "?-" }); i += 2; continue; }
    if (c === 33 && buf[i + 1] === 61) { toks.push({ k: "!=", s: "!=" }); i += 2; continue; }
    throw new ParseError();
  }
  return toks;
}

type Clause =
  | { t: "fact"; atom: Atom }
  | { t: "rule"; rule: Rule }
  | { t: "query"; atom: Atom; count: boolean };

function parse(toks: Tok[]): Clause[] {
  let p = 0;
  const peek = (o = 0) => (p + o < toks.length ? toks[p + o].k : "EOF");
  const expect = (k: string): Tok => {
    if (peek() !== k) throw new ParseError();
    return toks[p++];
  };
  const term = (): Term => {
    const t = toks[p];
    switch (peek()) {
      case "LOWER": p++; return { k: "c", v: t.s };
      case "STRING": p++; return { k: "c", v: t.s };
      case "INT": p++; return { k: "c", v: BigInt(t.s) };
      case "UPPER": p++; return { k: "v", name: t.s };
      case "ANON": p++; return { k: "a" };
    }
    throw new ParseError();
  };
  const atom = (): Atom => {
    const name = expect("LOWER").s;
    const args: Term[] = [];
    if (peek() === "(") {
      p++;
      args.push(term());
      while (peek() === ",") { p++; args.push(term()); }
      expect(")");
    }
    return { pred: name, args };
  };
  const literal = (): Lit => {
    if (peek() === "not") { p++; return { t: "neg", atom: atom() }; }
    const k = peek();
    if (k === "LOWER" && peek(1) !== "=" && peek(1) !== "!=" && peek(1) !== "<" && peek(1) !== "<=") return { t: "pos", atom: atom() };
    const a = term();
    const op = peek();
    if (op !== "=" && op !== "!=" && op !== "<" && op !== "<=") throw new ParseError();
    p++;
    const b = term();
    return { t: op === "=" ? "eq" : op === "!=" ? "ne" : op === "<" ? "lt" : "le", a, b };
  };
  const out: Clause[] = [];
  while (p < toks.length) {
    if (peek() === "?-") {
      p++;
      let cnt = false;
      if (peek() === "count") { p++; cnt = true; }
      const a = atom();
      expect(".");
      out.push({ t: "query", atom: a, count: cnt });
      continue;
    }
    const head = atom();
    if (peek() === ".") { p++; out.push({ t: "fact", atom: head }); continue; }
    expect(":-");
    const body = [literal()];
    while (peek() === ",") { p++; body.push(literal()); }
    expect(".");
    out.push({ t: "rule", rule: { head, body } });
  }
  return out;
}

function fail(cat: string): never {
  process.stdout.write("error: " + cat + "\n");
  process.exit(1);
}

function isStr(v: Val): v is string { return typeof v === "string" && v.charCodeAt(0) === 1; }
function valStr(v: Val): string {
  if (typeof v === "bigint") return v.toString();
  if (isStr(v)) return '"' + v.slice(1).replace(/[\\"]/g, (m) => "\\" + m) + '"';
  return v;
}
function termStr(t: Term): string { return t.k === "c" ? valStr(t.v) : t.k === "v" ? t.name : "_"; }
function atomStr(a: Atom): string {
  return a.args.length ? a.pred + "(" + a.args.map(termStr).join(", ") + ")" : a.pred;
}
function cmpVal(a: Val, b: Val): number {
  if (typeof a === "bigint") {
    if (typeof b === "bigint") return a < b ? -1 : a > b ? 1 : 0;
    return -1;
  }
  if (typeof b === "bigint") return 1;
  if (isStr(a) !== isStr(b)) return isStr(a) ? 1 : -1;
  const x = Buffer.from(a, "latin1"), y = Buffer.from(b, "latin1");
  return Buffer.compare(x, y);
}
function key(vals: Val[]): string {
  return vals.map(vkey).join("");
}
function vkey(v: Val): string { return typeof v === "bigint" ? "i" + v + ";" : "s" + v.length + ":" + v; }

class Rel {
  set = new Set<string>();
  rows: Val[][] = [];
  idx: Map<string, Val[][]>[] = [];
  constructor(arity: number) { for (let i = 0; i < arity; i++) this.idx.push(new Map()); }
  add(row: Val[]): boolean {
    const k = key(row);
    if (this.set.has(k)) return false;
    this.set.add(k);
    this.rows.push(row);
    for (let i = 0; i < row.length; i++) {
      const vk = vkey(row[i]);
      let l = this.idx[i].get(vk);
      if (!l) { l = []; this.idx[i].set(vk, l); }
      l.push(row);
    }
    return true;
  }
}

function main() {
  const input = fs.readFileSync(0);
  let clauses: Clause[];
  try { clauses = parse(tokenize(input)); } catch (e) {
    if (e instanceof ParseError) fail("parse");
    throw e;
  }
  // arity
  const arity = new Map<string, number>();
  const allAtoms: Atom[] = [];
  for (const c of clauses) {
    if (c.t === "rule") {
      allAtoms.push(c.rule.head);
      for (const l of c.rule.body) if (l.t === "pos" || l.t === "neg") allAtoms.push(l.atom);
    } else allAtoms.push(c.atom);
  }
  for (const a of allAtoms) {
    const e = arity.get(a.pred);
    if (e === undefined) arity.set(a.pred, a.args.length);
    else if (e !== a.args.length) fail("arity");
  }
  // undefined
  {
    const defd = new Set<string>();
    for (const c of clauses) {
      if (c.t === "fact") defd.add(c.atom.pred);
      else if (c.t === "rule") defd.add(c.rule.head.pred);
    }
    for (const c of clauses) {
      if (c.t === "query") { if (!defd.has(c.atom.pred)) fail("undefined"); }
      else if (c.t === "rule")
        for (const l of c.rule.body) if ((l.t === "pos" || l.t === "neg") && !defd.has(l.atom.pred)) fail("undefined");
    }
  }
  // unsafe
  const hasVar = (a: Atom) => a.args.some((t) => t.k !== "c");
  for (const c of clauses) {
    if (c.t === "fact" && hasVar(c.atom)) fail("unsafe");
    if (c.t === "rule") {
      const r = c.rule;
      if (r.head.args.some((t) => t.k === "a")) fail("unsafe");
      const pos = new Set<string>();
      for (const l of r.body) if (l.t === "pos") for (const t of l.atom.args) if (t.k === "v") pos.add(t.name);
      const need = (ts: Term[]) => {
        for (const t of ts) if (t.k === "v" && !pos.has(t.name)) fail("unsafe");
      };
      need(r.head.args);
      for (const l of r.body) {
        if (l.t === "neg") need(l.atom.args);
        else if (l.t === "eq" || l.t === "ne" || l.t === "lt" || l.t === "le") {
          if (l.a.k === "a" || l.b.k === "a") fail("unsafe");
          need([l.a, l.b]);
        }
      }
    }
  }
  // stratification
  const preds = [...arity.keys()];
  const edges: { h: string; q: string; neg: boolean }[] = [];
  const rules: Rule[] = [];
  for (const c of clauses) if (c.t === "rule") {
    rules.push(c.rule);
    for (const l of c.rule.body) if (l.t === "pos" || l.t === "neg")
      edges.push({ h: c.rule.head.pred, q: l.atom.pred, neg: l.t === "neg" });
  }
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
  for (const e of edges) if (e.neg && reach(e.q, e.h)) fail("unstratifiable");
  const strat = new Map<string, number>();
  for (const p of preds) strat.set(p, 0);
  for (let ch = true; ch; ) {
    ch = false;
    for (const e of edges) {
      const need = strat.get(e.q)! + (e.neg ? 1 : 0);
      if (strat.get(e.h)! < need) { strat.set(e.h, need); ch = true; }
    }
  }
  let maxS = 0;
  for (const v of strat.values()) maxS = Math.max(maxS, v);

  // model
  const rels = new Map<string, Rel>();
  for (const [p, n] of arity) rels.set(p, new Rel(n));
  for (const c of clauses) if (c.t === "fact")
    rels.get(c.atom.pred)!.add(c.atom.args.map((t) => (t as { v: Val }).v));

  const evalRule = (r: Rule, deltaIdx: number, delta: Map<string, Val[][]>, emit: (row: Val[]) => void) => {
    // order: positive atoms first (in order), then the rest
    const body = r.body;
    const order: number[] = [];
    for (let i = 0; i < body.length; i++) if (body[i].t === "pos") order.push(i);
    for (let i = 0; i < body.length; i++) if (body[i].t !== "pos") order.push(i);
    const env = new Map<string, Val>();
    const get = (t: Term): Val | undefined => (t.k === "c" ? t.v : t.k === "v" ? env.get(t.name) : undefined);
    const go = (oi: number) => {
      if (oi === order.length) {
        emit(r.head.args.map((t) => get(t)!));
        return;
      }
      const bi = order[oi];
      const l = body[bi];
      if (l.t === "eq") { if (get(l.a) === get(l.b)) go(oi + 1); return; }
      if (l.t === "ne") { if (get(l.a) !== get(l.b)) go(oi + 1); return; }
      if (l.t === "lt") { if (cmpVal(get(l.a)!, get(l.b)!) < 0) go(oi + 1); return; }
      if (l.t === "le") { if (cmpVal(get(l.a)!, get(l.b)!) <= 0) go(oi + 1); return; }
      const a = l.atom;
      const rel = rels.get(a.pred)!;
      if (l.t === "neg") {
        const vals = a.args.map(get);
        if (vals.every((v) => v !== undefined)) {
          if (rel.set.has(key(vals as Val[]))) return;
        } else {
          for (const row of rel.rows) {
            let ok = true;
            for (let i = 0; i < vals.length; i++) if (vals[i] !== undefined && vals[i] !== row[i]) { ok = false; break; }
            if (ok) return;
          }
        }
        go(oi + 1);
        return;
      }
      let rows: Val[][];
      if (bi === deltaIdx) rows = delta.get(a.pred) ?? [];
      else {
        rows = rel.rows;
        let best: Val[][] | undefined;
        for (let i = 0; i < a.args.length; i++) {
          const v = get(a.args[i]);
          if (v !== undefined) {
            const cand = rel.idx[i].get(vkey(v)) ?? [];
            if (!best || cand.length < best.length) best = cand;
          }
        }
        if (best) rows = best;
      }
      const n = rows.length; // snapshot (rows may grow during emit)
      for (let ri = 0; ri < n; ri++) {
        const row = rows[ri];
        const bound: string[] = [];
        let ok = true;
        for (let i = 0; i < a.args.length; i++) {
          const t = a.args[i];
          if (t.k === "a") continue;
          if (t.k === "c") { if (t.v !== row[i]) { ok = false; break; } continue; }
          const cur = env.get(t.name);
          if (cur === undefined) { env.set(t.name, row[i]); bound.push(t.name); }
          else if (cur !== row[i]) { ok = false; break; }
        }
        if (ok) go(oi + 1);
        for (const b of bound) env.delete(b);
      }
    };
    go(0);
  };

  for (let s = 0; s <= maxS; s++) {
    const rs = rules.filter((r) => strat.get(r.head.pred) === s);
    if (!rs.length) continue;
    let delta = new Map<string, Val[][]>();
    const newDelta = new Map<string, Val[][]>();
    const emitFor = (r: Rule) => (row: Val[]) => {
      if (rels.get(r.head.pred)!.add(row)) {
        let l = newDelta.get(r.head.pred);
        if (!l) { l = []; newDelta.set(r.head.pred, l); }
        l.push(row);
      }
    };
    // initial: full evaluation
    for (const r of rs) evalRule(r, -1, delta, emitFor(r));
    delta = new Map(newDelta);
    newDelta.clear();
    while (delta.size) {
      for (const r of rs) {
        for (let i = 0; i < r.body.length; i++) {
          const l = r.body[i];
          if (l.t === "pos" && strat.get(l.atom.pred) === s && delta.has(l.atom.pred))
            evalRule(r, i, delta, emitFor(r));
        }
      }
      delta = new Map(newDelta);
      newDelta.clear();
    }
  }

  // queries
  const out: string[] = [];
  for (const c of clauses) {
    if (c.t !== "query") continue;
    const q = c.atom;
    out.push("?- " + (c.count ? "count " : "") + atomStr(q) + ".");
    const vars: string[] = [];
    for (const t of q.args) if (t.k === "v" && !vars.includes(t.name)) vars.push(t.name);
    const rel = rels.get(q.pred)!;
    const tuples = new Map<string, Val[]>();
    for (const row of rel.rows) {
      const env = new Map<string, Val>();
      let ok = true;
      for (let i = 0; i < q.args.length && ok; i++) {
        const t = q.args[i];
        if (t.k === "a") continue;
        if (t.k === "c") { if (t.v !== row[i]) ok = false; continue; }
        const cur = env.get(t.name);
        if (cur === undefined) env.set(t.name, row[i]);
        else if (cur !== row[i]) ok = false;
      }
      if (ok) {
        const tup = vars.map((v) => env.get(v)!);
        tuples.set(key(tup), tup);
      }
    }
    if (c.count) { out.push("count = " + (vars.length === 0 ? Math.min(tuples.size, 1) : tuples.size)); continue; }
    if (tuples.size === 0) { out.push("no"); continue; }
    if (vars.length === 0) { out.push("yes"); continue; }
    const list = [...tuples.values()].sort((a, b) => {
      for (let i = 0; i < a.length; i++) { const c = cmpVal(a[i], b[i]); if (c) return c; }
      return 0;
    });
    for (const tup of list) out.push(vars.map((v, i) => v + " = " + valStr(tup[i])).join(", "));
  }
  if (out.length) process.stdout.write(out.join("\n") + "\n");
}

main();
