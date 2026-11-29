import type { ValuesModule } from "./interfaces.js";
import type { Value } from "./types.js";

export const valueKey: ValuesModule["valueKey"] = (v) =>
  v.kind === "int" ? "i" + v.n.toString() : "s" + v.name;

export const showValue: ValuesModule["showValue"] = (v) =>
  v.kind === "int" ? v.n.toString() : v.name;

export const equalValues: ValuesModule["equalValues"] = (a, b) =>
  a.kind === "int" ? b.kind === "int" && a.n === b.n : b.kind === "id" && a.name === b.name;

export const compareValues: ValuesModule["compareValues"] = (a: Value, b: Value) => {
  if (a.kind === "int") {
    if (b.kind === "int") return a.n < b.n ? -1 : a.n > b.n ? 1 : 0;
    return -1;
  }
  if (b.kind === "int") return 1;
  // identifiers are ASCII, so code-unit comparison equals byte comparison
  return a.name < b.name ? -1 : a.name > b.name ? 1 : 0;
};
