import type { Atom, Database, EvalModule, Program, Relation, Rule, Term, Tuple, Value } from "./types.ts";
import { values } from "./values.ts";

const eqv = (a: Value, b: Value): boolean => values.compareValues(a, b) === 0;

function groundTuple(a: Atom, env: Map<string, Value>): Tuple {
  return a.args.map((t) => (t.k === "const" ? t.val : env.get((t as { name: string }).name)!));
}

function termVal(t: Term, env: Map<string, Value>): Value {
  return t.k === "const" ? t.val : env.get((t as { name: string }).name)!;
}

/** Enumerates all firings of a rule; atom `deltaIdx` (index in body) reads from `delta` instead of db. */
function fire(
  r: Rule,
  db: Database,
  rel: (pred: string, arity: number) => Relation,
  deltaIdx: number,
  delta: Relation | null,
  emit: (t: Tuple) => void,
): void {
  const pos: number[] = [];
  const rest: number[] = [];
  r.body.forEach((l, i) => (l.k === "pos" ? pos : rest).push(i));
  const order = pos.concat(rest);
  const env = new Map<string, Value>();
  const go = (k: number): void => {
    if (k === order.length) { emit(groundTuple(r.head, env)); return; }
    const i = order[k]!;
    const l = r.body[i]!;
    if (l.k === "eq") { if (eqv(termVal(l.l, env), termVal(l.r, env))) go(k + 1); return; }
    if (l.k === "lt") { if (values.compareValues(termVal(l.l, env), termVal(l.r, env)) < 0) go(k + 1); return; }
    if (l.k === "le") { if (values.compareValues(termVal(l.l, env), termVal(l.r, env)) <= 0) go(k + 1); return; }
    if (l.k === "neq") { if (!eqv(termVal(l.l, env), termVal(l.r, env))) go(k + 1); return; }
    const a = l.atom;
    const pattern: (Value | null)[] = a.args.map((t) =>
      t.k === "const" ? t.val : t.k === "var" ? (env.get(t.name) ?? null) : null);
    if (l.k === "neg") {
      if (rel(a.pred, a.args.length).lookup(pattern).length === 0) go(k + 1);
      return;
    }
    const src = i === deltaIdx ? delta! : rel(a.pred, a.args.length);
    for (const tup of src.lookup(pattern)) {
      const bound: string[] = [];
      let ok = true;
      for (let j = 0; j < a.args.length; j++) {
        const t = a.args[j]!;
        if (t.k === "var" && !env.has(t.name)) { env.set(t.name, tup[j]!); bound.push(t.name); }
        else if (t.k === "var" && !eqv(env.get(t.name)!, tup[j]!)) { ok = false; break; }
      }
      if (ok) go(k + 1);
      for (const b of bound) env.delete(b);
    }
  };
  go(0);
  void db;
}

function evaluate(p: Program, strata: Map<string, number>): Database {
  const db: Database = new Map();
  const rel = (pred: string, arity: number): Relation => {
    let r = db.get(pred);
    if (!r) { r = values.newRelation(arity); db.set(pred, r); }
    return r;
  };
  const rules: Rule[] = [];
  for (const c of p) {
    if (c.k === "fact") {
      rel(c.atom.pred, c.atom.args.length).add(c.atom.args.map((t) => (t as { val: Value }).val));
    } else if (c.k === "rule") rules.push(c.rule);
  }
  let k = 0;
  for (const v of strata.values()) k = Math.max(k, v);
  for (let s = 0; s <= k; s++) {
    const rs = rules.filter((r) => strata.get(r.head.pred) === s);
    if (rs.length === 0) continue;
    let delta = new Map<string, Relation>();
    const newDelta = (): Map<string, Relation> => new Map();
    const run = (r: Rule, idx: number, d: Relation | null, nd: Map<string, Relation>): void => {
      const hr = rel(r.head.pred, r.head.args.length);
      const buf: Tuple[] = [];
      fire(r, db, rel, idx, d, (t) => buf.push(t));
      for (const t of buf) {
        if (hr.add(t)) {
          let x = nd.get(r.head.pred);
          if (!x) { x = values.newRelation(t.length); nd.set(r.head.pred, x); }
          x.add(t);
        }
      }
    };
    let nd = newDelta();
    for (const r of rs) run(r, -1, null, nd);
    delta = nd;
    while (delta.size > 0) {
      nd = newDelta();
      for (const r of rs) {
        r.body.forEach((l, i) => {
          if (l.k !== "pos" || strata.get(l.atom.pred) !== s) return;
          const d = delta.get(l.atom.pred);
          if (d) run(r, i, d, nd);
        });
      }
      delta = nd;
    }
  }
  return db;
}

export const evaluator: EvalModule = { evaluate };
