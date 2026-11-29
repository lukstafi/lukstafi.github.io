import { ParseError } from "./types.ts";
import type { LexerModule, Token } from "./types.ts";

const isLower = (c: string) => c >= "a" && c <= "z";
const isUpper = (c: string) => c >= "A" && c <= "Z";
const isDigit = (c: string) => c >= "0" && c <= "9";
const isWord = (c: string) => isLower(c) || isUpper(c) || isDigit(c) || c === "_";

function tokenize(src: string): Token[] {
  const out: Token[] = [];
  let i = 0;
  const n = src.length;
  while (i < n) {
    const c = src[i]!;
    if (c === " " || c === "\t" || c === "\n" || c === "\r") { i++; continue; }
    if (c === "%") {
      while (i < n && src[i] !== "\n") i++;
      continue;
    }
    if (isLower(c) || isUpper(c) || isDigit(c) || c === "_") {
      let j = i + 1;
      if (c === "_") {
        if (j < n && isWord(src[j]!)) throw new ParseError("bad _");
        out.push({ k: "anon" });
        i = j;
        continue;
      }
      if (isDigit(c)) {
        while (j < n && isDigit(src[j]!)) j++;
        if (j - i > 18) throw new ParseError("int too long");
        out.push({ k: "int", v: BigInt(src.slice(i, j)) });
        i = j;
        continue;
      }
      while (j < n && isWord(src[j]!)) j++;
      const w = src.slice(i, j);
      if (isUpper(c)) out.push({ k: "upper", s: w });
      else if (w === "not") out.push({ k: "not" });
      else out.push({ k: "lower", s: w });
      i = j;
      continue;
    }
    if (c === "(" || c === ")" || c === "," || c === "." || c === "=") {
      out.push({ k: c });
      i++;
      continue;
    }
    if (c === ":" && src[i + 1] === "-") { out.push({ k: ":-" }); i += 2; continue; }
    if (c === "?" && src[i + 1] === "-") { out.push({ k: "?-" }); i += 2; continue; }
    if (c === "!" && src[i + 1] === "=") { out.push({ k: "!=" }); i += 2; continue; }
    throw new ParseError("bad byte");
  }
  return out;
}

export const lexer: LexerModule = { tokenize };
