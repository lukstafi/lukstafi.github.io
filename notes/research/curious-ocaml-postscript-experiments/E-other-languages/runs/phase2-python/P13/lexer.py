"""Tokenizer."""
import re

from dtypes import ParseError, Token

_TOKEN = re.compile(
    r"(?P<ws>[ \t\n\r]+)"
    r"|(?P<comment>%[^\n]*)"
    r"|(?P<word>[A-Za-z_][A-Za-z0-9_]*)"
    r"|(?P<int>[0-9]+)"
    r"|(?P<string>\"(?:[^\"\\\n]|\\[\"\\])*\")"
    r"|(?P<punct>:-|\?-|!=|<=|[(),.=<])"
)


def tokenize(data: str) -> list[Token]:
    """Split the input into tokens, raising ParseError on any lexical error."""
    tokens: list[Token] = []
    pos = 0
    n = len(data)
    while pos < n:
        m = _TOKEN.match(data, pos)
        if m is None:
            raise ParseError("bad character")
        pos = m.end()
        kind = m.lastgroup
        text = m.group()
        if kind == "ws" or kind == "comment":
            continue
        if kind == "word":
            c = text[0]
            if c == "_":
                if len(text) > 1:
                    raise ParseError("bad anonymous variable")
                tokens.append(Token("ANON", text))
            elif c.isupper():
                tokens.append(Token("UPPER", text))
            elif text == "count":
                tokens.append(Token("COUNT", text))
            elif text == "not":
                tokens.append(Token("NOT", text))
            else:
                tokens.append(Token("LOWER", text))
        elif kind == "string":
            tokens.append(Token("STRING", re.sub(r'\\(.)', r'\1', text[1:-1])))
        elif kind == "int":
            if len(text) > 18:
                raise ParseError("integer too long")
            tokens.append(Token("INT", text))
        else:
            tokens.append(Token(text, text))
    return tokens
