import { Atom, EvalFn, Literal, Model, Rule, Term, Tuple, Value } from "./types";
import { compareValues, tupleKey, valueKey } from "./values";

type Env = Map<string, Value>;

export const evaluate: EvalFn = (p, strata) => {
  const model: Model = new Map();
  const rel = (pred: string) => { let r = model.get(pred); if (!r) model.set(pred, (r = new Map())); return r; };
  const add = (pred: string, t: Tuple, into?: Map<string, Tuple>): boolean => {
    const k = tupleKey(t);
    const r = rel(pred);
    if (r.has(k)) return false;
    r.set(k, t);
    into?.set(k, t);
    return true;
  };
  const rules: Rule[] = [];
  for (const c of p.clauses) {
    if (c.body.length === 0) add(c.head.pred, c.head.args.map((t) => (t as { kind: "const"; v: Value }).v));
    else rules.push(c);
  }
  const val = (t: Term, env: Env): Value | undefined =>
    t.kind === "const" ? t.v : t.kind === "var" ? env.get(t.name) : undefined;
  const eq = (a: Value, b: Value) => valueKey(a) === valueKey(b);

  // Try to extend env by matching tuple against atom; returns list of newly bound vars or null.
  const unify = (a: Atom, t: Tuple, env: Env): string[] | null => {
    const bound: string[] = [];
    for (let i = 0; i < a.args.length; i++) {
      const x = a.args[i];
      if (x.kind === "anon") continue;
      if (x.kind === "const") { if (!eq(x.v, t[i])) { bound.forEach((b) => env.delete(b)); return null; } continue; }
      const cur = env.get(x.name);
      if (cur === undefined) { env.set(x.name, t[i]); bound.push(x.name); }
      else if (!eq(cur, t[i])) { bound.forEach((b) => env.delete(b)); return null; }
    }
    return bound;
  };
  const exists = (a: Atom, env: Env): boolean => {
    for (const t of rel(a.pred).values()) {
      const b = unify(a, t, env);
      if (b) { b.forEach((x) => env.delete(x)); return true; }
    }
    return false;
  };

  const runRule = (r: Rule, deltaIdx: number, delta: Map<string, Tuple> | null, out: Map<string, Tuple>) => {
    const pos: { atom: Atom; idx: number }[] = [];
    const rest: Exclude<Literal, { kind: "pos" }>[] = [];
    r.body.forEach((l, idx) => { if (l.kind === "pos") pos.push({ atom: l.atom, idx }); else rest.push(l as Exclude<Literal, { kind: "pos" }>); });
    const env: Env = new Map();
    const finish = () => {
      for (const l of rest) {
        if (l.kind === "neg") { if (exists(l.atom, env)) return; }
        else {
          const a = val(l.l, env)!, b = val(l.r, env)!;
          const c = compareValues(a, b);
          const ok = l.kind === "eq" ? c === 0 : l.kind === "neq" ? c !== 0 : l.kind === "lt" ? c < 0 : c <= 0;
          if (!ok) return;
        }
      }
      const t = r.head.args.map((x) => val(x, env)!);
      add(r.head.pred, t, out);
    };
    const go = (i: number) => {
      if (i === pos.length) { finish(); return; }
      const { atom, idx } = pos[i];
      const src = idx === deltaIdx ? delta! : rel(atom.pred);
      for (const t of [...src.values()]) {
        const b = unify(atom, t, env);
        if (!b) continue;
        go(i + 1);
        b.forEach((x) => env.delete(x));
      }
    };
    go(0);
  };

  let maxS = 0;
  for (const v of strata.values()) maxS = Math.max(maxS, v);
  for (let s = 0; s <= maxS; s++) {
    const rs = rules.filter((r) => strata.get(r.head.pred) === s);
    if (rs.length === 0) continue;
    const heads = new Set(rs.map((r) => r.head.pred));
    // Round 0: full evaluation; new facts go to a delta per predicate.
    let delta = new Map<string, Map<string, Tuple>>();
    const sink = (pred: string) => { let d = delta.get(pred); if (!d) delta.set(pred, (d = new Map())); return d; };
    for (const r of rs) runRule(r, -1, null, sink(r.head.pred));
    while (true) {
      const cur = delta;
      if ([...cur.values()].every((d) => d.size === 0)) break;
      delta = new Map();
      for (const r of rs) {
        const out = sink(r.head.pred);
        r.body.forEach((l, idx) => {
          if (l.kind !== "pos" || !heads.has(l.atom.pred)) return;
          const d = cur.get(l.atom.pred);
          if (d && d.size) runRule(r, idx, d, out);
        });
      }
    }
  }
  return model;
};
