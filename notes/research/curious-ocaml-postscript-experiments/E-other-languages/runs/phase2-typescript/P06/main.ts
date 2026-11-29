import * as fs from "node:fs";

type Tok = { k: string; v: string };
class ParseError extends Error {}
class StaticError extends Error {}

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
      toks.push({ k: isU(c) ? "UPPER" : w === "not" ? "not" : w === "count" ? "count" : "LOWER", v: w });
      i = j; continue;
    }
    if (c === "_") {
      const d = src[i + 1];
      if (d !== undefined && (isL(d) || isU(d) || isD(d) || d === "_")) throw new ParseError();
      toks.push({ k: "ANON", v: "_" }); i++; continue;
    }
    if (isD(c)) {
      let j = i + 1;
      while (j < n && isD(src[j])) j++;
      if (j - i > 18) throw new ParseError();
      toks.push({ k: "INT", v: src.slice(i, j) });
      i = j; continue;
    }
    if (c === ":" && src[i + 1] === "-") { toks.push({ k: ":-", v: ":-" }); i += 2; continue; }
    if (c === "?" && src[i + 1] === "-") { toks.push({ k: "?-", v: "?-" }); i += 2; continue; }
    if (c === "!" && src[i + 1] === "=") { toks.push({ k: "!=", v: "!=" }); i += 2; continue; }
    if (c === '"') {
      let j = i + 1;
      let out = "";
      for (;;) {
        if (j >= n) throw new ParseError();
        const d = src[j];
        if (d === "\n") throw new ParseError();
        if (d === '"') { j++; break; }
        if (d === "\\") {
          const e = src[j + 1];
          if (e === '"' || e === "\\") { out += e; j += 2; continue; }
          throw new ParseError();
        }
        out += d; j++;
      }
      toks.push({ k: "STRING", v: out }); i = j; continue;
    }
    if (c === "<") {
      if (src[i + 1] === "=") { toks.push({ k: "<=", v: "<=" }); i += 2; }
      else { toks.push({ k: "<", v: "<" }); i++; }
      continue;
    }
    if (c === "(" || c === ")" || c === "," || c === "." || c === "=") { toks.push({ k: c, v: c }); i++; continue; }
    throw new ParseError();
  }
  return toks;
}

// Terms: {t:'c', key, text} constant; {t:'v', name}; {t:'a'}
type Term = { t: "c"; key: string; text: string } | { t: "v"; name: string } | { t: "a" };
type Atom = { pred: string; args: Term[] };
type Lit =
  | { kind: "pos"; atom: Atom }
  | { kind: "neg"; atom: Atom }
  | { kind: "eq" | "ne" | "lt" | "le"; a: Term; b: Term };
type Query = { atom: Atom; count: boolean };
type Rule = { head: Atom; body: Lit[] };

function intKey(s: string): string { return "i" + BigInt(s).toString(); }
function keyText(k: string): string {
  if (k[0] === "t") return '"' + k.slice(1).replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';
  return k.slice(1);
}

function parse(toks: Tok[]) {
  let p = 0;
  const facts: Atom[] = [], rules: Rule[] = [], queries: Query[] = [];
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
    if (t.k === "LOWER") return { t: "c", key: "s" + t.v, text: t.v };
    if (t.k === "INT") { const key = intKey(t.v); return { t: "c", key, text: keyText(key) }; }
    if (t.k === "UPPER") return { t: "v", name: t.v };
    if (t.k === "ANON") return { t: "a" };
    if (t.k === "STRING") { const key = "t" + t.v; return { t: "c", key, text: keyText(key) }; }
    throw new ParseError();
  };
  const atom = (): Atom => {
    const name = expect("LOWER").v;
    const args: Term[] = [];
    if (peek() && peek().k === "(") {
      p++;
      args.push(term());
      while (peek() && peek().k === ",") { p++; args.push(term()); }
      expect(")");
    }
    return { pred: name, args };
  };
  const literal = (): Lit => {
    const t = peek();
    if (!t) throw new ParseError();
    if (t.k === "not") { p++; return { kind: "neg", atom: atom() }; }
    if (t.k === "LOWER" && peek(1) && (peek(1).k === "=" || peek(1).k === "!=" || peek(1).k === "<" || peek(1).k === "<=")) {
      // comparison
    } else if (t.k === "LOWER") {
      return { kind: "pos", atom: atom() };
    }
    const a = term();
    const o = toks[p];
    if (!o || (o.k !== "=" && o.k !== "!=" && o.k !== "<" && o.k !== "<=")) throw new ParseError();
    p++;
    const b = term();
    return { kind: o.k === "=" ? "eq" : o.k === "!=" ? "ne" : o.k === "<" ? "lt" : "le", a, b };
  };
  while (p < toks.length) {
    if (peek().k === "?-") {
      p++;
      let cnt = false;
      if (peek() && peek().k === "count") { p++; cnt = true; }
      queries.push({ atom: atom(), count: cnt }); expect(".");
      continue;
    }
    const h = atom();
    const t = peek();
    if (!t) throw new ParseError();
    if (t.k === ".") { p++; facts.push(h); continue; }
    expect(":-");
    const body: Lit[] = [literal()];
    while (peek() && peek().k === ",") { p++; body.push(literal()); }
    expect(".");
    rules.push({ head: h, body });
  }
  return { facts, rules, queries };
}

function main(): void {
  const src = fs.readFileSync(0).toString("latin1");
  let prog;
  try {
    prog = parse(lex(src));
  } catch (e) {
    if (e instanceof ParseError) { fail("parse"); return; }
    throw e;
  }
  const { facts, rules, queries } = prog;
  // arity
  const arity = new Map<string, number>();
  let arityErr = false;
  const chk = (a: Atom) => {
    const x = arity.get(a.pred);
    if (x === undefined) arity.set(a.pred, a.args.length);
    else if (x !== a.args.length) arityErr = true;
  };
  for (const f of facts) chk(f);
  for (const r of rules) { chk(r.head); for (const l of r.body) if (l.kind === "pos" || l.kind === "neg") chk(l.atom); }
  for (const q of queries) chk(q.atom);
  if (arityErr) { fail("arity"); return; }
  // undefined
  {
    const def = new Set<string>();
    for (const f of facts) def.add(f.pred);
    for (const r of rules) def.add(r.head.pred);
    let und = false;
    for (const r of rules) for (const l of r.body) if ((l.kind === "pos" || l.kind === "neg") && !def.has(l.atom.pred)) und = true;
    for (const q of queries) if (!def.has(q.atom.pred)) und = true;
    if (und) { fail("undefined"); return; }
  }
  // safety
  let unsafe = false;
  for (const f of facts) if (f.args.some((t) => t.t !== "c")) unsafe = true;
  for (const r of rules) {
    if (r.head.args.some((t) => t.t === "a")) unsafe = true;
    const pos = new Set<string>();
    for (const l of r.body) if (l.kind === "pos") for (const t of l.atom.args) if (t.t === "v") pos.add(t.name);
    const need = (t: Term) => { if (t.t === "v" && !pos.has(t.name)) unsafe = true; };
    for (const t of r.head.args) need(t);
    for (const l of r.body) {
      if (l.kind === "neg") l.atom.args.forEach(need);
      else if (l.kind !== "pos") {
        if (l.a.t === "a" || l.b.t === "a") unsafe = true;
        need(l.a); need(l.b);
      }
    }
  }
  if (unsafe) { fail("unsafe"); return; }
  // stratification
  const preds = new Set<string>(arity.keys());
  const edges = new Map<string, string[]>();
  const negEdges: [string, string][] = [];
  for (const r of rules) {
    for (const l of r.body) {
      if (l.kind !== "pos" && l.kind !== "neg") continue;
      let e = edges.get(r.head.pred);
      if (!e) { e = []; edges.set(r.head.pred, e); }
      e.push(l.atom.pred);
      if (l.kind === "neg") negEdges.push([r.head.pred, l.atom.pred]);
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
  for (const [h, q] of negEdges) if (reach(q, h)) { fail("unstratifiable"); return; }
  const strat = new Map<string, number>();
  for (const p of preds) strat.set(p, 0);
  let changed = true;
  while (changed) {
    changed = false;
    for (const r of rules) {
      for (const l of r.body) {
        if (l.kind !== "pos" && l.kind !== "neg") continue;
        const need = strat.get(l.atom.pred)! + (l.kind === "neg" ? 1 : 0);
        if (strat.get(r.head.pred)! < need) { strat.set(r.head.pred, need); changed = true; }
      }
    }
  }

  const cmp = (a: string, b: string): number => {
    const ai = a[0] === "i", bi = b[0] === "i";
    if (ai && bi) { const x = BigInt(a.slice(1)), y = BigInt(b.slice(1)); return x < y ? -1 : x > y ? 1 : 0; }
    if (ai) return -1;
    if (bi) return 1;
    if (a[0] !== b[0]) return a[0] === "s" ? -1 : 1;
    return a < b ? -1 : a > b ? 1 : 0;
  };
  // storage
  type Store = { rows: string[][]; set: Set<string>; idx: Map<string, string[][]>[] };
  const stores = new Map<string, Store>();
  const getStore = (p: string): Store => {
    let s = stores.get(p);
    if (!s) {
      const a = arity.get(p) ?? 0;
      s = { rows: [], set: new Set(), idx: Array.from({ length: a }, () => new Map()) };
      stores.set(p, s);
    }
    return s;
  };
  const add = (p: string, row: string[]): boolean => {
    const s = getStore(p);
    const k = row.join("\u0000");
    if (s.set.has(k)) return false;
    s.set.add(k);
    s.rows.push(row);
    for (let c = 0; c < row.length; c++) {
      let l = s.idx[c].get(row[c]);
      if (!l) { l = []; s.idx[c].set(row[c], l); }
      l.push(row);
    }
    return true;
  };
  for (const f of facts) add(f.pred, f.args.map((t) => (t as { key: string }).key));

  // compile rules
  type CT = { c: string } | { v: number } | { a: true };
  type CL = { kind: "pos" | "neg"; pred: string; args: CT[] } | { kind: "eq" | "ne" | "lt" | "le"; a: CT; b: CT };
  type CR = { head: string; hargs: CT[]; pos: CL[]; rest: CL[]; nv: number; stratum: number };
  const compiled: CR[] = [];
  for (const r of rules) {
    const vars = new Map<string, number>();
    const ct = (t: Term): CT => {
      if (t.t === "c") return { c: t.key };
      if (t.t === "a") return { a: true };
      let i = vars.get(t.name);
      if (i === undefined) { i = vars.size; vars.set(t.name, i); }
      return { v: i };
    };
    const hargs = r.head.args.map(ct);
    const pos: CL[] = [], rest: CL[] = [];
    for (const l of r.body) {
      if (l.kind === "pos") pos.push({ kind: "pos", pred: l.atom.pred, args: l.atom.args.map(ct) });
      else if (l.kind === "neg") rest.push({ kind: "neg", pred: l.atom.pred, args: l.atom.args.map(ct) });
      else rest.push({ kind: l.kind, a: ct(l.a), b: ct(l.b) });
    }
    compiled.push({ head: r.head.pred, hargs, pos, rest, nv: vars.size, stratum: strat.get(r.head.pred)! });
  }
  let maxS = 0;
  for (const v of strat.values()) if (v > maxS) maxS = v;

  const evalRule = (r: CR, deltaIdx: number, delta: Map<string, string[][]>, out: string[][]): void => {
    const env: (string | undefined)[] = new Array(r.nv).fill(undefined);
    const val = (t: CT): string => ("c" in t ? t.c : env[(t as { v: number }).v]!);
    const finish = (): void => {
      for (const l of r.rest) {
        if (l.kind === "eq") { if (val(l.a) !== val(l.b)) return; }
        else if (l.kind === "ne") { if (val(l.a) === val(l.b)) return; }
        else if (l.kind === "lt") { if (!(cmp(val(l.a), val(l.b)) < 0)) return; }
        else if (l.kind === "le") { if (!(cmp(val(l.a), val(l.b)) <= 0)) return; }
        else {
          const nl = l as { pred: string; args: CT[] };
          const s = stores.get(nl.pred);
          if (s) {
            const hit = s.rows.some((row) => {
              for (let i = 0; i < nl.args.length; i++) {
                const t = nl.args[i];
                if ("a" in t) continue;
                if (row[i] !== val(t)) return false;
              }
              return true;
            });
            if (hit) return;
          }
        }
      }
      out.push(r.hargs.map(val));
    };
    const go = (i: number): void => {
      if (i === r.pos.length) { finish(); return; }
      const l = r.pos[i] as { pred: string; args: CT[] };
      let cands: string[][] | undefined;
      if (i === deltaIdx) cands = delta.get(l.pred);
      else {
        const s = stores.get(l.pred);
        if (s) {
          let best: string[][] | undefined;
          for (let c = 0; c < l.args.length; c++) {
            const t = l.args[c];
            if ("a" in t) continue;
            const v = "c" in t ? t.c : env[t.v];
            if (v === undefined) continue;
            const lst = s.idx[c].get(v) ?? [];
            if (!best || lst.length < best.length) best = lst;
          }
          cands = best ?? s.rows;
        }
      }
      if (!cands) return;
      const n = cands.length; // snapshot length (rows may not grow during eval anyway)
      for (let k = 0; k < n; k++) {
        const row = cands[k];
        const bound: number[] = [];
        let ok = true;
        for (let c = 0; c < l.args.length; c++) {
          const t = l.args[c];
          if ("a" in t) continue;
          if ("c" in t) { if (row[c] !== t.c) { ok = false; break; } }
          else {
            const cur = env[t.v];
            if (cur === undefined) { env[t.v] = row[c]; bound.push(t.v); }
            else if (cur !== row[c]) { ok = false; break; }
          }
        }
        if (ok) go(i + 1);
        for (const b of bound) env[b] = undefined;
      }
    };
    go(0);
  };

  for (let s = 0; s <= maxS; s++) {
    const rs = compiled.filter((r) => r.stratum === s);
    if (!rs.length) continue;
    let delta = new Map<string, string[][]>();
    const out: string[][] = [];
    const heads: string[] = [];
    const flush = (): void => {
      const nd = new Map<string, string[][]>();
      for (let i = 0; i < out.length; i++) {
        if (add(heads[i], out[i])) {
          let l = nd.get(heads[i]);
          if (!l) { l = []; nd.set(heads[i], l); }
          l.push(out[i]);
        }
      }
      out.length = 0; heads.length = 0;
      delta = nd;
    };
    const run = (r: CR, di: number): void => {
      const before = out.length;
      evalRule(r, di, delta, out);
      for (let i = before; i < out.length; i++) heads.push(r.head);
    };
    for (const r of rs) run(r, -1);
    flush();
    while (delta.size) {
      for (const r of rs) {
        for (let i = 0; i < r.pos.length; i++) {
          const p = (r.pos[i] as { pred: string }).pred;
          if (strat.get(p) === s && delta.has(p)) run(r, i);
        }
      }
      flush();
    }
  }

  // queries
  const lines: string[] = [];
  for (const qq of queries) {
    const q = qq.atom;
    const txt = (t: Term) => (t.t === "c" ? t.text : t.t === "v" ? t.name : "_");
    lines.push("?- " + (qq.count ? "count " : "") + q.pred + (q.args.length ? "(" + q.args.map(txt).join(", ") + ")" : "") + ".");
    const names: string[] = [];
    for (const t of q.args) if (t.t === "v" && !names.includes(t.name)) names.push(t.name);
    const s = stores.get(q.pred);
    const tuples = new Map<string, string[]>();
    if (s) {
      for (const row of s.rows) {
        const th = new Map<string, string>();
        let ok = true;
        for (let i = 0; i < q.args.length && ok; i++) {
          const t = q.args[i];
          if (t.t === "a") continue;
          if (t.t === "c") { if (row[i] !== t.key) ok = false; }
          else {
            const cur = th.get(t.name);
            if (cur === undefined) th.set(t.name, row[i]);
            else if (cur !== row[i]) ok = false;
          }
        }
        if (!ok) continue;
        const tup = names.map((n) => th.get(n)!);
        tuples.set(tup.join("\u0000"), tup);
      }
    }
    if (qq.count) { lines.push("count = " + (names.length === 0 ? (tuples.size ? 1 : 0) : tuples.size)); continue; }
    if (tuples.size === 0) { lines.push("no"); continue; }
    if (names.length === 0) { lines.push("yes"); continue; }
    const all = [...tuples.values()].sort((x, y) => {
      for (let i = 0; i < x.length; i++) { const c = cmp(x[i], y[i]); if (c) return c; }
      return 0;
    });
    for (const tup of all) lines.push(names.map((n, i) => n + " = " + keyText(tup[i])).join(", "));
  }
  if (lines.length) fs.writeSync(1, lines.join("\n") + "\n");
}

function fail(cat: string): void {
  fs.writeSync(1, "error: " + cat + "\n");
  process.exitCode = 1;
}

main();
