import type { Lexer, Token } from "./interfaces";

const isLower = (c: number) => c >= 97 && c <= 122;
const isUpper = (c: number) => c >= 65 && c <= 90;
const isDigit = (c: number) => c >= 48 && c <= 57;
const isWord = (c: number) => isLower(c) || isUpper(c) || isDigit(c) || c === 95;

export const lexer: Lexer = {
  tokenize(input) {
    const out: Token[] = [];
    const n = input.length;
    let i = 0;
    while (i < n) {
      const c = input[i];
      if (c === 32 || c === 9 || c === 10 || c === 13) { i++; continue; }
      if (c === 37) { while (i < n && input[i] !== 10) i++; continue; }
      if (isLower(c) || isUpper(c)) {
        let j = i + 1;
        while (j < n && isWord(input[j])) j++;
        const s = String.fromCharCode(...input.subarray(i, j));
        if (isUpper(c)) out.push({ t: "upper", s });
        else if (s === "not") out.push({ t: "not" });
        else if (s === "count") out.push({ t: "count" });
        else out.push({ t: "lower", s });
        i = j; continue;
      }
      if (c === 95) {
        if (i + 1 < n && isWord(input[i + 1])) return null;
        out.push({ t: "anon" }); i++; continue;
      }
      if (isDigit(c)) {
        let j = i;
        while (j < n && isDigit(input[j])) j++;
        if (j - i > 18) return null;
        out.push({ t: "int", n: BigInt(String.fromCharCode(...input.subarray(i, j))) });
        i = j; continue;
      }
      if (c === 34) {
        let j = i + 1, s = "";
        for (;;) {
          if (j >= n) return null;
          const d = input[j];
          if (d === 10) return null;
          if (d === 34) break;
          if (d === 92) {
            const e = input[j + 1];
            if (e !== 34 && e !== 92) return null;
            s += String.fromCharCode(e); j += 2; continue;
          }
          s += String.fromCharCode(d); j++;
        }
        out.push({ t: "str", s });
        i = j + 1; continue;
      }
      if (c === 60) {
        if (input[i + 1] === 61) { out.push({ t: "<=" }); i += 2; } else { out.push({ t: "<" }); i++; }
        continue;
      }
      if (c === 40) { out.push({ t: "(" }); i++; continue; }
      if (c === 41) { out.push({ t: ")" }); i++; continue; }
      if (c === 44) { out.push({ t: "," }); i++; continue; }
      if (c === 46) { out.push({ t: "." }); i++; continue; }
      if (c === 61) { out.push({ t: "=" }); i++; continue; }
      if (c === 58 && input[i + 1] === 45) { out.push({ t: ":-" }); i += 2; continue; }
      if (c === 63 && input[i + 1] === 45) { out.push({ t: "?-" }); i += 2; continue; }
      if (c === 33 && input[i + 1] === 61) { out.push({ t: "!=" }); i += 2; continue; }
      return null;
    }
    return out;
  },
};
