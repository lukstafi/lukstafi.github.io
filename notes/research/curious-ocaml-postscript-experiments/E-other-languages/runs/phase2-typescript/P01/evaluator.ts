import { compareValues } from "./printer";
import type { Atom, Clause, Evaluator, Fact, Model, Rule, Term, Value } from "./interfaces";

const vkey = (v: Value) => (v.k === "int" ? "i" + v.n.toString() : (v.k === "id" ? "s" : "t") + v.s);
const tkey = (vs: Value[]) => vs.map(vkey).join(",");

class Relation {
  facts: Fact[] = [];
  keys = new Set<string>();
  index: Map<string, Fact[]>[] = [];
  constructor(arity: number) { for (let i = 0; i < arity; i++) this.index.push(new Map()); }
  add(pred: string, args: Value[]): Fact | null {
    const k = tkey(args);
    if (this.keys.has(k)) return null;
    this.keys.add(k);
    const f: Fact = { pred, args };
    this.facts.push(f);
    args.forEach((v, i) => {
      const m = this.index[i], vk = vkey(v);
      const l = m.get(vk);
      if (l) l.push(f); else m.set(vk, [f]);
    });
    return f;
  }
}

const same = (a: Value, b: Value) => vkey(a) === vkey(b);

export const evaluator: Evaluator = {
  evaluate(clauses, strata): Model {
    const rels = new Map<string, Relation>();
    const rel = (p: string, n: number) => {
      let r = rels.get(p);
      if (!r) { r = new Relation(n); rels.set(p, r); }
      return r;
    };
    const rules: Rule[] = [];
    for (const c of clauses) {
      if (c.k === "fact") rel(c.atom.pred, c.atom.args.length).add(c.atom.pred, c.atom.args.map((t) => (t as { v: Value }).v));
      else if (c.k === "rule") { rules.push(c.rule); rel(c.rule.head.pred, c.rule.head.args.length); }
    }
    const relOf = (a: Atom) => rel(a.pred, a.args.length);

    // Runs a rule; atom at position `dpos` of the positive atoms (if >= 0) is matched against `delta`.
    const run = (r: Rule, dpos: number, delta: Fact[], emit: (args: Value[]) => void) => {
      const theta: (Value | undefined)[] = new Array(r.nvars).fill(undefined);
      const posAtoms = r.body.filter((l) => l.k === "pos").map((l) => (l as { atom: Atom }).atom);
      const rest = r.body.filter((l) => l.k !== "pos");
      const val = (t: Term): Value => (t.k === "const" ? t.v : theta[(t as { idx: number }).idx]!);
      const finish = () => {
        for (const l of rest) {
          if (l.k === "neg") {
            const a = l.atom, rl = relOf(a);
            if (matchAny(rl, a)) return;
          } else if (l.k === "eq") { if (!same(val(l.l), val(l.r))) return; }
          else if (l.k === "neq") { if (same(val(l.l), val(l.r))) return; }
          else if (l.k === "lt") { if (compareValues(val(l.l), val(l.r)) >= 0) return; }
          else if (l.k === "le") { if (compareValues(val(l.l), val(l.r)) > 0) return; }
        }
        emit(r.head.args.map(val));
      };
      const matchAny = (rl: Relation, a: Atom): boolean => {
        const cands = pick(rl.facts, rl, a);
        outer: for (const f of cands) {
          for (let i = 0; i < a.args.length; i++) {
            const t = a.args[i];
            if (t.k !== "anon" && !same(f.args[i], val(t))) continue outer;
          }
          return true;
        }
        return false;
      };
      // choose the smallest indexed candidate list among bound positions
      const pick = (all: Fact[], rl: Relation, a: Atom): Fact[] => {
        let best = all;
        for (let i = 0; i < a.args.length; i++) {
          const t = a.args[i];
          let v: Value | undefined;
          if (t.k === "const") v = t.v; else if (t.k === "var") v = theta[t.idx];
          if (v === undefined) continue;
          const l = rl.index[i].get(vkey(v)) ?? [];
          if (l.length < best.length) best = l;
        }
        return best;
      };
      const go = (i: number) => {
        if (i === posAtoms.length) return finish();
        const a = posAtoms[i];
        const rl = relOf(a);
        const cands = i === dpos ? delta : pick(rl.facts, rl, a);
        const snapshot = cands.length; // facts are only added between rounds, but be safe
        for (let ci = 0; ci < snapshot; ci++) {
          const f = cands[ci];
          if (i === dpos && f.pred !== a.pred) continue;
          const bound: number[] = [];
          let ok = true;
          for (let j = 0; j < a.args.length && ok; j++) {
            const t = a.args[j];
            if (t.k === "anon") continue;
            if (t.k === "const") { if (!same(t.v, f.args[j])) ok = false; continue; }
            const cur = theta[t.idx];
            if (cur === undefined) { theta[t.idx] = f.args[j]; bound.push(t.idx); }
            else if (!same(cur, f.args[j])) ok = false;
          }
          if (ok) go(i + 1);
          for (const b of bound) theta[b] = undefined;
        }
      };
      go(0);
    };

    // delta-restricted candidates must still satisfy delta membership: when dpos atom uses index of the
    // full relation we would be wrong, so deltas are given as plain arrays and filtered here.
    let k = 0;
    for (const v of strata.values()) k = Math.max(k, v);
    for (let s = 0; s <= k; s++) {
      const srules = rules.filter((r) => strata.get(r.head.pred) === s);
      if (srules.length === 0) continue;
      let delta: Fact[] = [];
      const derive = (r: Rule, dpos: number, d: Fact[], out: Fact[]) => {
        const hr = relOf(r.head);
        run(r, dpos, d, (args) => {
          const k2 = tkey(args);
          if (hr.keys.has(k2)) return;
          const f = hr.add(r.head.pred, args);
          if (f) out.push(f);
        });
      };
      for (const r of srules) derive(r, -1, [], delta);
      while (delta.length) {
        const next: Fact[] = [];
        // group delta by predicate
        const byPred = new Map<string, Fact[]>();
        for (const f of delta) { let l = byPred.get(f.pred); if (!l) byPred.set(f.pred, (l = [])); l.push(f); }
        for (const r of srules) {
          let pi = 0;
          for (const l of r.body) {
            if (l.k !== "pos") continue;
            const d = byPred.get(l.atom.pred);
            if (strata.get(l.atom.pred) === s && d) derive(r, pi, d, next);
            pi++;
          }
        }
        delta = next;
      }
    }
    const model: Model = new Map();
    for (const [p, r] of rels) model.set(p, r.facts);
    return model;
  },
};
