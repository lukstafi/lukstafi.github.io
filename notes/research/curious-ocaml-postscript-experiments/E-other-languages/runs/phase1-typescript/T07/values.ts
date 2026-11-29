import { CompareFn, KeyFn, ShowValueFn, Value } from "./types";

export const compareValues: CompareFn = (a, b) => {
  if (a.kind === "int") {
    if (b.kind === "id") return -1;
    return a.n < b.n ? -1 : a.n > b.n ? 1 : 0;
  }
  if (b.kind === "int") return 1;
  return a.s < b.s ? -1 : a.s > b.s ? 1 : 0; // latin1 chars: code unit order = byte order
};

export const valueKey = (v: Value): string => (v.kind === "int" ? "i" + v.n.toString() : "s" + v.s);

export const tupleKey: KeyFn = (t) => t.map(valueKey).join(",");

export const showValue: ShowValueFn = (v) => (v.kind === "int" ? v.n.toString() : v.s);
