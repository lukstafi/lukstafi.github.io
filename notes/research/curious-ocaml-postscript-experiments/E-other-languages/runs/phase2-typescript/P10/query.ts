import type { Database, Program, QueryModule, Term, Tuple, Value } from "./types.ts";
import { values } from "./values.ts";

const showTerm = (t: Term): string =>
  t.k === "const" ? values.showValue(t.val) : t.k === "var" ? t.name : "_";

function answerQueries(p: Program, db: Database): string[] {
  const out: string[] = [];
  for (const c of p) {
    if (c.k !== "query") continue;
    const a = c.atom;
    out.push("?- " + (c.count ? "count " : "") + a.pred + (a.args.length ? "(" + a.args.map(showTerm).join(", ") + ")" : "") + ".");
    const names: string[] = [];
    for (const t of a.args) if (t.k === "var" && !names.includes(t.name)) names.push(t.name);
    const rel = db.get(a.pred);
    const tuples = new Map<string, Value[]>();
    for (const f of rel ? rel.tuples : []) {
      const env = new Map<string, Value>();
      let ok = true;
      for (let i = 0; i < a.args.length && ok; i++) {
        const t = a.args[i]!;
        if (t.k === "const") ok = values.compareValues(t.val, f[i]!) === 0;
        else if (t.k === "var") {
          const o = env.get(t.name);
          if (o) ok = values.compareValues(o, f[i]!) === 0; else env.set(t.name, f[i]!);
        }
      }
      if (!ok) continue;
      const tup = names.map((n) => env.get(n)!);
      tuples.set(tup.map(values.valueKey).join("\u0000"), tup);
    }
    if (c.count) { out.push("count = " + (names.length === 0 ? (tuples.size > 0 ? 1 : 0) : tuples.size)); continue; }
    if (tuples.size === 0) { out.push("no"); continue; }
    if (names.length === 0) { out.push("yes"); continue; }
    const rows: Tuple[] = [...tuples.values()].sort((x, y) => {
      for (let i = 0; i < x.length; i++) {
        const c2 = values.compareValues(x[i]!, y[i]!);
        if (c2) return c2;
      }
      return 0;
    });
    for (const r of rows) out.push(names.map((n, i) => n + " = " + values.showValue(r[i]!)).join(", "));
  }
  return out;
}

export const queries: QueryModule = { answerQueries };
