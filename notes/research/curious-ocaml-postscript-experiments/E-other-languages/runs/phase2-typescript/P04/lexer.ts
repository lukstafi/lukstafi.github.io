import { LexFn, StaticError, Token } from "./types";

const isDigit = (c: string) => c >= "0" && c <= "9";
const isLower = (c: string) => c >= "a" && c <= "z";
const isUpper = (c: string) => c >= "A" && c <= "Z";
const isWord = (c: string) => isDigit(c) || isLower(c) || isUpper(c) || c === "_";

export const lex: LexFn = (src) => {
  const out: Token[] = [];
  const bad = () => new StaticError("parse");
  let i = 0;
  const n = src.length;
  while (i < n) {
    const c = src[i];
    if (c === " " || c === "\t" || c === "\n" || c === "\r") { i++; continue; }
    if (c === "%") { while (i < n && src[i] !== "\n") i++; continue; }
    if (c === "(" || c === ")" || c === "," || c === ".") { out.push({ t: c }); i++; continue; }
    if (c === ":") { if (src[i + 1] === "-") { out.push({ t: ":-" }); i += 2; continue; } throw bad(); }
    if (c === "?") { if (src[i + 1] === "-") { out.push({ t: "?-" }); i += 2; continue; } throw bad(); }
    if (c === "!") { if (src[i + 1] === "=") { out.push({ t: "!=" }); i += 2; continue; } throw bad(); }
    if (c === "<") { if (src[i + 1] === "=") { out.push({ t: "<=" }); i += 2; } else { out.push({ t: "<" }); i++; } continue; }
    if (c === '"') {
      let j = i + 1, s = "";
      for (;;) {
        if (j >= n) throw bad();
        const d = src[j];
        if (d === '"') break;
        if (d === "\n") throw bad();
        if (d === "\\") {
          const e = src[j + 1];
          if (e !== '"' && e !== "\\") throw bad();
          s += e; j += 2; continue;
        }
        s += d; j++;
      }
      out.push({ t: "string", s }); i = j + 1; continue;
    }
    if (c === "=") { out.push({ t: "=" }); i++; continue; }
    if (c === "_") {
      if (i + 1 < n && isWord(src[i + 1])) throw bad();
      out.push({ t: "anon" }); i++; continue;
    }
    if (isDigit(c)) {
      let j = i;
      while (j < n && isDigit(src[j])) j++;
      if (j - i > 18) throw bad();
      out.push({ t: "int", n: BigInt(src.slice(i, j)) });
      i = j; continue;
    }
    if (isLower(c) || isUpper(c)) {
      let j = i + 1;
      while (j < n && isWord(src[j])) j++;
      const s = src.slice(i, j);
      out.push(isUpper(c) ? { t: "upper", s } : s === "not" ? { t: "not", s } : s === "count" ? { t: "count" } : { t: "lower", s });
      i = j; continue;
    }
    throw bad();
  }
  return out;
};
