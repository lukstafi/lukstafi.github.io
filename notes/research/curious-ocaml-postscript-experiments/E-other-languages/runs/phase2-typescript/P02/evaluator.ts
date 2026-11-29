import { Evaluator, Program, Fact, Value, Term, Atom, Literal } from "./types";

export const keyOf = (v: Value): string => (v.k === "int" ? "i" + v.n.toString() : (v.k === "id" ? "s" : "t") + v.s);
export const compareValues = (a: Value, b: Value): number => {
  if (a.k !== b.k) {
    const r = (v: Value) => (v.k === "int" ? 0 : v.k === "id" ? 1 : 2);
    return r(a) - r(b);
  }
  if (a.k === "int") {
    const y = (b as { n: bigint }).n;
    return a.n < y ? -1 : a.n > y ? 1 : 0;
  }
  const y = (b as { s: string }).s;
  return a.s < y ? -1 : a.s > y ? 1 : 0;
};
const factKey = (f: Fact) => f.vals.map(keyOf).join(",");
const veq = (a: Value, b: Value) => a.k === b.k && keyOf(a) === keyOf(b);

type Env = Map<string, Value>;

function termVal(t: Term, env: Env): Value | undefined {
  if (t.k === "const") return t.v;
  if (t.k === "var") return env.get(t.name);
  return undefined;
}

export const evaluator: Evaluator = {
  model(p: Program, strata: Map<string, number>): Map<string, Fact[]> {
    const facts = new Map<string, Fact[]>();
    const keys = new Map<string, Set<string>>();
    const add = (f: Fact): boolean => {
      let ks = keys.get(f.pred);
      if (!ks) { ks = new Set(); keys.set(f.pred, ks); facts.set(f.pred, []); }
      const k = factKey(f);
      if (ks.has(k)) return false;
      ks.add(k);
      facts.get(f.pred)!.push(f);
      return true;
    };
    const rules: { head: Atom; body: Literal[] }[] = [];
    for (const c of p) {
      if (c.k === "fact") add({ pred: c.atom.pred, vals: c.atom.args.map(t => (t as { v: Value }).v) });
      else if (c.k === "rule") rules.push(c);
    }
    // unify atom against fact, extending env; returns list of new bound names or null
    const unify = (a: Atom, f: Fact, env: Env): string[] | null => {
      const bound: string[] = [];
      for (let i = 0; i < a.args.length; i++) {
        const t = a.args[i];
        if (t.k === "anon") continue;
        const cur = termVal(t, env);
        if (cur !== undefined) {
          if (!veq(cur, f.vals[i])) { for (const b of bound) env.delete(b); return null; }
        } else if (t.k === "var") { env.set(t.name, f.vals[i]); bound.push(t.name); }
      }
      return bound;
    };
    const negHolds = (a: Atom, env: Env): boolean => {
      for (const f of facts.get(a.pred) ?? []) {
        const b = unify(a, f, env);
        if (b !== null) { for (const x of b) env.delete(x); return false; }
      }
      return true;
    };
    const fire = (r: { head: Atom; body: Literal[] }, emit: (f: Fact) => void) => {
      const pos = r.body.filter(l => l.k === "pos") as { k: "pos"; atom: Atom }[];
      const rest = r.body.filter(l => l.k !== "pos");
      const env: Env = new Map();
      const go = (i: number) => {
        if (i === pos.length) {
          for (const l of rest) {
            if (l.k === "neg") { if (!negHolds(l.atom, env)) return; }
            else if (l.k === "eq" || l.k === "neq") {
              const a = termVal(l.l, env)!, b = termVal(l.r, env)!;
              if (veq(a, b) !== (l.k === "eq")) return;
            } else if (l.k === "lt" || l.k === "le") {
              const d = compareValues(termVal(l.l, env)!, termVal(l.r, env)!);
              if (l.k === "lt" ? !(d < 0) : !(d <= 0)) return;
            }
          }
          emit({ pred: r.head.pred, vals: r.head.args.map(t => termVal(t, env)!) });
          return;
        }
        const a = pos[i].atom;
        for (const f of (facts.get(a.pred) ?? []).slice()) {
          const b = unify(a, f, env);
          if (b === null) continue;
          go(i + 1);
          for (const x of b) env.delete(x);
        }
      };
      go(0);
    };
    let k = 0;
    for (const v of strata.values()) if (v > k) k = v;
    for (let s = 0; s <= k; s++) {
      const rs = rules.filter(r => strata.get(r.head.pred) === s);
      let changed = true;
      while (changed) {
        changed = false;
        for (const r of rs) fire(r, f => { if (add(f)) changed = true; });
      }
    }
    return facts;
  },
};
