"""Lexer (spec section 2)."""
from dltypes import ParseError, Token, TokKind

_LOWER = set("abcdefghijklmnopqrstuvwxyz")
_UPPER = set("ABCDEFGHIJKLMNOPQRSTUVWXYZ")
_DIGIT = set("0123456789")
_WORD = _LOWER | _UPPER | _DIGIT | {"_"}
_SINGLE = {"(": TokKind.LPAREN, ")": TokKind.RPAREN, ",": TokKind.COMMA,
           ".": TokKind.DOT, "=": TokKind.EQ}


def tokenize(src: bytes) -> list[Token]:
    """Split the input bytes into tokens, longest match; raise ParseError on bad input."""
    text = src.decode("latin-1")
    n = len(text)
    i = 0
    out: list[Token] = []
    while i < n:
        c = text[i]
        if c in " \t\n\r":
            i += 1
        elif c == "%":
            j = text.find("\n", i)
            i = n if j < 0 else j + 1
        elif c in _LOWER or c in _UPPER:
            j = i + 1
            while j < n and text[j] in _WORD:
                j += 1
            w = text[i:j]
            if c in _UPPER:
                out.append(Token(TokKind.UPPER, w))
            elif w == "not":
                out.append(Token(TokKind.NOT, w))
            elif w == "count":
                out.append(Token(TokKind.COUNT, w))
            else:
                out.append(Token(TokKind.LOWER, w))
            i = j
        elif c == '"':
            j = i + 1
            buf: list[str] = []
            while True:
                if j >= n or text[j] == "\n":
                    raise ParseError("unterminated string")
                d = text[j]
                if d == '"':
                    break
                if d == "\\":
                    e = text[j + 1:j + 2]
                    if e != '"' and e != "\\":
                        raise ParseError("bad escape")
                    buf.append(e)
                    j += 2
                else:
                    buf.append(d)
                    j += 1
            out.append(Token(TokKind.STRING, "".join(buf)))
            i = j + 1
        elif c == "<":
            if text[i + 1:i + 2] == "=":
                out.append(Token(TokKind.LE, "<="))
                i += 2
            else:
                out.append(Token(TokKind.LT, "<"))
                i += 1
        elif c == "_":
            if i + 1 < n and text[i + 1] in _WORD:
                raise ParseError("bad anonymous variable")
            out.append(Token(TokKind.ANON, "_"))
            i += 1
        elif c in _DIGIT:
            j = i + 1
            while j < n and text[j] in _DIGIT:
                j += 1
            if j - i > 18:
                raise ParseError("integer too long")
            out.append(Token(TokKind.INT, text[i:j]))
            i = j
        elif c == ":" and text[i + 1:i + 2] == "-":
            out.append(Token(TokKind.IMPLIES, ":-"))
            i += 2
        elif c == "?" and text[i + 1:i + 2] == "-":
            out.append(Token(TokKind.QUERY, "?-"))
            i += 2
        elif c == "!" and text[i + 1:i + 2] == "=":
            out.append(Token(TokKind.NEQ, "!="))
            i += 2
        elif c in _SINGLE:
            out.append(Token(_SINGLE[c], c))
            i += 1
        else:
            raise ParseError("bad character")
    return out
