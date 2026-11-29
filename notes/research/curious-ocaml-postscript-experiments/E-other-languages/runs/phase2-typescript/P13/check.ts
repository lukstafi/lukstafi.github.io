import { Atom, CheckProgram, Program, Stratify, Term } from "./types";

function atoms(p: Program): Atom[] {
  const r: Atom[] = [];
  for (const c of p) {
    if (c.k === "rule") {
      r.push(c.head);
      for (const l of c.body) if (l.k !== "cmp") r.push(l.atom);
    } else r.push(c.atom);
  }
  return r;
}

const hasArityError = (p: Program): boolean => {
  const ar = new Map<string, number>();
  for (const a of atoms(p)) {
    const o = ar.get(a.pred);
    if (o === undefined) ar.set(a.pred, a.args.length);
    else if (o !== a.args.length) return true;
  }
  return false;
};

const hasUndefined = (p: Program): boolean => {
  const def = new Set<string>();
  for (const c of p) {
    if (c.k === "fact") def.add(c.atom.pred);
    else if (c.k === "rule") def.add(c.head.pred);
  }
  for (const c of p) {
    if (c.k === "query" && !def.has(c.atom.pred)) return true;
    if (c.k === "rule")
      for (const l of c.body) if (l.k !== "cmp" && !def.has(l.atom.pred)) return true;
  }
  return false;
};

const hasUnsafe = (p: Program): boolean => {
  for (const c of p) {
    if (c.k === "fact") {
      if (c.atom.args.some((t) => t.k !== "const")) return true;
    } else if (c.k === "rule") {
      const safe = new Set<string>();
      for (const l of c.body)
        if (l.k === "pos") for (const t of l.atom.args) if (t.k === "var") safe.add(t.name);
      const need = (ts: Term[], noAnon: boolean): boolean =>
        ts.some((t) => (t.k === "anon" && noAnon) || (t.k === "var" && !safe.has(t.name)));
      if (need(c.head.args, true)) return true;
      for (const l of c.body) {
        if (l.k === "neg" && need(l.atom.args, false)) return true;
        if (l.k === "cmp" && need([l.l, l.r], true)) return true;
      }
    }
  }
  return false;
};

interface Edge { to: string; neg: boolean }
function graph(p: Program): Map<string, Edge[]> {
  const g = new Map<string, Edge[]>();
  for (const a of atoms(p)) if (!g.has(a.pred)) g.set(a.pred, []);
  for (const c of p)
    if (c.k === "rule")
      for (const l of c.body)
        if (l.k !== "cmp") g.get(c.head.pred)!.push({ to: l.atom.pred, neg: l.k === "neg" });
  return g;
}

const hasUnstrat = (p: Program): boolean => {
  const g = graph(p);
  const reach = (from: string, target: string): boolean => {
    const seen = new Set<string>([from]);
    const st = [from];
    while (st.length) {
      const x = st.pop()!;
      if (x === target) return true;
      for (const e of g.get(x)!) if (!seen.has(e.to)) { seen.add(e.to); st.push(e.to); }
    }
    return false;
  };
  for (const [h, es] of g) for (const e of es) if (e.neg && reach(e.to, h)) return true;
  return false;
};

export const checkProgram: CheckProgram = (p) => {
  if (hasArityError(p)) return "arity";
  if (hasUndefined(p)) return "undefined";
  if (hasUnsafe(p)) return "unsafe";
  if (hasUnstrat(p)) return "unstratifiable";
  return null;
};

export const stratify: Stratify = (p) => {
  const g = graph(p);
  const s = new Map<string, number>();
  for (const k of g.keys()) s.set(k, 0);
  let changed = true;
  while (changed) {
    changed = false;
    for (const [h, es] of g)
      for (const e of es) {
        const need = s.get(e.to)! + (e.neg ? 1 : 0);
        if (s.get(h)! < need) { s.set(h, need); changed = true; }
      }
  }
  return s;
};
