import { Checker, Program, Atom, Term, ErrorCategory, Literal } from "./types";

function allAtoms(p: Program): Atom[] {
  const r: Atom[] = [];
  for (const c of p) {
    if (c.k === "rule") {
      r.push(c.head);
      for (const l of c.body) if (l.k === "pos" || l.k === "neg") r.push(l.atom);
    } else r.push(c.atom);
  }
  return r;
}

const hasAnon = (ts: Term[]) => ts.some(t => t.k === "anon");
function vars(ts: Term[], into: Set<string>) {
  for (const t of ts) if (t.k === "var") into.add(t.name);
}

function arityBad(p: Program): boolean {
  const m = new Map<string, number>();
  for (const a of allAtoms(p)) {
    const n = m.get(a.pred);
    if (n === undefined) m.set(a.pred, a.args.length);
    else if (n !== a.args.length) return true;
  }
  return false;
}

function undef(p: Program): boolean {
  const def = new Set<string>();
  for (const c of p) {
    if (c.k === "fact") def.add(c.atom.pred);
    else if (c.k === "rule") def.add(c.head.pred);
  }
  for (const c of p) {
    if (c.k === "query" && !def.has(c.atom.pred)) return true;
    if (c.k === "rule")
      for (const l of c.body)
        if ((l.k === "pos" || l.k === "neg") && !def.has(l.atom.pred)) return true;
  }
  return false;
}

function unsafe(p: Program): boolean {
  for (const c of p) {
    if (c.k === "fact" && c.atom.args.some(t => t.k !== "const")) return true;
    if (c.k !== "rule") continue;
    if (hasAnon(c.head.args)) return true;
    const safe = new Set<string>();
    const need = new Set<string>();
    vars(c.head.args, need);
    for (const l of c.body as Literal[]) {
      if (l.k === "pos") vars(l.atom.args, safe);
      else if (l.k === "neg") vars(l.atom.args, need);
      else {
        if (hasAnon([l.l, l.r])) return true;
        vars([l.l, l.r], need);
      }
    }
    for (const v of need) if (!safe.has(v)) return true;
  }
  return false;
}

interface Edge { h: string; q: string; neg: boolean }
function edges(p: Program): Edge[] {
  const r: Edge[] = [];
  for (const c of p) if (c.k === "rule")
    for (const l of c.body) if (l.k === "pos" || l.k === "neg")
      r.push({ h: c.head.pred, q: l.atom.pred, neg: l.k === "neg" });
  return r;
}

function unstrat(p: Program): boolean {
  const es = edges(p);
  const adj = new Map<string, string[]>();
  for (const e of es) {
    if (!adj.has(e.h)) adj.set(e.h, []);
    adj.get(e.h)!.push(e.q);
  }
  for (const e of es) {
    if (!e.neg) continue;
    // can h be reached from q?
    const seen = new Set<string>([e.q]);
    const st = [e.q];
    while (st.length) {
      const x = st.pop()!;
      for (const y of adj.get(x) ?? []) if (!seen.has(y)) { seen.add(y); st.push(y); }
    }
    if (seen.has(e.h)) return true;
  }
  return false;
}

export const checker: Checker = {
  check(p: Program): ErrorCategory | null {
    if (arityBad(p)) return "arity";
    if (undef(p)) return "undefined";
    if (unsafe(p)) return "unsafe";
    if (unstrat(p)) return "unstratifiable";
    return null;
  },
  stratify(p: Program): Map<string, number> {
    const s = new Map<string, number>();
    for (const a of allAtoms(p)) s.set(a.pred, 0);
    const es = edges(p);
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
