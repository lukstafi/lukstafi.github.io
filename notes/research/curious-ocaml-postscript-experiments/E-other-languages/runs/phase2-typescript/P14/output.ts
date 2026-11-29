import type { Program, Model, Atom, Value, Tuple, Term } from "./types.ts";
import type { OutputModule } from "./interfaces.ts";

function compareValues(a: Value, b: Value): number {
  const ra = a.k === "int" ? 0 : a.k === "id" ? 1 : 2;
  const rb = b.k === "int" ? 0 : b.k === "id" ? 1 : 2;
  if (ra !== rb) return ra < rb ? -1 : 1;
  if (a.k === "int" && b.k === "int") return a.n < b.n ? -1 : a.n > b.n ? 1 : 0;
  const x = (a as { s: string }).s, y = (b as { s: string }).s;
  return x < y ? -1 : x > y ? 1 : 0;
}

const showValue = (v: Value): string =>
  v.k === "id" ? v.s : v.k === "str" ? '"' + v.s.replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"' : v.n.toString();
const showTerm = (t: Term): string =>
  t.k === "const" ? showValue(t.v) : t.k === "var" ? t.name : "_";

function showAtom(a: Atom): string {
  return a.args.length ? `${a.pred}(${a.args.map(showTerm).join(", ")})` : a.pred;
}

const tupleKey = (t: Tuple): string =>
  t.map((v) => (v.k === "id" ? "a" + v.s : v.k === "str" ? "s" + v.s : "#" + v.n.toString())).join(",");

function answer(p: Program, m: Model): string {
  let out = "";
  for (let qi = 0; qi < p.queries.length; qi++) {
    const q = p.queries[qi];
    const isCount = p.counts[qi];
    out += isCount ? `?- count ${showAtom(q)}.\n` : `?- ${showAtom(q)}.\n`;
    const names: string[] = [];
    for (const t of q.args) if (t.k === "var" && !names.includes(t.name)) names.push(t.name);
    const found = new Map<string, Tuple>();
    for (const f of m.get(q.pred)?.values() ?? []) {
      const env = new Map<string, Value>();
      let ok = true;
      for (let i = 0; i < q.args.length && ok; i++) {
        const t = q.args[i];
        if (t.k === "const") {
          ok = compareValues(t.v, f[i]) === 0;
        } else if (t.k === "var") {
          const cur = env.get(t.name);
          if (cur === undefined) env.set(t.name, f[i]);
          else ok = compareValues(cur, f[i]) === 0;
        }
      }
      if (!ok) continue;
      const tup = names.map((n) => env.get(n)!);
      found.set(tupleKey(tup), tup);
    }
    if (isCount) { out += `count = ${names.length === 0 ? (found.size > 0 ? 1 : 0) : found.size}\n`; continue; }
    if (found.size === 0) { out += "no\n"; continue; }
    if (names.length === 0) { out += "yes\n"; continue; }
    const rows = [...found.values()].sort((x, y) => {
      for (let i = 0; i < x.length; i++) {
        const c = compareValues(x[i], y[i]);
        if (c) return c;
      }
      return 0;
    });
    for (const r of rows) out += r.map((v, i) => `${names[i]} = ${showValue(v)}`).join(", ") + "\n";
  }
  return out;
}

export const output: OutputModule = { answer, compareValues, showAtom, tupleKey };
