"""Lexer and parser."""
from dtypes import (Anon, Atom, Cmp, Const, Literal, Neg, ParseError, Pos,
                    Program, Rule, Strv, Term, Var)

_ALNUM = set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_")
_LOWER = set("abcdefghijklmnopqrstuvwxyz")
_UPPER = set("ABCDEFGHIJKLMNOPQRSTUVWXYZ")
_DIGIT = set("0123456789")
_WS = set(" \t\n\r")


def tokenize(data: bytes) -> list[tuple[str, str]]:
    """Split bytes into (kind, text) tokens; raise ParseError on bad input."""
    s = data.decode("latin-1")
    n = len(s)
    i = 0
    out: list[tuple[str, str]] = []
    while i < n:
        c = s[i]
        if c in _WS:
            i += 1
        elif c == "%":
            j = s.find("\n", i)
            i = n if j < 0 else j + 1
        elif c in _LOWER or c in _UPPER:
            j = i + 1
            while j < n and s[j] in _ALNUM:
                j += 1
            w = s[i:j]
            if c in _UPPER:
                kind = "UPPER"
            elif w == "not":
                kind = "NOT"
            elif w == "count":
                kind = "COUNT"
            else:
                kind = "LOWER"
            out.append((kind, w))
            i = j
        elif c == "_":
            if i + 1 < n and s[i + 1] in _ALNUM:
                raise ParseError("bad anonymous variable")
            out.append(("ANON", "_"))
            i += 1
        elif c in _DIGIT:
            j = i + 1
            while j < n and s[j] in _DIGIT:
                j += 1
            if j - i > 18:
                raise ParseError("integer too long")
            out.append(("INT", s[i:j]))
            i = j
        elif c == '"':
            j = i + 1
            buf: list[str] = []
            while True:
                if j >= n or s[j] == "\n":
                    raise ParseError("unterminated string")
                d = s[j]
                if d == '"':
                    break
                if d == "\\":
                    if j + 1 < n and s[j + 1] in '"\\':
                        buf.append(s[j + 1])
                        j += 2
                        continue
                    raise ParseError("bad escape")
                buf.append(d)
                j += 1
            out.append(("STRING", "".join(buf)))
            i = j + 1
        elif c == "<":
            if i + 1 < n and s[i + 1] == "=":
                out.append(("<=", "<="))
                i += 2
            else:
                out.append(("<", "<"))
                i += 1
        elif c in "(),.=":
            out.append((c, c))
            i += 1
        elif s.startswith(":-", i) or s.startswith("?-", i) or s.startswith("!=", i):
            out.append((s[i:i + 2], s[i:i + 2]))
            i += 2
        else:
            raise ParseError("bad byte")
    return out


_OPS = ("=", "!=", "<", "<=")


class _Parser:
    def __init__(self, toks: list[tuple[str, str]]) -> None:
        self.toks = toks
        self.pos = 0

    def kind(self, off: int = 0) -> str:
        k = self.pos + off
        return self.toks[k][0] if k < len(self.toks) else "EOF"

    def take(self, kind: str) -> str:
        if self.kind() != kind:
            raise ParseError("expected " + kind)
        t = self.toks[self.pos][1]
        self.pos += 1
        return t

    def term(self) -> Term:
        k = self.kind()
        if k == "LOWER":
            return Const(self.take(k))
        if k == "INT":
            return Const(int(self.take(k)))
        if k == "UPPER":
            return Var(self.take(k))
        if k == "STRING":
            return Const(Strv(self.take(k)))
        if k == "ANON":
            self.take(k)
            return Anon()
        raise ParseError("expected term")

    def atom(self) -> Atom:
        name = self.take("LOWER")
        args: list[Term] = []
        if self.kind() == "(":
            self.take("(")
            args.append(self.term())
            while self.kind() == ",":
                self.take(",")
                args.append(self.term())
            self.take(")")
        return Atom(name, tuple(args))

    def literal(self) -> Literal:
        k = self.kind()
        if k == "NOT":
            self.take(k)
            return Neg(self.atom())
        if k == "LOWER" and self.kind(1) not in _OPS:
            return Pos(self.atom())
        left = self.term()
        op = self.kind()
        if op not in _OPS:
            raise ParseError("expected comparison")
        self.take(op)
        return Cmp(left, op, self.term())

    def program(self) -> Program:
        p = Program([], [], [], [])
        while self.kind() != "EOF":
            if self.kind() == "?-":
                self.take("?-")
                cnt = self.kind() == "COUNT"
                if cnt:
                    self.take("COUNT")
                p.counts.append(cnt)
                p.queries.append(self.atom())
                self.take(".")
                continue
            head = self.atom()
            if self.kind() == ".":
                self.take(".")
                p.facts.append(head)
                continue
            self.take(":-")
            body = [self.literal()]
            while self.kind() == ",":
                self.take(",")
                body.append(self.literal())
            self.take(".")
            p.rules.append(Rule(head, tuple(body)))
        return p


def parse(data: bytes) -> Program:
    """Parse a whole program; raise ParseError if it is not well formed."""
    return _Parser(tokenize(data)).program()
