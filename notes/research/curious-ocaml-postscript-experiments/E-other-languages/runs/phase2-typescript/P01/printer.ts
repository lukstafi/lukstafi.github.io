import type { Atom, Fact, Model, Printer, Term, Value } from "./interfaces";

const showValue = (v: Value) => (v.k === "int" ? v.n.toString() : v.k === "id" ? v.s : '"' + v.s.replace(/[\\"]/g, "\\$&") + '"');

export function compareValues(a: Value, b: Value): number {
  if (a.k === "int") {
    if (b.k !== "int") return -1;
    return a.n < b.n ? -1 : a.n > b.n ? 1 : 0;
  }
  if (b.k === "int") return 1;
  if (a.k !== b.k) return a.k === "id" ? -1 : 1;
  return a.s < b.s ? -1 : a.s > b.s ? 1 : 0;
}

const showTerm = (t: Term) => (t.k === "const" ? showValue(t.v) : t.k === "var" ? t.name : "_");

export const printer: Printer = {
  compareValues,
  showValue,
  answer(q: Atom, model: Model, count?: boolean): string[] {
    const header = "?- " + (count ? "count " : "") + q.pred + (q.args.length ? "(" + q.args.map(showTerm).join(", ") + ")" : "") + ".";
    const names: string[] = [];
    for (const t of q.args) if (t.k === "var" && !names.includes(t.name)) names.push(t.name);
    const facts: Fact[] = model.get(q.pred) ?? [];
    const tuples: Value[][] = [];
    for (const f of facts) {
      const b = new Map<string, Value>();
      let ok = true;
      for (let i = 0; i < q.args.length && ok; i++) {
        const t = q.args[i];
        if (t.k === "anon") continue;
        if (t.k === "const") { if (compareValues(t.v, f.args[i]) !== 0) ok = false; continue; }
        const cur = b.get(t.name);
        if (cur === undefined) b.set(t.name, f.args[i]);
        else if (compareValues(cur, f.args[i]) !== 0) ok = false;
      }
      if (ok) tuples.push(names.map((n) => b.get(n)!));
    }
    if (count) {
      if (names.length === 0) return [header, "count = " + (tuples.length ? 1 : 0)];
      const keys = new Set(tuples.map((t) => t.map((v) => v.k + (v.k === "int" ? v.n.toString() : v.s)).join("\u0000,")));
      return [header, "count = " + keys.size];
    }
    if (names.length === 0) return [header, tuples.length ? "yes" : "no"];
    if (tuples.length === 0) return [header, "no"];
    tuples.sort((x, y) => {
      for (let i = 0; i < x.length; i++) { const c = compareValues(x[i], y[i]); if (c) return c; }
      return 0;
    });
    const lines = [header];
    let prev: Value[] | null = null;
    for (const t of tuples) {
      if (prev && prev.every((v, i) => compareValues(v, t[i]) === 0)) continue;
      prev = t;
      lines.push(names.map((n, i) => n + " = " + showValue(t[i])).join(", "));
    }
    return lines;
  },
};
