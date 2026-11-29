import { Analyze, Stratify } from "./interfaces";
import { Atom, Term } from "./types";

const atomsOf = (prog: Parameters<Analyze>[0]): Atom[] => {
  const r: Atom[] = [];
  for (const c of prog) {
    if (c.k === "fact" || c.k === "query") r.push(c.atom);
    else {
      r.push(c.head);
      for (const l of c.body) if (l.k !== "cmp") r.push(l.atom);
    }
  }
  return r;
};

const varsOf = (ts: Term[], out: Set<string>, anon: { v: boolean }) => {
  for (const t of ts) {
    if (t.k === "var") out.add(t.name);
    else if (t.k === "anon") anon.v = true;
  }
};

interface Edge { h: string; q: string; neg: boolean }
const edgesOf = (prog: Parameters<Analyze>[0]): Edge[] => {
  const es: Edge[] = [];
  for (const c of prog) {
    if (c.k !== "rule") continue;
    for (const l of c.body) if (l.k !== "cmp") es.push({ h: c.head.pred, q: l.atom.pred, neg: l.k === "neg" });
  }
  return es;
};

const reaches = (adj: Map<string, string[]>, from: string, to: string): boolean => {
  const seen = new Set<string>([from]);
  const stack = [from];
  while (stack.length) {
    const x = stack.pop()!;
    if (x === to) return true;
    for (const y of adj.get(x) ?? []) if (!seen.has(y)) { seen.add(y); stack.push(y); }
  }
  return false;
};

export const analyze: Analyze = (prog) => {
  const ar = new Map<string, number>();
  for (const a of atomsOf(prog)) {
    const prev = ar.get(a.pred);
    if (prev === undefined) ar.set(a.pred, a.args.length);
    else if (prev !== a.args.length) return "arity";
  }
  const defined = new Set<string>();
  for (const c of prog) {
    if (c.k === "fact") defined.add(c.atom.pred);
    else if (c.k === "rule") defined.add(c.head.pred);
  }
  for (const c of prog) {
    if (c.k === "query") { if (!defined.has(c.atom.pred)) return "undefined"; }
    else if (c.k === "rule") {
      for (const l of c.body) if (l.k !== "cmp" && !defined.has(l.atom.pred)) return "undefined";
    }
  }
  for (const c of prog) {
    if (c.k === "fact") {
      if (c.atom.args.some((t) => t.k !== "const")) return "unsafe";
    } else if (c.k === "rule") {
      if (c.head.args.some((t) => t.k === "anon")) return "unsafe";
      const posVars = new Set<string>();
      const need = new Set<string>();
      const dummy = { v: false };
      varsOf(c.head.args, need, dummy);
      for (const l of c.body) {
        if (l.k === "pos") varsOf(l.atom.args, posVars, dummy);
        else if (l.k === "neg") varsOf(l.atom.args, need, dummy);
        else {
          const an = { v: false };
          varsOf([l.l, l.r], need, an);
          if (an.v) return "unsafe";
        }
      }
      for (const v of need) if (!posVars.has(v)) return "unsafe";
    }
  }
  const es = edgesOf(prog);
  const adj = new Map<string, string[]>();
  for (const e of es) {
    if (!adj.has(e.h)) adj.set(e.h, []);
    adj.get(e.h)!.push(e.q);
  }
  for (const e of es) if (e.neg && reaches(adj, e.q, e.h)) return "unstratifiable";
  return null;
};

export const stratify: Stratify = (prog) => {
  const s = new Map<string, number>();
  for (const a of atomsOf(prog)) s.set(a.pred, 0);
  const es = edgesOf(prog);
  let changed = true;
  while (changed) {
    changed = false;
    for (const e of es) {
      const need = s.get(e.q)! + (e.neg ? 1 : 0);
      if (s.get(e.h)! < need) { s.set(e.h, need); changed = true; }
    }
  }
  return s;
};
