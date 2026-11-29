"""Lexer."""
from dtypes import ParseError, Token, TokKind

_LOWER = set(range(ord("a"), ord("z") + 1))
_UPPER = set(range(ord("A"), ord("Z") + 1))
_DIGIT = set(range(ord("0"), ord("9") + 1))
_WORD = _LOWER | _UPPER | _DIGIT | {ord("_")}
_WS = {32, 9, 10, 13}
_SINGLE = {
    ord("("): TokKind.LPAREN,
    ord(")"): TokKind.RPAREN,
    ord(","): TokKind.COMMA,
    ord("."): TokKind.DOT,
    ord("="): TokKind.EQ,
}


def tokenize(data: bytes) -> list[Token]:
    """Split the input into tokens, longest match first; raise ParseError on bad input."""
    toks: list[Token] = []
    i = 0
    n = len(data)
    while i < n:
        c = data[i]
        if c in _WS:
            i += 1
        elif c == ord("%"):
            while i < n and data[i] != 10:
                i += 1
        elif c in _LOWER or c in _UPPER:
            j = i + 1
            while j < n and data[j] in _WORD:
                j += 1
            text = data[i:j].decode("ascii")
            if c in _UPPER:
                toks.append(Token(TokKind.UPPER, text))
            elif text == "count":
                toks.append(Token(TokKind.COUNT, text))
            elif text == "not":
                toks.append(Token(TokKind.NOT, text))
            else:
                toks.append(Token(TokKind.LOWER, text))
            i = j
        elif c == ord("_"):
            if i + 1 < n and data[i + 1] in _WORD:
                raise ParseError("bad anonymous variable")
            toks.append(Token(TokKind.ANON, "_"))
            i += 1
        elif c in _DIGIT:
            j = i + 1
            while j < n and data[j] in _DIGIT:
                j += 1
            if j - i > 18:
                raise ParseError("integer too long")
            toks.append(Token(TokKind.INT, data[i:j].decode("ascii")))
            i = j
        elif c == ord(":"):
            if i + 1 < n and data[i + 1] == ord("-"):
                toks.append(Token(TokKind.IMPLIES, ":-"))
                i += 2
            else:
                raise ParseError("lone colon")
        elif c == ord("?"):
            if i + 1 < n and data[i + 1] == ord("-"):
                toks.append(Token(TokKind.QUERY, "?-"))
                i += 2
            else:
                raise ParseError("lone question mark")
        elif c == ord("<"):
            if i + 1 < n and data[i + 1] == ord("="):
                toks.append(Token(TokKind.LE, "<="))
                i += 2
            else:
                toks.append(Token(TokKind.LT, "<"))
                i += 1
        elif c == ord('"'):
            j = i + 1
            buf = bytearray()
            while True:
                if j >= n or data[j] == 10:
                    raise ParseError("unterminated string")
                d = data[j]
                if d == 34:
                    break
                if d == 92:
                    if j + 1 < n and data[j + 1] in (34, 92):
                        buf.append(data[j + 1])
                        j += 2
                        continue
                    raise ParseError("bad escape")
                buf.append(d)
                j += 1
            toks.append(Token(TokKind.STRING, buf.decode("latin-1")))
            i = j + 1
        elif c == ord("!"):
            if i + 1 < n and data[i + 1] == ord("="):
                toks.append(Token(TokKind.NEQ, "!="))
                i += 2
            else:
                raise ParseError("lone bang")
        elif c in _SINGLE:
            toks.append(Token(_SINGLE[c], chr(c)))
            i += 1
        else:
            raise ParseError("bad byte")
    return toks
