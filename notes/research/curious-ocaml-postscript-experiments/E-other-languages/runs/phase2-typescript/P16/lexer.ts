import { Lex } from "./interfaces";
import { Token } from "./types";

export class ParseError extends Error {}

const isLower = (c: number) => c >= 97 && c <= 122;
const isUpper = (c: number) => c >= 65 && c <= 90;
const isDigit = (c: number) => c >= 48 && c <= 57;
const isAlnum = (c: number) => isLower(c) || isUpper(c) || isDigit(c) || c === 95;

export const lex: Lex = (src) => {
  const toks: Token[] = [];
  let i = 0;
  const n = src.length;
  while (i < n) {
    const c = src[i];
    if (c === 32 || c === 9 || c === 10 || c === 13) { i++; continue; }
    if (c === 37) { while (i < n && src[i] !== 10) i++; continue; }
    if (isLower(c) || isUpper(c)) {
      let j = i + 1;
      while (j < n && isAlnum(src[j])) j++;
      const s = Buffer.from(src.subarray(i, j)).toString("latin1");
      if (isUpper(c)) toks.push({ k: "upper", s });
      else if (s === "not") toks.push({ k: "not" });
      else if (s === "count") toks.push({ k: "count" });
      else toks.push({ k: "lower", s });
      i = j; continue;
    }
    if (c === 95) {
      if (i + 1 < n && isAlnum(src[i + 1])) throw new ParseError("bad _");
      toks.push({ k: "anon" }); i++; continue;
    }
    if (isDigit(c)) {
      let j = i;
      while (j < n && isDigit(src[j])) j++;
      if (j - i > 18) throw new ParseError("int too long");
      toks.push({ k: "int", n: BigInt(Buffer.from(src.subarray(i, j)).toString("latin1")) });
      i = j; continue;
    }
    if (c === 34) {
      let j = i + 1;
      const bytes: number[] = [];
      for (;;) {
        if (j >= n || src[j] === 10) throw new ParseError("unterminated string");
        const b = src[j];
        if (b === 34) break;
        if (b === 92) {
          const e = j + 1 < n ? src[j + 1] : -1;
          if (e !== 34 && e !== 92) throw new ParseError("bad escape");
          bytes.push(e); j += 2; continue;
        }
        bytes.push(b); j++;
      }
      toks.push({ k: "str", s: Buffer.from(bytes).toString("latin1") });
      i = j + 1; continue;
    }
    const d = i + 1 < n ? src[i + 1] : -1;
    if (c === 40) toks.push({ k: "punct", s: "(" });
    else if (c === 41) toks.push({ k: "punct", s: ")" });
    else if (c === 44) toks.push({ k: "punct", s: "," });
    else if (c === 46) toks.push({ k: "punct", s: "." });
    else if (c === 61) toks.push({ k: "punct", s: "=" });
    else if (c === 60) { if (d === 61) { toks.push({ k: "punct", s: "<=" }); i += 2; continue; } toks.push({ k: "punct", s: "<" }); }
    else if (c === 58 && d === 45) { toks.push({ k: "punct", s: ":-" }); i += 2; continue; }
    else if (c === 63 && d === 45) { toks.push({ k: "punct", s: "?-" }); i += 2; continue; }
    else if (c === 33 && d === 61) { toks.push({ k: "punct", s: "!=" }); i += 2; continue; }
    else throw new ParseError("bad byte");
    i++;
  }
  return toks;
};
