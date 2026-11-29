import { AnswerQuery, Atom, CompareValues, Model, ShowValue, Term, Value } from "./types";

export const compareValues: CompareValues = (a, b) => {
  if (a.k === "int") {
    if (b.k !== "int") return -1;
    return a.n < b.n ? -1 : a.n > b.n ? 1 : 0;
  }
  if (b.k === "int") return 1;
  return a.s < b.s ? -1 : a.s > b.s ? 1 : 0; // ASCII only: code-unit order is byte order
};

export const showValue: ShowValue = (v) => (v.k === "int" ? v.n.toString() : v.s);

const showTerm = (t: Term): string =>
  t.k === "const" ? showValue(t.v) : t.k === "var" ? t.name : "_";

export const answerQuery: AnswerQuery = (q: Atom, m: Model) => {
  const header =
    "?- " + q.pred + (q.args.length ? "(" + q.args.map(showTerm).join(", ") + ")" : "") + ".\n";
  const vars: string[] = [];
  for (const t of q.args) if (t.k === "var" && !vars.includes(t.name)) vars.push(t.name);
  const tuples: Value[][] = [];
  const seen = new Set<string>();
  for (const row of m.get(q.pred) ?? []) {
    const env = new Map<string, Value>();
    let ok = true;
    for (let i = 0; i < q.args.length && ok; i++) {
      const t = q.args[i], v = row[i];
      if (t.k === "const") ok = compareValues(t.v, v) === 0;
      else if (t.k === "var") {
        const o = env.get(t.name);
        if (o === undefined) env.set(t.name, v);
        else ok = compareValues(o, v) === 0;
      }
    }
    if (!ok) continue;
    const tup = vars.map((x) => env.get(x)!);
    const key = tup.map((v) => (v.k === "int" ? "i" : "s") + showValue(v)).join(",");
    if (!seen.has(key)) { seen.add(key); tuples.push(tup); }
  }
  if (tuples.length === 0) return header + "no\n";
  if (vars.length === 0) return header + "yes\n";
  tuples.sort((a, b) => {
    for (let i = 0; i < a.length; i++) {
      const c = compareValues(a[i], b[i]);
      if (c !== 0) return c;
    }
    return 0;
  });
  return (
    header +
    tuples.map((t) => t.map((v, i) => vars[i] + " = " + showValue(v)).join(", ") + "\n").join("")
  );
};
