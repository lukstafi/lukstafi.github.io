import * as fs from "node:fs";

type Tok = { t: string; s: string };
class ParseError extends Error {}

function lex(buf: Buffer): Tok[] {
  const toks: Tok[] = [];
  const n = buf.length;
  let i = 0;
  const isLetter = (c: number) => (c >= 97 && c <= 122) || (c >= 65 && c <= 90);
  const isDigit = (c: number) => c >= 48 && c <= 57;
  while (i < n) {
    const c = buf[i];
    if (c === 32 || c === 9 || c === 10 || c === 13) { i++; continue; }
    if (c === 37) { while (i < n && buf[i] !== 10) i++; continue; }
    if (isLetter(c) || isDigit(c) || c === 95) {
      let j = i + 1;
      if (c === 95) {
        if (j < n && (isLetter(buf[j]) || isDigit(buf[j]) || buf[j] === 95)) throw new ParseError();
        toks.push({ t: "ANON", s: "_" }); i = j; continue;
      }
      while (j < n && (isLetter(buf[j]) || isDigit(buf[j]) || buf[j] === 95)) {
        if (isDigit(c) && !isDigit(buf[j])) break;
        j++;
      }
      const s = buf.toString("latin1", i, j);
      if (isDigit(c)) {
        if (s.length > 18) throw new ParseError();
        toks.push({ t: "INT", s: BigInt(s).toString() });
      } else if (c >= 65 && c <= 90) toks.push({ t: "UPPER", s });
      else if (s === "not") toks.push({ t: "not", s });
      else if (s === "count") toks.push({ t: "count", s });
      else toks.push({ t: "LOWER", s });
      i = j; continue;
    }
    if (c === 40) { toks.push({ t: "(", s: "(" }); i++; continue; }
    if (c === 41) { toks.push({ t: ")", s: ")" }); i++; continue; }
    if (c === 44) { toks.push({ t: ",", s: "," }); i++; continue; }
    if (c === 46) { toks.push({ t: ".", s: "." }); i++; continue; }
    if (c === 34) {
      let j = i + 1; let out = "";
      for (;;) {
        if (j >= n || buf[j] === 10) throw new ParseError();
        const d = buf[j];
        if (d === 34) { j++; break; }
        if (d === 92) {
          if (j + 1 < n && (buf[j + 1] === 34 || buf[j + 1] === 92)) { out += String.fromCharCode(buf[j + 1]); j += 2; continue; }
          throw new ParseError();
        }
        out += String.fromCharCode(d); j++;
      }
      toks.push({ t: "STRING", s: out }); i = j; continue;
    }
    if (c === 60) {
      if (buf[i + 1] === 61) { toks.push({ t: "<=", s: "<=" }); i += 2; }
      else { toks.push({ t: "<", s: "<" }); i++; }
      continue;
    }
    if (c === 61) { toks.push({ t: "=", s: "=" }); i++; continue; }
    if (c === 58 && buf[i + 1] === 45) { toks.push({ t: ":-", s: ":-" }); i += 2; continue; }
    if (c === 63 && buf[i + 1] === 45) { toks.push({ t: "?-", s: "?-" }); i += 2; continue; }
    if (c === 33 && buf[i + 1] === 61) { toks.push({ t: "!=", s: "!=" }); i += 2; continue; }
    throw new ParseError();
  }
  return toks;
}

// terms: variable (name), constant (val: "i"+digits or "a"+name), anon
type Term = { k: "v"; name: string } | { k: "c"; val: string } | { k: "a" };
type Atom = { pred: string; args: Term[] };
type Lit =
  | { k: "pos"; atom: Atom }
  | { k: "neg"; atom: Atom }
  | { k: "eq"; a: Term; b: Term }
  | { k: "ne"; a: Term; b: Term }
  | { k: "lt"; a: Term; b: Term }
  | { k: "le"; a: Term; b: Term };
type Clause =
  | { k: "fact"; atom: Atom }
  | { k: "rule"; head: Atom; body: Lit[] }
  | { k: "query"; atom: Atom; count?: boolean };

function parse(toks: Tok[]): Clause[] {
  let p = 0;
  const peek = (o = 0) => toks[p + o];
  const expect = (t: string) => {
    const x = toks[p];
    if (!x || x.t !== t) throw new ParseError();
    p++;
    return x;
  };
  const term = (): Term => {
    const x = toks[p];
    if (!x) throw new ParseError();
    p++;
    if (x.t === "LOWER") return { k: "c", val: "a" + x.s };
    if (x.t === "INT") return { k: "c", val: "i" + x.s };
    if (x.t === "STRING") return { k: "c", val: "s" + x.s };
    if (x.t === "UPPER") return { k: "v", name: x.s };
    if (x.t === "ANON") return { k: "a" };
    throw new ParseError();
  };
  const atom = (): Atom => {
    const name = expect("LOWER").s;
    const args: Term[] = [];
    if (peek() && peek().t === "(") {
      p++;
      args.push(term());
      while (peek() && peek().t === ",") { p++; args.push(term()); }
      expect(")");
    }
    return { pred: name, args };
  };
  const literal = (): Lit => {
    const x = peek();
    if (!x) throw new ParseError();
    if (x.t === "not") { p++; return { k: "neg", atom: atom() }; }
    if (x.t === "LOWER") {
      const y = peek(1);
      if (!(y && (y.t === "=" || y.t === "!=" || y.t === "<" || y.t === "<="))) return { k: "pos", atom: atom() };
    }
    const a = term();
    const o = toks[p];
    if (!o || (o.t !== "=" && o.t !== "!=" && o.t !== "<" && o.t !== "<=")) throw new ParseError();
    p++;
    const b = term();
    return { k: o.t === "=" ? "eq" : o.t === "!=" ? "ne" : o.t === "<" ? "lt" : "le", a, b };
  };
  const clauses: Clause[] = [];
  while (p < toks.length) {
    if (toks[p].t === "?-") {
      p++;
      let cnt = false;
      if (peek() && peek().t === "count") { p++; cnt = true; }
      const a = atom();
      expect(".");
      clauses.push({ k: "query", atom: a, count: cnt });
      continue;
    }
    const h = atom();
    if (peek() && peek().t === ":-") {
      p++;
      const body = [literal()];
      while (peek() && peek().t === ",") { p++; body.push(literal()); }
      expect(".");
      clauses.push({ k: "rule", head: h, body });
    } else {
      expect(".");
      clauses.push({ k: "fact", atom: h });
    }
  }
  return clauses;
}

function fail(cat: string): never {
  process.stdout.write("error: " + cat + "\n");
  process.exit(1);
}

function atomsOf(c: Clause): Atom[] {
  if (c.k === "rule") {
    const r = [c.head];
    for (const l of c.body) if (l.k === "pos" || l.k === "neg") r.push(l.atom);
    return r;
  }
  return [c.atom];
}

function checkUnsafe(c: Clause): boolean {
  if (c.k === "fact") return c.atom.args.some((t) => t.k !== "c");
  if (c.k === "query") return false;
  if (c.head.args.some((t) => t.k === "a")) return true;
  const safe = new Set<string>();
  for (const l of c.body)
    if (l.k === "pos") for (const t of l.atom.args) if (t.k === "v") safe.add(t.name);
  const need = (t: Term) => t.k === "v" && !safe.has(t.name);
  if (c.head.args.some(need)) return true;
  for (const l of c.body) {
    if (l.k === "neg") { if (l.atom.args.some(need)) return true; }
    else if (l.k === "eq" || l.k === "ne" || l.k === "lt" || l.k === "le") {
      if (l.a.k === "a" || l.b.k === "a") return true;
      if (need(l.a) || need(l.b)) return true;
    }
  }
  return false;
}

// ---------- evaluation ----------
type Tuple = string[];
class Rel {
  facts: Tuple[] = [];
  set = new Set<string>();
  idx = new Map<string, Tuple[]>();
  add(t: Tuple): boolean {
    const k = t.join("\uffff");
    if (this.set.has(k)) return false;
    this.set.add(k);
    this.facts.push(t);
    if (t.length > 0) {
      let l = this.idx.get(t[0]);
      if (!l) { l = []; this.idx.set(t[0], l); }
      l.push(t);
    }
    return true;
  }
}

function matchAtomTuple(args: Term[], t: Tuple): boolean {
  // for queries / negation: vars handled by caller; here only const/anon plus repeated vars
  const b = new Map<string, string>();
  for (let i = 0; i < args.length; i++) {
    const a = args[i];
    if (a.k === "c") { if (a.val !== t[i]) return false; }
    else if (a.k === "v") {
      const o = b.get(a.name);
      if (o === undefined) b.set(a.name, t[i]); else if (o !== t[i]) return false;
    }
  }
  return true;
}

function cmpVal(a: string, b: string): number {
    if (a[0] !== b[0]) return a[0] === "i" ? -1 : b[0] === "i" ? 1 : a[0] === "a" ? -1 : 1;
    const ai = a[0] === "i", bi = b[0] === "i";
    if (ai && bi) { const x = BigInt(a.slice(1)), y = BigInt(b.slice(1)); return x < y ? -1 : x > y ? 1 : 0; }
    if (ai) return -1;
    if (bi) return 1;
    return a < b ? -1 : a > b ? 1 : 0;
}

function main() {
  let clauses: Clause[];
  try {
    clauses = parse(lex(fs.readFileSync(0)));
  } catch (e) {
    if (e instanceof ParseError) fail("parse");
    throw e;
  }
  const arity = new Map<string, number>();
  for (const c of clauses)
    for (const a of atomsOf(c)) {
      const o = arity.get(a.pred);
      if (o === undefined) arity.set(a.pred, a.args.length);
      else if (o !== a.args.length) fail("arity");
    }
  const defined = new Set<string>();
  for (const c of clauses) {
    if (c.k === "fact") defined.add(c.atom.pred);
    else if (c.k === "rule") defined.add(c.head.pred);
  }
  for (const c of clauses) {
    if (c.k === "query") { if (!defined.has(c.atom.pred)) fail("undefined"); }
    else if (c.k === "rule")
      for (const l of c.body) if ((l.k === "pos" || l.k === "neg") && !defined.has(l.atom.pred)) fail("undefined");
  }
  if (clauses.some(checkUnsafe)) fail("unsafe");

  // dependency graph
  const edges = new Map<string, Set<string>>();
  const negEdges: [string, string][] = [];
  for (const c of clauses)
    if (c.k === "rule") {
      let s = edges.get(c.head.pred);
      if (!s) { s = new Set(); edges.set(c.head.pred, s); }
      for (const l of c.body)
        if (l.k === "pos" || l.k === "neg") {
          s.add(l.atom.pred);
          if (l.k === "neg") negEdges.push([c.head.pred, l.atom.pred]);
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
  for (const [h, q] of negEdges) if (reach(q, h)) fail("unstratifiable");

  // strata
  const strat = new Map<string, number>();
  for (const k of arity.keys()) strat.set(k, 0);
  let changed = true;
  while (changed) {
    changed = false;
    for (const c of clauses)
      if (c.k === "rule") {
        const h = c.head.pred;
        for (const l of c.body)
          if (l.k === "pos" || l.k === "neg") {
            const need = strat.get(l.atom.pred)! + (l.k === "neg" ? 1 : 0);
            if (strat.get(h)! < need) { strat.set(h, need); changed = true; }
          }
      }
  }
  let maxS = 0;
  for (const v of strat.values()) maxS = Math.max(maxS, v);

  const rels = new Map<string, Rel>();
  const rel = (p: string) => {
    let r = rels.get(p);
    if (!r) { r = new Rel(); rels.set(p, r); }
    return r;
  };
  for (const c of clauses)
    if (c.k === "fact") rel(c.atom.pred).add(c.atom.args.map((t) => (t as { val: string }).val));

  type Rule = {
    head: Atom; stratum: number;
    pos: Atom[]; neg: Atom[]; cmp: { op: string; a: Term; b: Term }[];
    nv: number; vid: Map<string, number>;
  };
  const rules: Rule[] = [];
  for (const c of clauses)
    if (c.k === "rule") {
      const vid = new Map<string, number>();
      const reg = (a: Atom) => { for (const t of a.args) if (t.k === "v" && !vid.has(t.name)) vid.set(t.name, vid.size); };
      const r: Rule = { head: c.head, stratum: strat.get(c.head.pred)!, pos: [], neg: [], cmp: [], nv: 0, vid };
      for (const l of c.body) {
        if (l.k === "pos") { r.pos.push(l.atom); reg(l.atom); }
        else if (l.k === "neg") r.neg.push(l.atom);
        else r.cmp.push({ op: l.k, a: l.a, b: l.b });
      }
      r.nv = vid.size;
      rules.push(r);
    }

  const run = (r: Rule, deltaIdx: number, delta: Tuple[] | null, out: Map<string, Tuple>) => {
    const env: (string | undefined)[] = new Array(r.nv).fill(undefined);
    const val = (t: Term): string => (t.k === "c" ? t.val : env[r.vid.get((t as { name: string }).name)!]!);
    const finish = () => {
      for (const cm of r.cmp) {
        const x = val(cm.a), y = val(cm.b);
        let ok: boolean;
        if (cm.op === "eq") ok = x === y;
        else if (cm.op === "ne") ok = x !== y;
        else if (cm.op === "lt") ok = cmpVal(x, y) < 0;
        else ok = cmpVal(x, y) <= 0;
        if (!ok) return;
      }
      for (const a of r.neg) {
        const rl = rels.get(a.pred);
        if (!rl) continue;
        const args = a.args;
        let cand = rl.facts;
        if (args.length > 0 && args[0].k !== "a") cand = rl.idx.get(val(args[0])) ?? [];
        for (const f of cand) {
          let ok = true;
          for (let i = 0; i < args.length; i++) {
            const t = args[i];
            if (t.k !== "a" && val(t) !== f[i]) { ok = false; break; }
          }
          if (ok) return;
        }
      }
      const tup = r.head.args.map(val);
      const k = tup.join("\uffff");
      if (!out.has(k) && !rel(r.head.pred).set.has(k)) out.set(k, tup);
    };
    const go = (i: number) => {
      if (i === r.pos.length) { finish(); return; }
      const a = r.pos[i];
      const args = a.args;
      let cand: Tuple[];
      if (i === deltaIdx) cand = delta!;
      else {
        const rl = rels.get(a.pred);
        if (!rl) return;
        cand = rl.facts;
        if (args.length > 0) {
          const t0 = args[0];
          if (t0.k === "c") cand = rl.idx.get(t0.val) ?? [];
          else if (t0.k === "v") {
            const v = env[r.vid.get(t0.name)!];
            if (v !== undefined) cand = rl.idx.get(v) ?? [];
          }
        }
      }
      for (const f of cand) {
        const bound: number[] = [];
        let ok = true;
        for (let j = 0; j < args.length; j++) {
          const t = args[j];
          if (t.k === "c") { if (t.val !== f[j]) { ok = false; break; } }
          else if (t.k === "v") {
            const id = r.vid.get(t.name)!;
            const cur = env[id];
            if (cur === undefined) { env[id] = f[j]; bound.push(id); }
            else if (cur !== f[j]) { ok = false; break; }
          }
        }
        if (ok) go(i + 1);
        for (const id of bound) env[id] = undefined;
      }
    };
    go(0);
  };

  for (let s = 0; s <= maxS; s++) {
    const rs = rules.filter((r) => r.stratum === s);
    if (!rs.length) continue;
    let out = new Map<string, Tuple>();
    const preds = new Map<string, Tuple[]>();
    const flush = () => {
      preds.clear();
      for (const r of rs) void r;
      return;
    };
    void flush;
    // round 0
    const headOf = (r: Rule) => r.head.pred;
    const outByRule: Map<string, Tuple>[] = [];
    for (const r of rs) {
      const o = new Map<string, Tuple>();
      run(r, -1, null, o);
      outByRule.push(o);
    }
    const commit = (): Map<string, Tuple[]> => {
      const delta = new Map<string, Tuple[]>();
      rs.forEach((r, i) => {
        const rl = rel(headOf(r));
        for (const t of outByRule[i].values()) {
          if (rl.add(t)) {
            let l = delta.get(headOf(r));
            if (!l) { l = []; delta.set(headOf(r), l); }
            l.push(t);
          }
        }
      });
      return delta;
    };
    let delta = commit();
    void out;
    while (delta.size > 0) {
      for (let i = 0; i < rs.length; i++) {
        const r = rs[i];
        const o = new Map<string, Tuple>();
        for (let j = 0; j < r.pos.length; j++) {
          if (strat.get(r.pos[j].pred) !== s) continue;
          const d = delta.get(r.pos[j].pred);
          if (!d) continue;
          run(r, j, d, o);
        }
        outByRule[i] = o;
      }
      delta = commit();
    }
  }

  // queries
  const fmt = (v: string) => v[0] === "s" ? '"' + v.slice(1).replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"' : v.slice(1);
  const lines: string[] = [];
  for (const c of clauses) {
    if (c.k !== "query") continue;
    const a = c.atom;
    const targ = (t: Term) => (t.k === "c" ? fmt(t.val) : t.k === "v" ? t.name : "_");
    lines.push("?- " + (c.count ? "count " : "") + a.pred + (a.args.length ? "(" + a.args.map(targ).join(", ") + ")" : "") + ".");
    const names: string[] = [];
    for (const t of a.args) if (t.k === "v" && !names.includes(t.name)) names.push(t.name);
    const rl = rels.get(a.pred);
    const tuples = new Map<string, string[]>();
    let any = false;
    if (rl)
      for (const f of rl.facts) {
        if (!matchAtomTuple(a.args, f)) continue;
        any = true;
        const tup = names.map((n) => f[a.args.findIndex((t) => t.k === "v" && t.name === n)]);
        tuples.set(tup.join("\uffff"), tup);
      }
    if (c.count) { lines.push("count = " + (names.length === 0 ? (any ? 1 : 0) : tuples.size)); continue; }
    if (names.length === 0) { lines.push(any ? "yes" : "no"); continue; }
    if (tuples.size === 0) { lines.push("no"); continue; }
    const arr = [...tuples.values()].sort((x, y) => {
      for (let i = 0; i < x.length; i++) { const c2 = cmpVal(x[i], y[i]); if (c2) return c2; }
      return 0;
    });
    for (const t of arr) lines.push(names.map((n, i) => n + " = " + fmt(t[i])).join(", "));
  }
  if (lines.length) process.stdout.write(Buffer.from(lines.join("\n") + "\n", "latin1"));
}
main();
