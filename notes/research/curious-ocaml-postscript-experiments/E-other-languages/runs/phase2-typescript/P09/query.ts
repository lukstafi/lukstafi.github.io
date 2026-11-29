import type { QueryModule } from "./interfaces.js";
import type { Tuple, Value } from "./types.js";
import { compareValues, equalValues, showValue, valueKey } from "./values.js";

export const answer: QueryModule["answer"] = (q, m, count) => {
  const showTerm = (t: (typeof q.args)[number]): string =>
    t.kind === "const" ? showValue(t.v) : t.kind === "var" ? t.name : "_";
  const header =
    "?- " + (count ? "count " : "") + q.pred + (q.args.length ? "(" + q.args.map(showTerm).join(", ") + ")" : "") + ".";
  const names: string[] = [];
  for (const t of q.args) if (t.kind === "var" && !names.includes(t.name)) names.push(t.name);
  const seen = new Set<string>();
  const results: Value[][] = [];
  for (const f of m.get(q.pred) ?? []) {
    const env = new Map<string, Value>();
    let ok = true;
    for (let i = 0; i < q.args.length && ok; i++) {
      const t = q.args[i]!, v = f[i]!;
      if (t.kind === "const") ok = equalValues(t.v, v);
      else if (t.kind === "var") {
        const cur = env.get(t.name);
        if (cur === undefined) env.set(t.name, v);
        else ok = equalValues(cur, v);
      }
    }
    if (!ok) continue;
    const tup = names.map((n) => env.get(n)!);
    const key = tup.map(valueKey).join(",");
    if (!seen.has(key)) { seen.add(key); results.push(tup); }
  }
  if (count) return [header, "count = " + (names.length === 0 ? (results.length ? 1 : 0) : results.length)];
  if (names.length === 0) return [header, results.length ? "yes" : "no"];
  if (results.length === 0) return [header, "no"];
  const cmp = (a: Tuple, b: Tuple) => {
    for (let i = 0; i < a.length; i++) {
      const c = compareValues(a[i]!, b[i]!);
      if (c) return c;
    }
    return 0;
  };
  results.sort(cmp);
  return [header, ...results.map((r) => names.map((n, i) => n + " = " + showValue(r[i]!)).join(", "))];
};
