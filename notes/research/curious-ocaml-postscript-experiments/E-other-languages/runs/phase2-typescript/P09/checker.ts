import type { CheckerModule } from "./interfaces.js";
import type { Atom, Term } from "./types.js";

const namedVars = (ts: readonly Term[], out: Set<string>) => {
  for (const t of ts) if (t.kind === "var") out.add(t.name);
};
const hasAnon = (ts: readonly Term[]) => ts.some((t) => t.kind === "anon");
const hasVar = (ts: readonly Term[]) => ts.some((t) => t.kind !== "const");

export const check: CheckerModule["check"] = (p) => {
  // arity
  const arity = new Map<string, number>();
  let arityBad = false;
  const see = (a: Atom) => {
    const k = arity.get(a.pred);
    if (k === undefined) arity.set(a.pred, a.args.length);
    else if (k !== a.args.length) arityBad = true;
  };
  for (const c of p) {
    if (c.kind === "query") see(c.atom);
    else {
      see(c.head);
      if (c.kind === "rule") for (const l of c.body) if (l.kind === "pos" || l.kind === "neg") see(l.atom);
    }
  }
  if (arityBad) return "arity";

  // undefined
  const defd = new Set<string>();
  for (const c of p) if (c.kind !== "query") defd.add(c.head.pred);
  for (const c of p) {
    if (c.kind === "query") { if (!defd.has(c.atom.pred)) return "undefined"; }
    else if (c.kind === "rule")
      for (const l of c.body) if ((l.kind === "pos" || l.kind === "neg") && !defd.has(l.atom.pred)) return "undefined";
  }

  // safety
  let unsafe = false;
  for (const c of p) {
    if (c.kind === "fact" && hasVar(c.head.args)) unsafe = true;
    if (c.kind !== "rule") continue;
    if (hasAnon(c.head.args)) unsafe = true;
    const safe = new Set<string>();
    const need = new Set<string>();
    namedVars(c.head.args, need);
    for (const l of c.body) {
      if (l.kind === "pos") namedVars(l.atom.args, safe);
      else if (l.kind === "neg") namedVars(l.atom.args, need);
      else {
        if (hasAnon([l.l, l.r])) unsafe = true;
        namedVars([l.l, l.r], need);
      }
    }
    for (const v of need) if (!safe.has(v)) unsafe = true;
  }
  if (unsafe) return "unsafe";

  // stratification
  const edges = new Map<string, Set<string>>();
  const neg: [string, string][] = [];
  for (const c of p) {
    if (c.kind !== "rule") continue;
    let s = edges.get(c.head.pred);
    if (!s) edges.set(c.head.pred, (s = new Set()));
    for (const l of c.body) {
      if (l.kind === "pos" || l.kind === "neg") {
        s.add(l.atom.pred);
        if (l.kind === "neg") neg.push([c.head.pred, l.atom.pred]);
      }
    }
  }
  const reach = (from: string, to: string): boolean => {
    const seen = new Set<string>([from]);
    const stack = [from];
    while (stack.length) {
      const x = stack.pop()!;
      if (x === to) return true;
      for (const y of edges.get(x) ?? []) if (!seen.has(y)) { seen.add(y); stack.push(y); }
    }
    return false;
  };
  for (const [h, q] of neg) if (reach(q, h)) return "unstratifiable";
  return null;
};
