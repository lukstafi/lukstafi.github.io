"""Lexer."""
import re

from dtypes import Kind, ParseError, Token

_WS = re.compile(r"[ \t\n\r]+")
_COMMENT = re.compile(r"%[^\n]*")
_WORD = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")
_DIGITS = re.compile(r"[0-9]+")


def tokenize(data: bytes) -> list[Token]:
    """Split the input into tokens, raising ParseError on any lexical error."""
    s = data.decode("latin-1")
    n = len(s)
    i = 0
    out: list[Token] = []
    while i < n:
        c = s[i]
        m = _WS.match(s, i) or _COMMENT.match(s, i)
        if m:
            i = m.end()
            continue
        if c == "_":
            if i + 1 < n and (s[i + 1].isalnum() and s[i + 1].isascii() or s[i + 1] == "_"):
                raise ParseError("bad anonymous variable")
            out.append(Token(Kind.ANON, "_"))
            i += 1
        elif "a" <= c <= "z" or "A" <= c <= "Z":
            m = _WORD.match(s, i)
            assert m is not None
            w = m.group()
            if w == "not":
                out.append(Token(Kind.NOT, w))
            elif c >= "a":
                out.append(Token(Kind.LOWER, w))
            else:
                out.append(Token(Kind.UPPER, w))
            i = m.end()
        elif "0" <= c <= "9":
            m = _DIGITS.match(s, i)
            assert m is not None
            if len(m.group()) > 18:
                raise ParseError("integer too long")
            out.append(Token(Kind.INT, m.group()))
            i = m.end()
        elif s.startswith(":-", i) or s.startswith("?-", i) or s.startswith("!=", i):
            out.append(Token(Kind.PUNCT, s[i : i + 2]))
            i += 2
        elif c in "(),.=":
            out.append(Token(Kind.PUNCT, c))
            i += 1
        else:
            raise ParseError("bad byte")
    return out
