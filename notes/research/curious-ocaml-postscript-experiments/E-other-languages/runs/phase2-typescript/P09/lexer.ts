import type { LexerModule } from "./interfaces.js";
import { ParseError } from "./types.js";
import type { Token } from "./types.js";

const isLower = (c: number) => c >= 97 && c <= 122;
const isUpper = (c: number) => c >= 65 && c <= 90;
const isDigit = (c: number) => c >= 48 && c <= 57;
const isWord = (c: number) => isLower(c) || isUpper(c) || isDigit(c) || c === 95;

export const tokenize: LexerModule["tokenize"] = (input) => {
  const out: Token[] = [];
  const n = input.length;
  let i = 0;
  const slice = (a: number, b: number) => String.fromCharCode(...input.subarray(a, b));
  while (i < n) {
    const c = input[i]!;
    if (c === 32 || c === 9 || c === 10 || c === 13) { i++; continue; }
    if (c === 37) { while (i < n && input[i] !== 10) i++; continue; }
    if (isLower(c) || isUpper(c)) {
      let j = i + 1;
      while (j < n && isWord(input[j]!)) j++;
      const text = slice(i, j);
      const kind = isUpper(c) ? "UPPER" : text === "not" ? "not" : text === "count" ? "count" : "LOWER";
      out.push({ kind, text });
      i = j;
    } else if (c === 95) {
      if (i + 1 < n && isWord(input[i + 1]!)) throw new ParseError("bad _");
      out.push({ kind: "ANON", text: "_" });
      i++;
    } else if (isDigit(c)) {
      let j = i + 1;
      while (j < n && isDigit(input[j]!)) j++;
      if (j - i > 18) throw new ParseError("int too long");
      out.push({ kind: "INT", text: slice(i, j) });
      i = j;
    } else if (c === 34) {
      let j = i + 1;
      let s = "";
      for (;;) {
        if (j >= n) throw new ParseError("unterminated string");
        const d = input[j]!;
        if (d === 34) break;
        if (d === 10) throw new ParseError("unterminated string");
        if (d === 92) {
          const e = input[j + 1];
          if (e === 34 || e === 92) { s += String.fromCharCode(e); j += 2; continue; }
          throw new ParseError("bad escape");
        }
        s += String.fromCharCode(d);
        j++;
      }
      out.push({ kind: "STRING", text: s });
      i = j + 1;
    } else if (c === 60) {
      if (input[i + 1] === 61) { out.push({ kind: "<=", text: "<=" }); i += 2; }
      else { out.push({ kind: "<", text: "<" }); i++; }
    } else if (c === 40) { out.push({ kind: "(", text: "(" }); i++; }
    else if (c === 41) { out.push({ kind: ")", text: ")" }); i++; }
    else if (c === 44) { out.push({ kind: ",", text: "," }); i++; }
    else if (c === 46) { out.push({ kind: ".", text: "." }); i++; }
    else if (c === 61) { out.push({ kind: "=", text: "=" }); i++; }
    else if (c === 58 && input[i + 1] === 45) { out.push({ kind: ":-", text: ":-" }); i += 2; }
    else if (c === 63 && input[i + 1] === 45) { out.push({ kind: "?-", text: "?-" }); i += 2; }
    else if (c === 33 && input[i + 1] === 61) { out.push({ kind: "!=", text: "!=" }); i += 2; }
    else throw new ParseError("bad byte");
  }
  return out;
};
