import type { ValuesModule } from "./interfaces.js";
import type { Value } from "./types.js";

export const valueKey: ValuesModule["valueKey"] = (v) =>
  v.kind === "int" ? "i" + v.n.toString() : v.kind === "str" ? "t" + v.s : "s" + v.name;

export const showValue: ValuesModule["showValue"] = (v) =>
  v.kind === "int" ? v.n.toString() : v.kind === "str" ? "\"" + v.s.replace(/\\/g, "\\\\").replace(/"/g, "\\\"") + "\"" : v.name;

export const equalValues: ValuesModule["equalValues"] = (a, b) =>
  a.kind === "int" ? b.kind === "int" && a.n === b.n
  : a.kind === "str" ? b.kind === "str" && a.s === b.s
  : b.kind === "id" && a.name === b.name;

const rank = (v: Value) => (v.kind === "int" ? 0 : v.kind === "id" ? 1 : 2);
export const compareValues: ValuesModule["compareValues"] = (a: Value, b: Value) => {
  const ra = rank(a), rb = rank(b);
  if (ra !== rb) return ra < rb ? -1 : 1;
  if (a.kind === "int" && b.kind === "int") return a.n < b.n ? -1 : a.n > b.n ? 1 : 0;
  const x = a.kind === "int" ? "" : a.kind === "str" ? a.s : a.name;
  const y = b.kind === "int" ? "" : b.kind === "str" ? b.s : b.name;
  return x < y ? -1 : x > y ? 1 : 0;
};
