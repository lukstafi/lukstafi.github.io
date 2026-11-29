import { AnswerQuery, CompareValues, Evaluate, ShowValue } from "./interfaces";
import { stratify } from "./analyze";
import { Atom, Literal, Term, Tuple, Value } from "./types";

export const showValue: ShowValue = (v) => (v.k === "int" ? v.n.toString() : v.k === "id" ? v.s : '"' + v.s.replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"');

export const compareValues: CompareValues = (a, b) => {
  if (a.k === "int") {
    if (b.k !== "int") return -1;
    return a.n < b.n ? -1 : a.n > b.n ? 1 : 0;
  }
  if (b.k === "int") return 1;
  if (a.k !== b.k) return a.k === "id" ? -1 : 1;
  const x = a.s, y = b.s;
  return x < y ? -1 : x > y ? 1 : 0; // ASCII-only strings: code unit order = byte order
};

const keyOf = (v: Value) => (v.k === "int" ? "i" + v.n.toString() : v.k === "id" ? "s" + v.s : "t" + v.s.length + ":" + v.s);
const tupKey = (t: Tuple) => t.map(keyOf).join("|");

class Relation {
  tuples: Tuple[] = [];
  keys = new Set<string>();
  idx: Map<string, Tuple[]>[] = [];
  add(t: Tuple): boolean {
    const k = tupKey(t);
    if (this.keys.has(k)) return false;
    this.keys.add(k);
    this.tuples.push(t);
    for (let i = 0; i < t.length; i++) {
      if (!this.idx[i]) this.idx[i] = new Map();
      const kk = keyOf(t[i]);
      const l = this.idx[i].get(kk);
      if (l) l.push(t); else this.idx[i].set(kk, [t]);
    }
    return true;
  }
}

type Env = Map<string, Value>;
const EMPTY: Tuple[] = [];

export const evaluate: Evaluate = (prog) => {
  const strata = stratify(prog);
  const rels = new Map<string, Relation>();
  const rel = (p: string) => { let r = rels.get(p); if (!r) { r = new Relation(); rels.set(p, r); } return r; };
  for (const c of prog) if (c.k === "fact") rel(c.atom.pred).add(c.atom.args.map((t) => (t as { v: Value }).v));

  const rules = prog.flatMap((c) => (c.k === "rule" ? [c] : []));
  let maxS = 0;
  for (const v of strata.values()) maxS = Math.max(maxS, v);

  const valOf = (t: Term, env: Env): Value | undefined =>
    t.k === "const" ? t.v : t.k === "var" ? env.get(t.name) : undefined;

  // match atom args against tuple, extending env; returns list of newly bound names or null
  const unify = (args: Term[], tup: Tuple, env: Env): string[] | null => {
    const bound: string[] = [];
    for (let i = 0; i < args.length; i++) {
      const t = args[i];
      if (t.k === "anon") continue;
      if (t.k === "const") {
        if (keyOf(t.v) !== keyOf(tup[i])) { for (const b of bound) env.delete(b); return null; }
      } else {
        const cur = env.get(t.name);
        if (cur === undefined) { env.set(t.name, tup[i]); bound.push(t.name); }
        else if (keyOf(cur) !== keyOf(tup[i])) { for (const b of bound) env.delete(b); return null; }
      }
    }
    return bound;
  };

  const negHolds = (a: Atom, env: Env): boolean => {
    const r = rels.get(a.pred);
    if (!r) return true;
    for (const tup of r.tuples) {
      let ok = true;
      for (let i = 0; i < a.args.length && ok; i++) {
        const v = valOf(a.args[i], env);
        if (v !== undefined && keyOf(v) !== keyOf(tup[i])) ok = false;
      }
      if (ok) return false;
    }
    return true;
  };

  const fire = (
    rule: { head: Atom; body: Literal[] },
    deltaPos: number,
    delta: Map<string, Tuple[]>,
    out: Tuple[],
  ) => {
    const pos: { atom: Atom; bi: number }[] = [];
    const rest: Exclude<Literal, { k: "pos" }>[] = [];
    rule.body.forEach((l, bi) => { if (l.k === "pos") pos.push({ atom: l.atom, bi }); else rest.push(l); });
    const env: Env = new Map();
    const go = (i: number) => {
      if (i === pos.length) {
        for (const l of rest) {
          if (l.k === "neg") { if (!negHolds(l.atom, env)) return; }
          else {
            const a = valOf(l.l, env)!, b = valOf(l.r, env)!;
            if (l.op === "=" || l.op === "!=") {
              if ((keyOf(a) === keyOf(b)) !== (l.op === "=")) return;
            } else {
              const c = compareValues(a, b);
              if (l.op === "<" ? !(c < 0) : !(c <= 0)) return;
            }
          }
        }
        out.push(rule.head.args.map((t) => valOf(t, env)!));
        return;
      }
      const { atom, bi } = pos[i];
      let cands: Tuple[];
      if (bi === deltaPos) cands = delta.get(atom.pred) ?? EMPTY;
      else {
        const r = rels.get(atom.pred);
        if (!r) return;
        cands = r.tuples;
        for (let a = 0; a < atom.args.length; a++) {
          const v = valOf(atom.args[a], env);
          if (v !== undefined) { cands = r.idx[a]?.get(keyOf(v)) ?? EMPTY; break; }
        }
      }
      const snapshot = cands.length; // tuples are only appended between rounds
      for (let c = 0; c < snapshot; c++) {
        const b = unify(atom.args, cands[c], env);
        if (b === null) continue;
        go(i + 1);
        for (const n of b) env.delete(n);
      }
    };
    go(0);
  };

  for (let s = 0; s <= maxS; s++) {
    const rs = rules.filter((r) => strata.get(r.head.pred) === s);
    if (rs.length === 0) continue;
    let delta = new Map<string, Tuple[]>();
    const commit = (pending: { pred: string; t: Tuple }[]) => {
      const nd = new Map<string, Tuple[]>();
      for (const { pred, t } of pending) {
        if (rel(pred).add(t)) {
          const l = nd.get(pred); if (l) l.push(t); else nd.set(pred, [t]);
        }
      }
      return nd;
    };
    // round 0: everything in full
    let pending: { pred: string; t: Tuple }[] = [];
    for (const r of rs) {
      const out: Tuple[] = [];
      fire(r, -1, delta, out);
      for (const t of out) pending.push({ pred: r.head.pred, t });
    }
    delta = commit(pending);
    while (delta.size > 0) {
      pending = [];
      for (const r of rs) {
        r.body.forEach((l, bi) => {
          if (l.k === "pos" && strata.get(l.atom.pred) === s && delta.has(l.atom.pred)) {
            const out: Tuple[] = [];
            fire(r, bi, delta, out);
            for (const t of out) pending.push({ pred: r.head.pred, t });
          }
        });
      }
      delta = commit(pending);
    }
  }
  return { tuples: (p) => rels.get(p)?.tuples ?? [] };
};

export const answerQuery: AnswerQuery = (q, model, count) => {
  const show = (t: Term) => (t.k === "const" ? showValue(t.v) : t.k === "var" ? t.name : "_");
  const header = "?- " + (count ? "count " : "") + q.pred + (q.args.length ? "(" + q.args.map(show).join(", ") + ")" : "") + ".";
  const names: string[] = [];
  for (const t of q.args) if (t.k === "var" && !names.includes(t.name)) names.push(t.name);
  const tuples: Tuple[] = [];
  const seen = new Set<string>();
  for (const f of model.tuples(q.pred)) {
    const env = new Map<string, Value>();
    let ok = true;
    for (let i = 0; i < q.args.length && ok; i++) {
      const t = q.args[i];
      if (t.k === "const") ok = keyOf(t.v) === keyOf(f[i]);
      else if (t.k === "var") {
        const cur = env.get(t.name);
        if (cur === undefined) env.set(t.name, f[i]); else ok = keyOf(cur) === keyOf(f[i]);
      }
    }
    if (!ok) continue;
    const tup = names.map((n) => env.get(n)!);
    const k = tupKey(tup);
    if (!seen.has(k)) { seen.add(k); tuples.push(tup); }
  }
  if (count) return [header, "count = " + tuples.length];
  if (names.length === 0) return [header, tuples.length ? "yes" : "no"];
  if (tuples.length === 0) return [header, "no"];
  tuples.sort((a, b) => {
    for (let i = 0; i < a.length; i++) { const c = compareValues(a[i], b[i]); if (c) return c; }
    return 0;
  });
  return [header, ...tuples.map((t) => names.map((n, i) => n + " = " + showValue(t[i])).join(", "))];
};
