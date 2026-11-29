import * as fs from "fs";

class ParseError extends Error {}

type Tok = { t: string; s: string };

function lex(buf: Buffer): Tok[] {
  const toks: Tok[] = [];
  const n = buf.length;
  let i = 0;
  const isLower = (c: number) => c >= 97 && c <= 122;
  const isUpper = (c: number) => c >= 65 && c <= 90;
  const isDigit = (c: number) => c >= 48 && c <= 57;
  const isAl = (c: number) => isLower(c) || isUpper(c) || isDigit(c) || c === 95;
  while (i < n) {
    const c = buf[i];
    if (c === 32 || c === 9 || c === 10 || c === 13) { i++; continue; }
    if (c === 37) { while (i < n && buf[i] !== 10) i++; continue; }
    if (isLower(c) || isUpper(c)) {
      let j = i + 1;
      while (j < n && isAl(buf[j])) j++;
      const s = buf.toString("latin1", i, j);
      if (isUpper(c)) toks.push({ t: "upper", s });
      else if (s === "not") toks.push({ t: "not", s });
      else if (s === "count") toks.push({ t: "count", s });
      else toks.push({ t: "lower", s });
      i = j; continue;
    }
    if (isDigit(c)) {
      let j = i + 1;
      while (j < n && isDigit(buf[j])) j++;
      if (j - i > 18) throw new ParseError();
      toks.push({ t: "int", s: buf.toString("latin1", i, j) });
      i = j; continue;
    }
    if (c === 95) {
      if (i + 1 < n && isAl(buf[i + 1])) throw new ParseError();
      toks.push({ t: "anon", s: "_" }); i++; continue;
    }
    if (c === 40 || c === 41 || c === 44 || c === 46 || c === 61) {
      toks.push({ t: String.fromCharCode(c), s: String.fromCharCode(c) }); i++; continue;
    }
    if (c === 34) {
      let j = i + 1;
      let str = "";
      for (;;) {
        if (j >= n || buf[j] === 10) throw new ParseError();
        const d = buf[j];
        if (d === 34) { j++; break; }
        if (d === 92) {
          if (j + 1 < n && (buf[j + 1] === 34 || buf[j + 1] === 92)) { str += String.fromCharCode(buf[j + 1]); j += 2; continue; }
          throw new ParseError();
        }
        str += String.fromCharCode(d); j++;
      }
      toks.push({ t: "string", s: str });
      i = j; continue;
    }
    if (c === 60) {
      if (buf[i + 1] === 61) { toks.push({ t: "<=", s: "<=" }); i += 2; }
      else { toks.push({ t: "<", s: "<" }); i++; }
      continue;
    }
    if (c === 58 && buf[i + 1] === 45) { toks.push({ t: ":-", s: ":-" }); i += 2; continue; }
    if (c === 63 && buf[i + 1] === 45) { toks.push({ t: "?-", s: "?-" }); i += 2; continue; }
    if (c === 33 && buf[i + 1] === 61) { toks.push({ t: "!=", s: "!=" }); i += 2; continue; }
    throw new ParseError();
  }
  toks.push({ t: "eof", s: "" });
  return toks;
}

type Term = { k: "c"; name: string; kind: number } | { k: "v"; name: string } | { k: "a" };
type Atom = { pred: string; args: Term[] };
type Lit =
  | { k: "pos"; atom: Atom }
  | { k: "neg"; atom: Atom }
  | { k: "eq"; l: Term; r: Term }
  | { k: "ne"; l: Term; r: Term }
  | { k: "lt"; l: Term; r: Term }
  | { k: "le"; l: Term; r: Term };
type Clause =
  | { k: "fact"; atom: Atom }
  | { k: "rule"; head: Atom; body: Lit[] }
  | { k: "query"; atom: Atom; count: boolean };

function parse(toks: Tok[]): Clause[] {
  let p = 0;
  const peek = () => toks[p];
  const expect = (t: string) => { if (toks[p].t !== t) throw new ParseError(); return toks[p++]; };
  const term = (): Term => {
    const x = toks[p];
    if (x.t === "lower") { p++; return { k: "c", name: x.s, kind: 1 }; }
    if (x.t === "string") { p++; return { k: "c", name: x.s, kind: 2 }; }
    if (x.t === "int") { p++; return { k: "c", name: BigInt(x.s).toString(), kind: 0 }; }
    if (x.t === "upper") { p++; return { k: "v", name: x.s }; }
    if (x.t === "anon") { p++; return { k: "a" }; }
    throw new ParseError();
  };
  const atom = (): Atom => {
    const pred = expect("lower").s;
    const args: Term[] = [];
    if (peek().t === "(") {
      p++;
      args.push(term());
      while (peek().t === ",") { p++; args.push(term()); }
      expect(")");
    }
    return { pred, args };
  };
  const lit = (): Lit => {
    const x = peek();
    if (x.t === "not") { p++; return { k: "neg", atom: atom() }; }
    if (x.t === "lower" && !["=", "!=", "<", "<="].includes(toks[p + 1].t)) return { k: "pos", atom: atom() };
    const l = term();
    const op = peek();
    if (!["=", "!=", "<", "<="].includes(op.t)) throw new ParseError();
    p++;
    const r = term();
    return { k: op.t === "=" ? "eq" : op.t === "!=" ? "ne" : op.t === "<" ? "lt" : "le", l, r };
  };
  const out: Clause[] = [];
  while (peek().t !== "eof") {
    if (peek().t === "?-") {
      p++;
      let count = false;
      if (peek().t === "count") { p++; count = true; }
      const a = atom(); expect("."); out.push({ k: "query", atom: a, count });
    } else {
      const head = atom();
      if (peek().t === ".") { p++; out.push({ k: "fact", atom: head }); }
      else {
        expect(":-");
        const body = [lit()];
        while (peek().t === ",") { p++; body.push(lit()); }
        expect(".");
        out.push({ k: "rule", head, body });
      }
    }
  }
  return out;
}

// ---- values
const idOf = new Map<string, number>();
const vals: { kind: number; name: string }[] = [];
function intern(kind: number, name: string): number {
  const key = kind + name;
  let id = idOf.get(key);
  if (id === undefined) { id = vals.length; vals.push({ kind, name }); idOf.set(key, id); }
  return id;
}
function cmpVal(a: number, b: number): number {
  if (a === b) return 0;
  const x = vals[a], y = vals[b];
  if (x.kind !== y.kind) return x.kind < y.kind ? -1 : 1;
  if (x.kind === 0) { const u = BigInt(x.name), v = BigInt(y.name); return u < v ? -1 : u > v ? 1 : 0; }
  return x.name < y.name ? -1 : x.name > y.name ? 1 : 0;
}

class Relation {
  tuples: number[][] = [];
  set = new Set<string>();
  indices = new Map<string, Map<string, number[][]>>();
  add(t: number[]): boolean {
    const k = t.join(",");
    if (this.set.has(k)) return false;
    this.set.add(k);
    this.tuples.push(t);
    for (const [mk, idx] of this.indices) {
      const pos = mk === "" ? [] : mk.split(",").map(Number);
      const key = pos.map((q) => t[q]).join(",");
      const l = idx.get(key);
      if (l) l.push(t); else idx.set(key, [t]);
    }
    return true;
  }
  lookup(pos: number[], mk: string, key: string): number[][] {
    if (pos.length === 0) return this.tuples;
    let idx = this.indices.get(mk);
    if (!idx) {
      idx = new Map();
      for (const t of this.tuples) {
        const k = pos.map((q) => t[q]).join(",");
        const l = idx.get(k);
        if (l) l.push(t); else idx.set(k, [t]);
      }
      this.indices.set(mk, idx);
    }
    return idx.get(key) ?? [];
  }
}

function main() {
  const input = fs.readFileSync(0);
  let clauses: Clause[];
  try { clauses = parse(lex(input)); }
  catch (e) { if (e instanceof ParseError) { console.log("error: parse"); process.exit(1); } throw e; }

  const fail = (c: string): never => { process.stdout.write("error: " + c + "\n"); process.exit(1); };

  // arity
  const arity = new Map<string, number>();
  const allAtoms: Atom[] = [];
  for (const c of clauses) {
    if (c.k === "rule") { allAtoms.push(c.head); for (const l of c.body) if (l.k === "pos" || l.k === "neg") allAtoms.push(l.atom); }
    else allAtoms.push(c.atom);
  }
  for (const a of allAtoms) {
    const o = arity.get(a.pred);
    if (o === undefined) arity.set(a.pred, a.args.length);
    else if (o !== a.args.length) fail("arity");
  }

  // undefined
  {
    const defined = new Set<string>();
    for (const c of clauses) {
      if (c.k === "fact") defined.add(c.atom.pred);
      else if (c.k === "rule") defined.add(c.head.pred);
    }
    for (const c of clauses) {
      if (c.k === "query") { if (!defined.has(c.atom.pred)) fail("undefined"); }
      else if (c.k === "rule") for (const l of c.body) if ((l.k === "pos" || l.k === "neg") && !defined.has(l.atom.pred)) fail("undefined");
    }
  }

  // safety
  let unsafe = false;
  for (const c of clauses) {
    if (c.k === "fact") { if (c.atom.args.some((t) => t.k !== "c")) unsafe = true; }
    else if (c.k === "rule") {
      if (c.head.args.some((t) => t.k === "a")) unsafe = true;
      const posVars = new Set<string>();
      for (const l of c.body) if (l.k === "pos") for (const t of l.atom.args) if (t.k === "v") posVars.add(t.name);
      const need = (ts: Term[]) => { for (const t of ts) if (t.k === "v" && !posVars.has(t.name)) unsafe = true; };
      need(c.head.args);
      for (const l of c.body) {
        if (l.k === "neg") need(l.atom.args);
        else if (l.k === "eq" || l.k === "ne" || l.k === "lt" || l.k === "le") {
          if (l.l.k === "a" || l.r.k === "a") unsafe = true;
          need([l.l, l.r]);
        }
      }
    }
  }
  if (unsafe) fail("unsafe");

  // stratification
  const preds = [...arity.keys()];
  const pidx = new Map<string, number>();
  preds.forEach((p, i) => pidx.set(p, i));
  const np = preds.length;
  const adj: number[][] = preds.map(() => []);
  const edges: { h: number; q: number; neg: boolean }[] = [];
  for (const c of clauses) if (c.k === "rule") {
    const h = pidx.get(c.head.pred)!;
    for (const l of c.body) if (l.k === "pos" || l.k === "neg") {
      const q = pidx.get(l.atom.pred)!;
      edges.push({ h, q, neg: l.k === "neg" });
      adj[h].push(q);
    }
  }
  const reach: boolean[][] = [];
  for (let s = 0; s < np; s++) {
    const seen = new Array<boolean>(np).fill(false);
    seen[s] = true;
    const st = [s];
    while (st.length) { const u = st.pop()!; for (const v of adj[u]) if (!seen[v]) { seen[v] = true; st.push(v); } }
    reach.push(seen);
  }
  for (const e of edges) if (e.neg && reach[e.q][e.h]) fail("unstratifiable");
  const strat = new Array<number>(np).fill(0);
  for (let ch = true; ch;) {
    ch = false;
    for (const e of edges) {
      const need = strat[e.q] + (e.neg ? 1 : 0);
      if (strat[e.h] < need) { strat[e.h] = need; ch = true; }
    }
  }

  // evaluation
  const rels: Relation[] = preds.map(() => new Relation());
  for (const c of clauses) if (c.k === "fact") {
    rels[pidx.get(c.atom.pred)!].add(c.atom.args.map((t) => intern((t as any).kind, (t as any).name)));
  }

  type CT = { c: number } | { v: number } | { a: true };
  type CAtom = { p: number; args: CT[] };
  type CRule = {
    head: CAtom; pos: CAtom[]; neg: CAtom[]; cmp: { l: CT; r: CT; op: string }[]; nvars: number;
  };
  const rules: CRule[] = [];
  for (const c of clauses) if (c.k === "rule") {
    const vm = new Map<string, number>();
    const ct = (t: Term): CT => {
      if (t.k === "c") return { c: intern(t.kind, t.name) };
      if (t.k === "a") return { a: true };
      let i = vm.get(t.name);
      if (i === undefined) { i = vm.size; vm.set(t.name, i); }
      return { v: i };
    };
    const ca = (a: Atom): CAtom => ({ p: pidx.get(a.pred)!, args: a.args.map(ct) });
    const r: CRule = { head: ca(c.head), pos: [], neg: [], cmp: [], nvars: 0 };
    for (const l of c.body) {
      if (l.k === "pos") r.pos.push(ca(l.atom));
      else if (l.k === "neg") r.neg.push(ca(l.atom));
      else r.cmp.push({ l: ct(l.l), r: ct(l.r), op: l.k });
    }
    r.nvars = vm.size;
    rules.push(r);
  }

  // run a rule: srcs[i] gives the relation for positive atom i; order = plan
  const runRule = (r: CRule, srcs: Relation[], first: number, emit: (t: number[]) => void) => {
    const env = new Array<number>(r.nvars).fill(-1);
    const bound = new Set<number>();
    const order: number[] = [];
    const left = r.pos.map((_, i) => i);
    const takeAtom = (i: number) => {
      order.push(i);
      left.splice(left.indexOf(i), 1);
      for (const t of r.pos[i].args) if ("v" in t) bound.add(t.v);
    };
    if (first >= 0) takeAtom(first);
    while (left.length) {
      let best = left[0], bs = -1;
      for (const i of left) {
        let s = 0;
        for (const t of r.pos[i].args) if ("c" in t || ("v" in t && bound.has(t.v))) s++;
        if (s > bs) { bs = s; best = i; }
      }
      takeAtom(best);
    }
    // precompute steps
    const bnd = new Set<number>();
    const steps = order.map((i) => {
      const a = r.pos[i];
      const pos: number[] = [];
      a.args.forEach((t, j) => { if ("c" in t || ("v" in t && bnd.has(t.v))) pos.push(j); });
      for (const t of a.args) if ("v" in t) bnd.add(t.v);
      return { a, pos, mk: pos.join(","), rel: srcs[i] };
    });
    const val = (t: CT): number => ("c" in t ? t.c : env[(t as { v: number }).v]);
    const finish = () => {
      for (const cm of r.cmp) {
        const a = val(cm.l), b = val(cm.r);
        const ok = cm.op === "eq" ? a === b : cm.op === "ne" ? a !== b : cm.op === "lt" ? cmpVal(a, b) < 0 : cmpVal(a, b) <= 0;
        if (!ok) return;
      }
      for (const na of r.neg) {
        const pos: number[] = [];
        const key: number[] = [];
        na.args.forEach((t, j) => { if (!("a" in t)) { pos.push(j); key.push(val(t)); } });
        const rel = rels[na.p];
        if (pos.length === 0) { if (rel.tuples.length > 0) return; }
        else if (rel.lookup(pos, pos.join(","), key.join(",")).length > 0) return;
      }
      emit(r.head.args.map(val));
    };
    const go = (d: number) => {
      if (d === steps.length) { finish(); return; }
      const st = steps[d];
      const key = st.pos.map((j) => val(st.a.args[j])).join(",");
      const cands = st.rel.lookup(st.pos, st.mk, key);
      const n = cands.length;
      for (let ci = 0; ci < n; ci++) {
        const t = cands[ci];
        const assigned: number[] = [];
        let ok = true;
        for (let j = 0; j < st.a.args.length; j++) {
          const a = st.a.args[j];
          if ("v" in a) {
            if (env[a.v] === -1) { env[a.v] = t[j]; assigned.push(a.v); }
            else if (env[a.v] !== t[j]) { ok = false; break; }
          }
        }
        if (ok) go(d + 1);
        for (const v of assigned) env[v] = -1;
      }
    };
    go(0);
  };

  const maxS = Math.max(0, ...strat);
  for (let s = 0; s <= maxS; s++) {
    const rs = rules.filter((r) => strat[r.head.p] === s);
    if (!rs.length) continue;
    let delta = new Map<number, Relation>();
    const pending: [number, number[]][] = [];
    for (const r of rs) runRule(r, r.pos.map((a) => rels[a.p]), -1, (t) => pending.push([r.head.p, t]));
    for (;;) {
      const nd = new Map<number, Relation>();
      for (const [p, t] of pending) {
        if (rels[p].add(t)) {
          let d = nd.get(p);
          if (!d) { d = new Relation(); nd.set(p, d); }
          d.add(t);
        }
      }
      pending.length = 0;
      if (nd.size === 0) break;
      delta = nd;
      for (const r of rs) {
        for (let i = 0; i < r.pos.length; i++) {
          const p = r.pos[i].p;
          if (strat[p] !== s) continue;
          const d = delta.get(p);
          if (!d) continue;
          const srcs = r.pos.map((a, j) => (j === i ? d : rels[a.p]));
          runRule(r, srcs, i, (t) => pending.push([r.head.p, t]));
        }
      }
    }
  }

  // queries
  const out: string[] = [];
  const esc = (x: string) => '"' + x.replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';
  const show = (id: number) => (vals[id].kind === 2 ? esc(vals[id].name) : vals[id].name);
  for (const c of clauses) if (c.k === "query") {
    const a = c.atom;
    const targ = (t: Term) => (t.k === "c" ? (t.kind === 2 ? esc(t.name) : t.name) : t.k === "v" ? t.name : "_");
    out.push("?- " + (c.count ? "count " : "") + a.pred + (a.args.length ? "(" + a.args.map(targ).join(", ") + ")" : "") + ".");
    const vars: string[] = [];
    for (const t of a.args) if (t.k === "v" && !vars.includes(t.name)) vars.push(t.name);
    const rel = rels[pidx.get(a.pred)!];
    const cts = a.args.map((t) => (t.k === "c" ? intern(t.kind, t.name) : -1));
    const res: number[][] = [];
    const seen = new Set<string>();
    let any = false;
    for (const t of rel.tuples) {
      const env = new Map<string, number>();
      let ok = true;
      for (let j = 0; j < a.args.length && ok; j++) {
        const q = a.args[j];
        if (q.k === "c") { if (t[j] !== cts[j]) ok = false; }
        else if (q.k === "v") {
          const o = env.get(q.name);
          if (o === undefined) env.set(q.name, t[j]); else if (o !== t[j]) ok = false;
        }
      }
      if (!ok) continue;
      any = true;
      const tup = vars.map((v) => env.get(v)!);
      const k = tup.join(",");
      if (!seen.has(k)) { seen.add(k); res.push(tup); }
    }
    if (c.count) out.push("count = " + (vars.length === 0 ? (any ? 1 : 0) : res.length));
    else if (vars.length === 0) out.push(any ? "yes" : "no");
    else if (res.length === 0) out.push("no");
    else {
      res.sort((x, y) => { for (let i = 0; i < x.length; i++) { const c2 = cmpVal(x[i], y[i]); if (c2) return c2; } return 0; });
      for (const tup of res) out.push(vars.map((v, i) => v + " = " + show(tup[i])).join(", "));
    }
  }
  if (out.length) process.stdout.write(out.join("\n") + "\n");
}
main();
