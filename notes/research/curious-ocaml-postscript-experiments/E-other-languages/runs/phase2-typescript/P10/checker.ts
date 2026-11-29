import type { Atom, CheckerModule, ErrorCategory, Literal, Program, Term } from "./types.ts";

const varsOf = (ts: Term[]): string[] => ts.flatMap((t) => (t.k === "var" ? [t.name] : []));
const hasAnon = (ts: Term[]): boolean => ts.some((t) => t.k === "anon");

function edges(p: Program): { h: string; q: string; neg: boolean }[] {
  const es: { h: string; q: string; neg: boolean }[] = [];
  for (const c of p) {
    if (c.k !== "rule") continue;
    for (const l of c.rule.body) {
      if (l.k === "pos") es.push({ h: c.rule.head.pred, q: l.atom.pred, neg: false });
      else if (l.k === "neg") es.push({ h: c.rule.head.pred, q: l.atom.pred, neg: true });
    }
  }
  return es;
}

function allAtoms(p: Program): Atom[] {
  const out: Atom[] = [];
  for (const c of p) {
    if (c.k === "rule") {
      out.push(c.rule.head);
      for (const l of c.rule.body) if (l.k === "pos" || l.k === "neg") out.push(l.atom);
    } else out.push(c.atom);
  }
  return out;
}

function litTerms(l: Literal): Term[] {
  return l.k === "pos" || l.k === "neg" ? l.atom.args : [l.l, l.r];
}

function arityBad(p: Program): boolean {
  const ar = new Map<string, number>();
  for (const a of allAtoms(p)) {
    const o = ar.get(a.pred);
    if (o === undefined) ar.set(a.pred, a.args.length);
    else if (o !== a.args.length) return true;
  }
  return false;
}

function undef(p: Program): boolean {
  const def = new Set<string>();
  for (const c of p) {
    if (c.k === "fact") def.add(c.atom.pred);
    else if (c.k === "rule") def.add(c.rule.head.pred);
  }
  for (const c of p) {
    if (c.k === "query" && !def.has(c.atom.pred)) return true;
    if (c.k === "rule") for (const l of c.rule.body) if ((l.k === "pos" || l.k === "neg") && !def.has(l.atom.pred)) return true;
  }
  return false;
}

function unsafe(p: Program): boolean {
  for (const c of p) {
    if (c.k === "fact") {
      if (c.atom.args.some((t) => t.k !== "const")) return true;
    } else if (c.k === "rule") {
      const r = c.rule;
      if (hasAnon(r.head.args)) return true;
      const safe = new Set<string>();
      for (const l of r.body) if (l.k === "pos") varsOf(l.atom.args).forEach((v) => safe.add(v));
      const need: string[] = [...varsOf(r.head.args)];
      for (const l of r.body) {
        if (l.k === "eq" || l.k === "neq" || l.k === "lt" || l.k === "le") {
          if (hasAnon([l.l, l.r])) return true;
          need.push(...varsOf([l.l, l.r]));
        } else if (l.k === "neg") need.push(...varsOf(l.atom.args));
      }
      if (need.some((v) => !safe.has(v))) return true;
    }
  }
  return false;
}

function reach(es: { h: string; q: string }[], from: string): Set<string> {
  const adj = new Map<string, string[]>();
  for (const e of es) {
    const l = adj.get(e.h);
    if (l) l.push(e.q); else adj.set(e.h, [e.q]);
  }
  const seen = new Set<string>([from]);
  const stack = [from];
  while (stack.length) {
    const x = stack.pop()!;
    for (const y of adj.get(x) ?? []) if (!seen.has(y)) { seen.add(y); stack.push(y); }
  }
  return seen;
}

function unstrat(p: Program): boolean {
  const es = edges(p);
  const cache = new Map<string, Set<string>>();
  for (const e of es) {
    if (!e.neg) continue;
    let r = cache.get(e.q);
    if (!r) { r = reach(es, e.q); cache.set(e.q, r); }
    if (r.has(e.h)) return true;
  }
  return false;
}

function check(p: Program): ErrorCategory | null {
  if (arityBad(p)) return "arity";
  if (undef(p)) return "undefined";
  if (unsafe(p)) return "unsafe";
  if (unstrat(p)) return "unstratifiable";
  return null;
}

function stratify(p: Program): Map<string, number> {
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
}

export const checker: CheckerModule = { check, stratify };
void litTerms;
