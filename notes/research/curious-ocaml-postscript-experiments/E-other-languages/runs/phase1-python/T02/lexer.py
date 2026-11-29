"""Lexer (spec section 2)."""
from dtypes import Token, TokKind, ParseError

_WS = b" \t\n\r"
_LOWER = b"abcdefghijklmnopqrstuvwxyz"
_UPPER = b"ABCDEFGHIJKLMNOPQRSTUVWXYZ"
_DIGIT = b"0123456789"
_REST = _LOWER + _UPPER + _DIGIT + b"_"


def tokenize(data: bytes) -> list[Token]:
    """Split the whole input into tokens; raise ParseError on any lexical error."""
    toks: list[Token] = []
    i = 0
    n = len(data)
    while i < n:
        c = data[i]
        if c in _WS:
            i += 1
        elif c == 0x25:  # %
            j = data.find(b"\n", i)
            i = n if j < 0 else j + 1
        elif c in _LOWER or c in _UPPER:
            j = i + 1
            while j < n and data[j] in _REST:
                j += 1
            word = data[i:j].decode("ascii")
            if c in _UPPER:
                toks.append(Token(TokKind.UPPER, word))
            elif word == "not":
                toks.append(Token(TokKind.NOT, word))
            else:
                toks.append(Token(TokKind.LOWER, word))
            i = j
        elif c == 0x5F:  # _
            if i + 1 < n and data[i + 1] in _REST:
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
        elif data[i:i + 2] in (b":-", b"?-", b"!="):
            toks.append(Token(TokKind.PUNCT, data[i:i + 2].decode("ascii")))
            i += 2
        elif c in b"(),.=":
            toks.append(Token(TokKind.PUNCT, chr(c)))
            i += 1
        else:
            raise ParseError("bad byte")
    return toks
