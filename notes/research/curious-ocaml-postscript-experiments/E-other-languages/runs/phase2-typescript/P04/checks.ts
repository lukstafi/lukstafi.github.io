import { Atom, CheckFn, Program, StratifyFn, Term } from "./types";

const allAtoms = (p: Program): Atom[] => {
  const r: Atom[] = [];
  for (const c of p.clauses) { r.push(c.head); for (const l of c.body) if (l.kind === "pos" || l.kind === "neg") r.push(l.atom); }
  return [...r, ...p.queries];
};

const arityOk = (p: Program): boolean => {
  const ar = new Map<string, number>();
  for (const a of allAtoms(p)) {
    const k = ar.get(a.pred);
    if (k === undefined) ar.set(a.pred, a.args.length);
    else if (k !== a.args.length) return false;
  }
  return true;
};

const safe = (p: Program): boolean => {
  for (const c of p.clauses) {
    const hasAnon = (ts: Term[]) => ts.some((t) => t.kind === "anon");
    if (c.body.length === 0) {
      if (c.head.args.some((t) => t.kind !== "const")) return false;
      continue;
    }
    if (hasAnon(c.head.args)) return false;
    const bound = new Set<string>();
    for (const l of c.body) if (l.kind === "pos") for (const t of l.atom.args) if (t.kind === "var") bound.add(t.name);
    const need = (ts: Term[]) => ts.every((t) => t.kind !== "var" || bound.has(t.name));
    if (!need(c.head.args)) return false;
    for (const l of c.body) {
      if (l.kind === "neg") { if (!need(l.atom.args)) return false; }
      else if (l.kind !== "pos") {
        if (hasAnon([l.l, l.r]) || !need([l.l, l.r])) return false;
      }
    }
  }
  return true;
};

interface Edge { to: string; neg: boolean }
const graph = (p: Program): Map<string, Edge[]> => {
  const g = new Map<string, Edge[]>();
  for (const c of p.clauses) {
    let e = g.get(c.head.pred);
    if (!e) g.set(c.head.pred, (e = []));
    for (const l of c.body) if (l.kind === "pos" || l.kind === "neg") e.push({ to: l.atom.pred, neg: l.kind === "neg" });
  }
  return g;
};

const reaches = (g: Map<string, Edge[]>, from: string, target: string): boolean => {
  const seen = new Set<string>([from]);
  const stack = [from];
  while (stack.length) {
    const x = stack.pop()!;
    if (x === target) return true;
    for (const e of g.get(x) ?? []) if (!seen.has(e.to)) { seen.add(e.to); stack.push(e.to); }
  }
  return false;
};

const stratifiable = (p: Program): boolean => {
  const g = graph(p);
  for (const [h, es] of g) for (const e of es) if (e.neg && reaches(g, e.to, h)) return false;
  return true;
};

const definedOk = (p: Program): boolean => {
  const d = new Set<string>();
  for (const c of p.clauses) d.add(c.head.pred);
  for (const c of p.clauses) for (const l of c.body) if ((l.kind === "pos" || l.kind === "neg") && !d.has(l.atom.pred)) return false;
  return p.queries.every((q) => d.has(q.pred));
};

export const check: CheckFn = (p) => {
  if (!arityOk(p)) return "arity";
  if (!definedOk(p)) return "undefined";
  if (!safe(p)) return "unsafe";
  if (!stratifiable(p)) return "unstratifiable";
  return null;
};

export const stratify: StratifyFn = (p) => {
  const g = graph(p);
  const s = new Map<string, number>();
  for (const a of allAtoms(p)) s.set(a.pred, 0);
  let changed = true;
  while (changed) {
    changed = false;
    for (const [h, es] of g) for (const e of es) {
      const need = s.get(e.to)! + (e.neg ? 1 : 0);
      if (s.get(h)! < need) { s.set(h, need); changed = true; }
    }
  }
  return s;
};
