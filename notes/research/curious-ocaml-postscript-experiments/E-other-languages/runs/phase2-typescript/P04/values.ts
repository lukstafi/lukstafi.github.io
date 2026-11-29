import { CompareFn, KeyFn, ShowValueFn, Value } from "./types";

export const compareValues: CompareFn = (a, b) => {
  const rank = (v: Value) => (v.kind === "int" ? 0 : v.kind === "id" ? 1 : 2);
  if (rank(a) !== rank(b)) return rank(a) < rank(b) ? -1 : 1;
  if (a.kind === "int" && b.kind === "int") return a.n < b.n ? -1 : a.n > b.n ? 1 : 0;
  if (a.kind === "int" || b.kind === "int") return 0;
  return a.s < b.s ? -1 : a.s > b.s ? 1 : 0; // latin1 chars: code unit order = byte order
};

export const valueKey = (v: Value): string => (v.kind === "int" ? "i" + v.n.toString() : (v.kind === "id" ? "s" : "t") + v.s);

export const tupleKey: KeyFn = (t) => t.map(valueKey).join(",");

export const showValue: ShowValueFn = (v) => (v.kind === "int" ? v.n.toString() : v.kind === "id" ? v.s : '"' + v.s.replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"');
