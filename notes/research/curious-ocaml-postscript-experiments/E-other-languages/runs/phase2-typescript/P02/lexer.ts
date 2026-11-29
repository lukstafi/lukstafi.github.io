import { Lexer, Token, ParseError } from "./types";

const isDigit = (c: string) => c >= "0" && c <= "9";
const isLower = (c: string) => c >= "a" && c <= "z";
const isUpper = (c: string) => c >= "A" && c <= "Z";
const isWord = (c: string) => isDigit(c) || isLower(c) || isUpper(c) || c === "_";

export const lexer: Lexer = {
  tokenize(src: string): Token[] {
    const out: Token[] = [];
    let i = 0;
    const n = src.length;
    while (i < n) {
      const c = src[i];
      if (c === " " || c === "\t" || c === "\n" || c === "\r") { i++; continue; }
      if (c === "%") { while (i < n && src[i] !== "\n") i++; continue; }
      if (isDigit(c)) {
        let j = i;
        while (j < n && isDigit(src[j])) j++;
        if (j - i > 18) throw new ParseError("int too long");
        out.push({ t: "int", n: BigInt(src.slice(i, j)) });
        i = j; continue;
      }
      if (isLower(c) || isUpper(c)) {
        let j = i + 1;
        while (j < n && isWord(src[j])) j++;
        const w = src.slice(i, j);
        if (isUpper(c)) out.push({ t: "upper", s: w });
        else if (w === "not") out.push({ t: "not" });
        else if (w === "count") out.push({ t: "count" });
        else out.push({ t: "lower", s: w });
        i = j; continue;
      }
      if (c === "_") {
        if (i + 1 < n && isWord(src[i + 1])) throw new ParseError("bad anon");
        out.push({ t: "anon" }); i++; continue;
      }
      if (c === "(" || c === ")" || c === "," || c === "." || c === "=") {
        out.push({ t: "punct", s: c }); i++; continue;
      }
      if (c === '"') {
        let j = i + 1;
        let s = "";
        for (;;) {
          if (j >= n) throw new ParseError("unterminated string");
          const d = src[j];
          if (d === '"') { j++; break; }
          if (d === "\n") throw new ParseError("unterminated string");
          if (d === "\\") {
            const e = src[j + 1];
            if (e === '"' || e === "\\") { s += e; j += 2; continue; }
            throw new ParseError("bad escape");
          }
          s += d; j++;
        }
        out.push({ t: "str", s }); i = j; continue;
      }
      if (c === "<") {
        if (src[i + 1] === "=") { out.push({ t: "punct", s: "<=" }); i += 2; }
        else { out.push({ t: "punct", s: "<" }); i++; }
        continue;
      }
      if (c === ":" && src[i + 1] === "-") { out.push({ t: "punct", s: ":-" }); i += 2; continue; }
      if (c === "?" && src[i + 1] === "-") { out.push({ t: "punct", s: "?-" }); i += 2; continue; }
      if (c === "!" && src[i + 1] === "=") { out.push({ t: "punct", s: "!=" }); i += 2; continue; }
      throw new ParseError("bad byte");
    }
    return out;
  },
};
