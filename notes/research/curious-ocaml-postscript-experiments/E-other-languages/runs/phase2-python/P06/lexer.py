"""Lexer."""
import re

from dtypes import Kind, ParseError, Token

_TOKEN = re.compile(
    rb"(?P<ws>[ \t\n\r]+)|(?P<comment>%[^\n]*)|(?P<word>[A-Za-z][A-Za-z0-9_]*)"
    rb"|(?P<string>\"(?:[^\"\\\n]|\\[\"\\])*\")|(?P<int>[0-9]+)|(?P<under>_[A-Za-z0-9_]?)|(?P<punct>:-|\?-|!=|<=|[(),.=<])"
)


def tokenize(data: bytes) -> list[Token]:
    """Split input bytes into tokens (longest match); raise ParseError on bad input."""
    out: list[Token] = []
    pos = 0
    n = len(data)
    while pos < n:
        m = _TOKEN.match(data, pos)
        if m is None:
            raise ParseError("bad byte")
        pos = m.end()
        kind = m.lastgroup
        text = m.group().decode("latin-1")
        if kind == "ws" or kind == "comment":
            continue
        if kind == "word":
            if text == "count":
                out.append(Token(Kind.COUNT, text))
            elif text == "not":
                out.append(Token(Kind.NOT, text))
            elif text[0].islower():
                out.append(Token(Kind.LOWER, text))
            else:
                out.append(Token(Kind.UPPER, text))
        elif kind == "string":
            out.append(Token(Kind.STRING, re.sub(r"\\(.)", r"\1", text[1:-1])))
        elif kind == "int":
            if len(text) > 18:
                raise ParseError("integer too long")
            out.append(Token(Kind.INT, text))
        elif kind == "under":
            if len(text) > 1:
                raise ParseError("bad underscore")
            out.append(Token(Kind.ANON, text))
        else:
            out.append(Token(Kind.PUNCT, text))
    return out
