import { Atom, RenderFn, Term, Tuple, Value } from "./types";
import { compareValues, showValue, valueKey } from "./values";

const showTerm = (t: Term): string => (t.kind === "const" ? showValue(t.v) : t.kind === "var" ? t.name : "_");
const showAtom = (a: Atom): string => a.pred + (a.args.length ? "(" + a.args.map(showTerm).join(", ") + ")" : "");

export const render: RenderFn = (p, m) => {
  const lines: string[] = [];
  p.queries.forEach((q, qi) => {
    const cnt = p.counts[qi];
    lines.push("?- " + (cnt ? "count " : "") + showAtom(q) + ".");
    const names: string[] = [];
    for (const t of q.args) if (t.kind === "var" && !names.includes(t.name)) names.push(t.name);
    const tuples = new Map<string, Value[]>();
    let any = false;
    for (const f of (m.get(q.pred) ?? new Map<string, Tuple>()).values()) {
      const env = new Map<string, Value>();
      let ok = true;
      for (let i = 0; i < q.args.length && ok; i++) {
        const t = q.args[i];
        if (t.kind === "const") ok = compareValues(t.v, f[i]) === 0;
        else if (t.kind === "var") {
          const c = env.get(t.name);
          if (c === undefined) env.set(t.name, f[i]); else ok = compareValues(c, f[i]) === 0;
        }
      }
      if (!ok) continue;
      any = true;
      const tup = names.map((n) => env.get(n)!);
      tuples.set(tup.map(valueKey).join("\u0000"), tup);
    }
    if (cnt) { lines.push("count = " + (names.length === 0 ? (any ? 1 : 0) : tuples.size)); return; }
    if (names.length === 0) { lines.push(any ? "yes" : "no"); return; }
    if (tuples.size === 0) { lines.push("no"); return; }
    const sorted = [...tuples.values()].sort((a, b) => {
      for (let i = 0; i < a.length; i++) { const c = compareValues(a[i], b[i]); if (c) return c; }
      return 0;
    });
    for (const t of sorted) lines.push(names.map((n, i) => n + " = " + showValue(t[i])).join(", "));
  });
  return lines.length ? lines.join("\n") + "\n" : "";
};
