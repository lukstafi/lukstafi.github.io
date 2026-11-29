import type { Relation, Tuple, Value, ValueModule } from "./types.ts";

function compareValues(a: Value, b: Value): number {
  const rank = (v: Value): number => (v.k === "int" ? 0 : v.k === "id" ? 1 : 2);
  if (a.k === "int" && b.k === "int") return a.v < b.v ? -1 : a.v > b.v ? 1 : 0;
  if (a.k !== b.k) return rank(a) - rank(b);
  if (a.k === "int" || b.k === "int") return 0;
  return a.s < b.s ? -1 : a.s > b.s ? 1 : 0;
}
function valueKey(v: Value): string {
  return v.k === "int" ? "i" + v.v.toString() : v.k === "id" ? "s" + v.s : "t" + v.s.length + ":" + v.s;
}
function showValue(v: Value): string {
  return v.k === "int" ? v.v.toString() : v.k === "id" ? v.s : '"' + v.s.replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';
}
function tupleKey(t: Tuple): string {
  return t.map(valueKey).join("\u0000");
}

class Rel implements Relation {
  tuples: Tuple[] = [];
  private keys = new Set<string>();
  private cols: Map<string, Tuple[]>[];
  constructor(arity: number) {
    this.cols = [];
    for (let i = 0; i < arity; i++) this.cols.push(new Map());
  }
  add(t: Tuple): boolean {
    const k = tupleKey(t);
    if (this.keys.has(k)) return false;
    this.keys.add(k);
    this.tuples.push(t);
    for (let i = 0; i < t.length; i++) {
      const ck = valueKey(t[i]!);
      const l = this.cols[i]!.get(ck);
      if (l) l.push(t); else this.cols[i]!.set(ck, [t]);
    }
    return true;
  }
  has(t: Tuple): boolean {
    return this.keys.has(tupleKey(t));
  }
  lookup(pattern: (Value | null)[]): Tuple[] {
    let best: Tuple[] | null = null;
    for (let i = 0; i < pattern.length; i++) {
      const p = pattern[i];
      if (p) {
        const l = this.cols[i]!.get(valueKey(p)) ?? [];
        if (best === null || l.length < best.length) best = l;
      }
    }
    if (best === null) return this.tuples;
    return best.filter((t) => pattern.every((p, i) => p === null || valueKey(p) === valueKey(t[i]!)));
  }
}

export const values: ValueModule = {
  compareValues,
  valueKey,
  showValue,
  newRelation: (arity: number) => new Rel(arity),
};
