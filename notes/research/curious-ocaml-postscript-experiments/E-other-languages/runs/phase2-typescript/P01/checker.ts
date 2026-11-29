import type { Atom, Checker, Clause, ErrorCategory, Rule, Term } from "./interfaces";

const hasVarOrAnon = (ts: Term[]) => ts.some((t) => t.k !== "const");

function atomsOf(c: Clause): Atom[] {
  if (c.k === "fact" || c.k === "query") return [c.atom];
  const r = c.rule;
  const out = [r.head];
  for (const l of r.body) if (l.k === "pos" || l.k === "neg") out.push(l.atom);
  return out;
}

function unsafeRule(r: Rule): boolean {
  if (r.head.args.some((t) => t.k === "anon")) return true;
  const pos = new Set<number>();
  for (const l of r.body) if (l.k === "pos") for (const t of l.atom.args) if (t.k === "var") pos.add(t.idx);
  const need = (ts: Term[]) => ts.some((t) => t.k === "var" && !pos.has(t.idx));
  if (need(r.head.args)) return true;
  for (const l of r.body) {
    if (l.k === "neg" && need(l.atom.args)) return true;
    if (l.k === "eq" || l.k === "neq" || l.k === "lt" || l.k === "le") {
      if (l.l.k === "anon" || l.r.k === "anon") return true;
      if (need([l.l, l.r])) return true;
    }
  }
  return false;
}

function edges(clauses: Clause[]): { h: string; q: string; neg: boolean }[] {
  const out: { h: string; q: string; neg: boolean }[] = [];
  for (const c of clauses) {
    if (c.k !== "rule") continue;
    for (const l of c.rule.body)
      if (l.k === "pos" || l.k === "neg") out.push({ h: c.rule.head.pred, q: l.atom.pred, neg: l.k === "neg" });
  }
  return out;
}

export const checker: Checker = {
  check(clauses): ErrorCategory | null {
    const arity = new Map<string, number>();
    for (const c of clauses)
      for (const a of atomsOf(c)) {
        const n = arity.get(a.pred);
        if (n === undefined) arity.set(a.pred, a.args.length);
        else if (n !== a.args.length) return "arity";
      }
    const defined = new Set<string>();
    for (const c of clauses) {
      if (c.k === "fact") defined.add(c.atom.pred);
      else if (c.k === "rule") defined.add(c.rule.head.pred);
    }
    for (const c of clauses) {
      if (c.k === "query" && !defined.has(c.atom.pred)) return "undefined";
      if (c.k === "rule") for (const l of c.rule.body)
        if ((l.k === "pos" || l.k === "neg") && !defined.has(l.atom.pred)) return "undefined";
    }
    for (const c of clauses) {
      if (c.k === "fact" && hasVarOrAnon(c.atom.args)) return "unsafe";
      if (c.k === "rule" && unsafeRule(c.rule)) return "unsafe";
    }
    const es = edges(clauses);
    const adj = new Map<string, string[]>();
    for (const e of es) { if (!adj.has(e.h)) adj.set(e.h, []); adj.get(e.h)!.push(e.q); }
    const reach = (from: string, target: string): boolean => {
      const seen = new Set<string>([from]);
      const stack = [from];
      while (stack.length) {
        const x = stack.pop()!;
        if (x === target) return true;
        for (const y of adj.get(x) ?? []) if (!seen.has(y)) { seen.add(y); stack.push(y); }
      }
      return false;
    };
    for (const e of es) if (e.neg && reach(e.q, e.h)) return "unstratifiable";
    return null;
  },

  stratify(clauses) {
    const s = new Map<string, number>();
    for (const c of clauses) for (const a of atomsOf(c)) s.set(a.pred, 0);
    const es = edges(clauses);
    let changed = true;
    while (changed) {
      changed = false;
      for (const e of es) {
        const need = s.get(e.q)! + (e.neg ? 1 : 0);
        if (s.get(e.h)! < need) { s.set(e.h, need); changed = true; }
      }
    }
    return s;
  },
};
