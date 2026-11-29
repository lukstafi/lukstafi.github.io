import type { EvalModule } from "./interfaces.js";
import type { Term, Tuple, Value } from "./types.js";
import { compareValues, equalValues, valueKey } from "./values.js";

type CTerm = { c: Value } | { v: number } | { anon: true };
type CLit =
  | { k: "pos"; pred: string; args: CTerm[] }
  | { k: "neg"; pred: string; args: CTerm[] }
  | { k: "eq"; l: CTerm; r: CTerm }
  | { k: "neq"; l: CTerm; r: CTerm }
  | { k: "lt"; l: CTerm; r: CTerm }
  | { k: "le"; l: CTerm; r: CTerm };
interface CRule { head: { pred: string; args: CTerm[] }; body: CLit[]; nvars: number }

class Rel {
  tuples: Tuple[] = [];
  keys = new Set<string>();
  idx: Map<string, Tuple[]>[] = [];
  constructor(readonly arity: number) {
    for (let i = 0; i < arity; i++) this.idx.push(new Map());
  }
  add(t: Tuple): boolean {
    const k = t.map(valueKey).join(",");
    if (this.keys.has(k)) return false;
    this.keys.add(k);
    this.tuples.push(t);
    for (let i = 0; i < t.length; i++) {
      const vk = valueKey(t[i]!);
      const l = this.idx[i]!.get(vk);
      if (l) l.push(t); else this.idx[i]!.set(vk, [t]);
    }
    return true;
  }
}

const EMPTY: Tuple[] = [];

export const evaluate: EvalModule["evaluate"] = (p) => {
  const rels = new Map<string, Rel>();
  const rel = (pred: string, arity: number): Rel => {
    let r = rels.get(pred);
    if (!r) rels.set(pred, (r = new Rel(arity)));
    return r;
  };
  const rules: CRule[] = [];
  const edges: { h: string; q: string; neg: boolean }[] = [];
  const preds = new Set<string>();

  for (const c of p) {
    if (c.kind === "fact") {
      preds.add(c.head.pred);
      rel(c.head.pred, c.head.args.length).add(c.head.args.map((t) => (t as { v: Value }).v));
    } else if (c.kind === "rule") {
      const vars = new Map<string, number>();
      const ct = (t: Term): CTerm => {
        if (t.kind === "const") return { c: t.v };
        if (t.kind === "anon") return { anon: true };
        let i = vars.get(t.name);
        if (i === undefined) vars.set(t.name, (i = vars.size));
        return { v: i };
      };
      const body: CLit[] = [];
      for (const l of c.body) {
        if (l.kind === "pos" || l.kind === "neg") {
          body.push({ k: l.kind, pred: l.atom.pred, args: l.atom.args.map(ct) } as CLit);
          rel(l.atom.pred, l.atom.args.length);
          preds.add(l.atom.pred);
          edges.push({ h: c.head.pred, q: l.atom.pred, neg: l.kind === "neg" });
        } else body.push({ k: l.kind, l: ct(l.l), r: ct(l.r) } as CLit);
      }
      rel(c.head.pred, c.head.args.length);
      preds.add(c.head.pred);
      rules.push({ head: { pred: c.head.pred, args: c.head.args.map(ct) }, body, nvars: vars.size });
    }
  }

  // strata
  const s = new Map<string, number>();
  for (const q of preds) s.set(q, 0);
  for (let changed = true; changed; ) {
    changed = false;
    for (const e of edges) {
      const need = s.get(e.q)! + (e.neg ? 1 : 0);
      if (s.get(e.h)! < need) { s.set(e.h, need); changed = true; }
    }
  }
  let k = 0;
  for (const v of s.values()) k = Math.max(k, v);

  const resolve = (t: CTerm, env: (Value | undefined)[]): Value | undefined =>
    "c" in t ? t.c : "v" in t ? env[t.v] : undefined;

  // Match tuples of r against args, extending env; calls cont for each match.
  const matchAtom = (r: Rel, args: CTerm[], env: (Value | undefined)[], cont: () => void) => {
    let cand: readonly Tuple[] = r.tuples;
    for (let i = 0; i < args.length; i++) {
      const v = resolve(args[i]!, env);
      if (v !== undefined) {
        cand = r.idx[i]!.get(valueKey(v)) ?? EMPTY;
        break;
      }
    }
    const n = cand.length;
    for (let ci = 0; ci < n; ci++) {
      const t = cand[ci]!;
      const bound: number[] = [];
      let ok = true;
      for (let i = 0; i < args.length; i++) {
        const a = args[i]!;
        if ("anon" in a) continue;
        if ("c" in a) { if (!equalValues(a.c, t[i]!)) { ok = false; break; } }
        else {
          const cur = env[a.v];
          if (cur === undefined) { env[a.v] = t[i]; bound.push(a.v); }
          else if (!equalValues(cur, t[i]!)) { ok = false; break; }
        }
      }
      if (ok) cont();
      for (const b of bound) env[b] = undefined;
    }
  };

  const exists = (r: Rel, args: CTerm[], env: (Value | undefined)[]): boolean => {
    let found = false;
    // all named vars are bound at this point, so matching binds nothing
    matchAtom(r, args, env, () => { found = true; });
    return found;
  };

  const evalRule = (rule: CRule, deltaAt: number, delta: Map<string, Rel>, out: Tuple[]) => {
    const posIdx: number[] = [];
    rule.body.forEach((l, i) => { if (l.k === "pos") posIdx.push(i); });
    if (deltaAt >= 0) posIdx.sort((a, b) => (a === deltaAt ? -1 : b === deltaAt ? 1 : a - b));
    const env: (Value | undefined)[] = new Array(rule.nvars).fill(undefined);
    const step = (pi: number) => {
      if (pi === posIdx.length) {
        for (const l of rule.body) {
          if (l.k === "pos") continue;
          if (l.k === "neg") {
            if (exists(rels.get(l.pred)!, l.args, env)) return;
          } else {
            const a = resolve(l.l, env)!, b = resolve(l.r, env)!;
            if (l.k === "eq" || l.k === "neq") { if (equalValues(a, b) !== (l.k === "eq")) return; }
            else {
              const c = compareValues(a, b);
              if (l.k === "lt" ? c >= 0 : c > 0) return;
            }
          }
        }
        out.push(rule.head.args.map((t) => resolve(t, env)!));
        return;
      }
      const bi = posIdx[pi]!;
      const l = rule.body[bi] as { k: "pos"; pred: string; args: CTerm[] };
      const r = bi === deltaAt ? delta.get(l.pred)! : rels.get(l.pred)!;
      matchAtom(r, l.args, env, () => step(pi + 1));
    };
    step(0);
  };

  for (let i = 0; i <= k; i++) {
    const rs = rules.filter((r) => s.get(r.head.pred) === i);
    if (rs.length === 0) continue;
    let delta = new Map<string, Rel>();
    const commit = (pred: string, out: Tuple[], nd: Map<string, Rel>) => {
      const full = rels.get(pred)!;
      for (const t of out) {
        if (full.add(t)) {
          let d = nd.get(pred);
          if (!d) nd.set(pred, (d = new Rel(t.length)));
          d.add(t);
        }
      }
    };
    for (const r of rs) {
      const out: Tuple[] = [];
      evalRule(r, -1, delta, out);
      commit(r.head.pred, out, delta);
    }
    while (delta.size > 0) {
      const nd = new Map<string, Rel>();
      for (const r of rs) {
        for (let bi = 0; bi < r.body.length; bi++) {
          const l = r.body[bi]!;
          if (l.k !== "pos" || s.get(l.pred) !== i || !delta.has(l.pred)) continue;
          const out: Tuple[] = [];
          evalRule(r, bi, delta, out);
          commit(r.head.pred, out, nd);
        }
      }
      delta = nd;
    }
  }

  const model = new Map<string, readonly Tuple[]>();
  for (const [name, r] of rels) model.set(name, r.tuples);
  return model;
};
