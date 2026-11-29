import { Printer, Program, Fact, Value, Term, Atom } from "./types";
import { keyOf } from "./evaluator";

const compareValues = (a: Value, b: Value): number => {
  if (a.k === "int") {
    if (b.k !== "int") return -1;
    return a.n < b.n ? -1 : a.n > b.n ? 1 : 0;
  }
  if (b.k === "int") return 1;
  return a.s < b.s ? -1 : a.s > b.s ? 1 : 0;
};
const showValue = (v: Value): string => (v.k === "int" ? v.n.toString() : v.s);
const showTerm = (t: Term): string =>
  t.k === "const" ? showValue(t.v) : t.k === "var" ? t.name : "_";
const showAtom = (a: Atom): string =>
  a.args.length === 0 ? a.pred : a.pred + "(" + a.args.map(showTerm).join(", ") + ")";

export const printer: Printer = {
  compareValues,
  showValue,
  answers(p: Program, model: Map<string, Fact[]>): string {
    const out: string[] = [];
    for (const c of p) {
      if (c.k !== "query") continue;
      const a = c.atom;
      out.push("?- " + showAtom(a) + ".");
      const names: string[] = [];
      for (const t of a.args) if (t.k === "var" && !names.includes(t.name)) names.push(t.name);
      const tuples = new Map<string, Value[]>();
      for (const f of model.get(a.pred) ?? []) {
        const env = new Map<string, Value>();
        let ok = true;
        for (let i = 0; i < a.args.length && ok; i++) {
          const t = a.args[i];
          if (t.k === "const") ok = keyOf(t.v) === keyOf(f.vals[i]);
          else if (t.k === "var") {
            const cur = env.get(t.name);
            if (cur === undefined) env.set(t.name, f.vals[i]);
            else ok = keyOf(cur) === keyOf(f.vals[i]);
          }
        }
        if (!ok) continue;
        const tup = names.map(n => env.get(n)!);
        tuples.set(tup.map(keyOf).join(","), tup);
      }
      if (tuples.size === 0) { out.push("no"); continue; }
      if (names.length === 0) { out.push("yes"); continue; }
      const sorted = [...tuples.values()].sort((x, y) => {
        for (let i = 0; i < x.length; i++) {
          const d = compareValues(x[i], y[i]);
          if (d !== 0) return d;
        }
        return 0;
      });
      for (const tup of sorted)
        out.push(names.map((n, i) => n + " = " + showValue(tup[i])).join(", "));
    }
    return out.length ? out.join("\n") + "\n" : "";
  },
};
