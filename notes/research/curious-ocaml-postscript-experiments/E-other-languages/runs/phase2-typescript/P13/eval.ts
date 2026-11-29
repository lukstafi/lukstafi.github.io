import { compareValues } from "./output";
import { Atom, ComputeModel, Literal, Model, Term, Tuple, Value } from "./types";

const vkey = (v: Value): string =>
  v.k === "int" ? "i" + v.n.toString() : (v.k === "id" ? "s" : "t") + v.s;
const tkey = (t: Tuple): string => t.map(vkey).join(",");
const veq = (a: Value, b: Value): boolean => vkey(a) === vkey(b);

interface Rel { rows: Tuple[]; keys: Set<string> }

export const computeModel: ComputeModel = (prog, strata) => {
  const rels = new Map<string, Rel>();
  const rel = (p: string): Rel => {
    let r = rels.get(p);
    if (!r) { r = { rows: [], keys: new Set() }; rels.set(p, r); }
    return r;
  };
  const add = (p: string, t: Tuple): boolean => {
    const r = rel(p), k = tkey(t);
    if (r.keys.has(k)) return false;
    r.keys.add(k); r.rows.push(t);
    return true;
  };
  for (const c of prog)
    if (c.k === "fact") add(c.atom.pred, c.atom.args.map((t) => (t as { v: Value }).v));

  const rules = prog.flatMap((c) => (c.k === "rule" ? [c] : []));
  let maxS = 0;
  for (const s of strata.values()) maxS = Math.max(maxS, s);

  type Env = Map<string, Value>;
  const matchAtom = (a: Atom, row: Tuple, env: Env): string[] | null => {
    const bound: string[] = [];
    for (let i = 0; i < a.args.length; i++) {
      const t = a.args[i];
      if (t.k === "const") {
        if (!veq(t.v, row[i])) { for (const b of bound) env.delete(b); return null; }
      } else if (t.k === "var") {
        const o = env.get(t.name);
        if (o === undefined) { env.set(t.name, row[i]); bound.push(t.name); }
        else if (!veq(o, row[i])) { for (const b of bound) env.delete(b); return null; }
      }
    }
    return bound;
  };
  const val = (t: Term, env: Env): Value =>
    t.k === "const" ? t.v : env.get((t as { name: string }).name)!;
  const negHolds = (a: Atom, env: Env): boolean => {
    for (const row of rel(a.pred).rows) {
      const b = matchAtom(a, row, env);
      if (b) { for (const x of b) env.delete(x); return false; }
    }
    return true;
  };

  for (let s = 0; s <= maxS; s++) {
    const srules = rules.filter((r) => strata.get(r.head.pred) === s);
    if (srules.length === 0) continue;
    // delta per predicate of this stratum
    let delta = new Map<string, Tuple[]>();
    const run = (r: (typeof srules)[number], deltaIdx: number, out: Map<string, Tuple[]>) => {
      const pos: { a: Atom; i: number }[] = [];
      const rest: Literal[] = [];
      r.body.forEach((l, i) => { if (l.k === "pos") pos.push({ a: l.atom, i }); else rest.push(l); });
      const env: Env = new Map();
      const finish = () => {
        for (const l of rest) {
          if (l.k === "neg") { if (!negHolds(l.atom, env)) return; }
          else if (l.k === "cmp") {
            const a = val(l.l, env), b = val(l.r, env);
            const ok =
              l.op === "=" ? veq(a, b)
              : l.op === "!=" ? !veq(a, b)
              : l.op === "<" ? compareValues(a, b) < 0
              : compareValues(a, b) <= 0;
            if (!ok) return;
          }
        }
        const t = r.head.args.map((x) => val(x, env));
        if (add(r.head.pred, t)) {
          let o = out.get(r.head.pred);
          if (!o) out.set(r.head.pred, (o = []));
          o.push(t);
        }
      };
      const go = (k: number) => {
        if (k === pos.length) return finish();
        const { a, i } = pos[k];
        const rows = i === deltaIdx ? (delta.get(a.pred) ?? []) : rel(a.pred).rows.slice();
        for (const row of rows) {
          const b = matchAtom(a, row, env);
          if (b) { go(k + 1); for (const x of b) env.delete(x); }
        }
      };
      go(0);
    };
    let out = new Map<string, Tuple[]>();
    for (const r of srules) run(r, -1, out);
    delta = out;
    while (delta.size > 0) {
      out = new Map();
      for (const r of srules)
        r.body.forEach((l, i) => {
          if (l.k === "pos" && strata.get(l.atom.pred) === s && delta.has(l.atom.pred))
            run(r, i, out);
        });
      delta = out;
    }
  }
  const m: Model = new Map();
  for (const [p, r] of rels) m.set(p, r.rows);
  return m;
};
