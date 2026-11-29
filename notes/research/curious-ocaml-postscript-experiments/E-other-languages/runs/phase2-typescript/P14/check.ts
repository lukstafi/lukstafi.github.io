import type { Program, Atom, Term, ErrorCategory } from "./types.ts";
import type { CheckModule } from "./interfaces.ts";

function checkArity(p: Program): boolean {
  const ar = new Map<string, number>();
  let bad = false;
  const see = (a: Atom) => {
    const o = ar.get(a.pred);
    if (o === undefined) ar.set(a.pred, a.args.length);
    else if (o !== a.args.length) bad = true;
  };
  p.facts.forEach(see);
  p.queries.forEach(see);
  for (const r of p.rules) {
    see(r.head);
    for (const l of r.body) if (l.k === "pos" || l.k === "neg") see(l.atom);
  }
  return !bad;
}

const varsOf = (ts: Term[]): string[] =>
  ts.flatMap((t) => (t.k === "var" ? [t.name] : []));
const hasAnon = (ts: Term[]) => ts.some((t) => t.k === "anon");
const hasVar = (ts: Term[]) => ts.some((t) => t.k !== "const");

function safe(p: Program): boolean {
  for (const f of p.facts) if (hasVar(f.args)) return false;
  for (const r of p.rules) {
    if (hasAnon(r.head.args)) return false;
    const bound = new Set<string>();
    for (const l of r.body) if (l.k === "pos") varsOf(l.atom.args).forEach((v) => bound.add(v));
    const need = [...varsOf(r.head.args)];
    for (const l of r.body) {
      if (l.k === "neg") need.push(...varsOf(l.atom.args));
      else if (l.k === "eq" || l.k === "neq" || l.k === "lt" || l.k === "le") {
        if (hasAnon([l.l, l.r])) return false;
        need.push(...varsOf([l.l, l.r]));
      }
    }
    if (need.some((v) => !bound.has(v))) return false;
  }
  return true;
}

function edges(p: Program): Map<string, { to: string; neg: boolean }[]> {
  const g = new Map<string, { to: string; neg: boolean }[]>();
  for (const r of p.rules) {
    for (const l of r.body) {
      if (l.k !== "pos" && l.k !== "neg") continue;
      const arr = g.get(r.head.pred) ?? [];
      arr.push({ to: l.atom.pred, neg: l.k === "neg" });
      g.set(r.head.pred, arr);
    }
  }
  return g;
}

function stratifiable(p: Program): boolean {
  const g = edges(p);
  const reach = (from: string, target: string): boolean => {
    const seen = new Set<string>([from]);
    const st = [from];
    while (st.length) {
      const x = st.pop()!;
      if (x === target) return true;
      for (const e of g.get(x) ?? []) if (!seen.has(e.to)) { seen.add(e.to); st.push(e.to); }
    }
    return false;
  };
  for (const [h, es] of g) for (const e of es) if (e.neg && reach(e.to, h)) return false;
  return true;
}

function defined(p: Program): boolean {
  const d = new Set<string>();
  p.facts.forEach((f) => d.add(f.pred));
  p.rules.forEach((r) => d.add(r.head.pred));
  for (const q of p.queries) if (!d.has(q.pred)) return false;
  for (const r of p.rules)
    for (const l of r.body) if ((l.k === "pos" || l.k === "neg") && !d.has(l.atom.pred)) return false;
  return true;
}

function check(p: Program): ErrorCategory | null {
  if (!checkArity(p)) return "arity";
  if (!defined(p)) return "undefined";
  if (!safe(p)) return "unsafe";
  if (!stratifiable(p)) return "unstratifiable";
  return null;
}

function stratify(p: Program): Map<string, number> {
  const s = new Map<string, number>();
  const g = edges(p);
  const get = (x: string) => s.get(x) ?? 0;
  let changed = true;
  while (changed) {
    changed = false;
    for (const [h, es] of g) for (const e of es) {
      const need = get(e.to) + (e.neg ? 1 : 0);
      if (get(h) < need) { s.set(h, need); changed = true; }
    }
  }
  return s;
}

export const checker: CheckModule = { check, stratify };
