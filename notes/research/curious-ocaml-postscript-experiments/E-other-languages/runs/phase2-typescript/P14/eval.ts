import type { Program, Model, Rule, Atom, Term, Value, Tuple } from "./types.ts";
import type { EvalModule } from "./interfaces.ts";

const valKey = (v: Value): string => (v.k === "id" ? "a" + v.s : v.k === "str" ? "s" + v.s : "#" + v.n.toString());
const rank = (v: Value): number => (v.k === "int" ? 0 : v.k === "id" ? 1 : 2);
function cmp(a: Value, b: Value): number {
  const ra = rank(a), rb = rank(b);
  if (ra !== rb) return ra < rb ? -1 : 1;
  if (a.k === "int" && b.k === "int") return a.n < b.n ? -1 : a.n > b.n ? 1 : 0;
  const x = (a as { s: string }).s, y = (b as { s: string }).s;
  return x < y ? -1 : x > y ? 1 : 0;
}
const tupKey = (t: Tuple): string => t.map(valKey).join(",");

type Rel = Map<string, Tuple>;
type Env = Map<string, Value>;

function matchAtom(a: Atom, t: Tuple, env: Env, bound: string[]): boolean {
  for (let i = 0; i < a.args.length; i++) {
    const x = a.args[i];
    if (x.k === "anon") continue;
    if (x.k === "const") {
      if (valKey(x.v) !== valKey(t[i])) return false;
    } else {
      const cur = env.get(x.name);
      if (cur === undefined) { env.set(x.name, t[i]); bound.push(x.name); }
      else if (valKey(cur) !== valKey(t[i])) return false;
    }
  }
  return true;
}

const valueOf = (t: Term, env: Env): Value =>
  t.k === "const" ? t.v : env.get((t as { name: string }).name)!;

function fireRule(
  r: Rule,
  full: Model,
  deltaIdx: number,
  delta: Rel | undefined,
  emit: (pred: string, t: Tuple) => void,
): void {
  const pos: { atom: Atom; idx: number }[] = [];
  const rest: typeof r.body = [];
  r.body.forEach((l, idx) => {
    if (l.k === "pos") pos.push({ atom: l.atom, idx });
    else rest.push(l);
  });
  const env: Env = new Map();
  const go = (i: number): void => {
    if (i === pos.length) {
      for (const l of rest) {
        if (l.k === "neg") {
          const rel = full.get(l.atom.pred);
          if (rel) {
            for (const t of rel.values()) {
              const b: string[] = [];
              const ok = matchAtom(l.atom, t, env, b);
              b.forEach((n) => env.delete(n));
              if (ok) return;
            }
          }
        } else if (l.k === "eq") {
          if (valKey(valueOf(l.l, env)) !== valKey(valueOf(l.r, env))) return;
        } else if (l.k === "neq") {
          if (valKey(valueOf(l.l, env)) === valKey(valueOf(l.r, env))) return;
        } else if (l.k === "lt") {
          if (cmp(valueOf(l.l, env), valueOf(l.r, env)) >= 0) return;
        } else if (l.k === "le") {
          if (cmp(valueOf(l.l, env), valueOf(l.r, env)) > 0) return;
        }
      }
      emit(r.head.pred, r.head.args.map((t) => valueOf(t, env)));
      return;
    }
    const { atom, idx } = pos[i];
    const rel = idx === deltaIdx ? delta : full.get(atom.pred);
    if (!rel) return;
    for (const t of [...rel.values()]) {
      const b: string[] = [];
      if (matchAtom(atom, t, env, b)) go(i + 1);
      b.forEach((n) => env.delete(n));
    }
  };
  go(0);
}

function evaluate(p: Program, strata: Map<string, number>): Model {
  const m: Model = new Map();
  const add = (pred: string, t: Tuple): boolean => {
    let rel = m.get(pred);
    if (!rel) { rel = new Map(); m.set(pred, rel); }
    const k = tupKey(t);
    if (rel.has(k)) return false;
    rel.set(k, t);
    return true;
  };
  for (const f of p.facts) add(f.pred, f.args.map((t) => (t as { v: Value }).v));
  const s = (x: string) => strata.get(x) ?? 0;
  const k = Math.max(0, ...p.rules.map((r) => s(r.head.pred)));
  for (let i = 0; i <= k; i++) {
    const rules = p.rules.filter((r) => s(r.head.pred) === i);
    if (!rules.length) continue;
    const derived = new Set(rules.map((r) => r.head.pred));
    let delta = new Map<string, Rel>();
    const collect = (acc: Map<string, Rel>) => (pred: string, t: Tuple) => {
      const key = tupKey(t);
      if (m.get(pred)?.has(key)) return;
      let rel = acc.get(pred);
      if (!rel) { rel = new Map(); acc.set(pred, rel); }
      rel.set(key, t);
    };
    const commit = (acc: Map<string, Rel>) => {
      for (const [pred, rel] of acc) for (const t of rel.values()) add(pred, t);
    };
    for (const r of rules) fireRule(r, m, -1, undefined, collect(delta));
    commit(delta);
    while (delta.size > 0) {
      const nd = new Map<string, Rel>();
      const em = collect(nd);
      for (const r of rules) {
        r.body.forEach((l, idx) => {
          if (l.k === "pos" && derived.has(l.atom.pred)) {
            const d = delta.get(l.atom.pred);
            if (d) fireRule(r, m, idx, d, em);
          }
        });
      }
      commit(nd);
      delta = nd;
    }
  }
  return m;
}

export const evaluator: EvalModule = { evaluate };
