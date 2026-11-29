"""Lexing and parsing."""
import re
from typing import Any
from dl_types import (Anon, Atom, Clause, Cmp, Const, DatalogError, Fact, Literal,
                      Neg, Pos, Query, Rule, Term, Var)

_TOKEN = re.compile(
    rb"(?P<ws>[ \t\n\r]+|%[^\n]*)"
    rb"|(?P<word>[A-Za-z][A-Za-z0-9_]*)"
    rb"|(?P<int>[0-9]+)"
    rb"|(?P<anon>_[A-Za-z0-9_]?)"
    rb"|(?P<string>\"(?:[^\"\\\n]|\\[\"\\])*\")"
    rb"|(?P<punct>:-|\?-|!=|<=|[(),.=<])"
)

Token = tuple[str, Any]  # (kind, text); kinds: LOWER UPPER INT ANON not or the punctuation itself


def _lex(data: bytes) -> list[Token]:
    """Split the input into tokens; raise DatalogError('parse') on a lexical error."""
    toks: list[Token] = []
    pos = 0
    n = len(data)
    while pos < n:
        m = _TOKEN.match(data, pos)
        if m is None:
            raise DatalogError("parse")
        pos = m.end()
        kind = m.lastgroup
        if kind == "string":
            raw = m.group()[1:-1]
            toks.append(("STRING", re.sub(rb"\\(.)", rb"\1", raw)))  # type: ignore[arg-type]
            continue
        text = m.group().decode("ascii")
        if kind == "ws":
            continue
        if kind == "word":
            if text == "not" or text == "count":
                toks.append((text, text))
            elif text[0].islower():
                toks.append(("LOWER", text))
            else:
                toks.append(("UPPER", text))
        elif kind == "int":
            if len(text) > 18:
                raise DatalogError("parse")
            toks.append(("INT", text))
        elif kind == "anon":
            if text != "_":
                raise DatalogError("parse")
            toks.append(("ANON", text))
        else:
            toks.append((text, text))
    return toks


class _Parser:
    """Recursive-descent parser over a token list."""

    def __init__(self, toks: list[Token]) -> None:
        self.toks = toks
        self.i = 0

    def peek(self, k: int = 0) -> str:
        """Kind of the token k ahead, or 'EOF'."""
        j = self.i + k
        return self.toks[j][0] if j < len(self.toks) else "EOF"

    def take(self, kind: str) -> Any:
        """Consume a token of the given kind and return its text."""
        if self.peek() != kind:
            raise DatalogError("parse")
        t = self.toks[self.i][1]
        self.i += 1
        return t

    def term(self) -> Term:
        k = self.peek()
        if k == "LOWER":
            return Const(self.take(k))
        if k == "INT":
            return Const(int(self.take(k)))
        if k == "STRING":
            return Const(self.take(k))
        if k == "UPPER":
            return Var(self.take(k))
        if k == "ANON":
            self.take(k)
            return Anon()
        raise DatalogError("parse")

    def atom(self) -> Atom:
        name = self.take("LOWER")
        if self.peek() != "(":
            return Atom(name, ())
        self.take("(")
        args = [self.term()]
        while self.peek() == ",":
            self.take(",")
            args.append(self.term())
        self.take(")")
        return Atom(name, tuple(args))

    def literal(self) -> Literal:
        k = self.peek()
        if k == "not":
            self.take(k)
            return Neg(self.atom())
        if k == "LOWER" and self.peek(1) not in ("=", "!=", "<", "<="):
            return Pos(self.atom())
        left = self.term()
        op = self.peek()
        if op not in ("=", "!=", "<", "<="):
            raise DatalogError("parse")
        self.take(op)
        return Cmp(left, op, self.term())

    def clause(self) -> Clause:
        if self.peek() == "?-":
            self.take("?-")
            cnt = self.peek() == "count"
            if cnt:
                self.take("count")
            a = self.atom()
            self.take(".")
            return Query(a, cnt)
        head = self.atom()
        if self.peek() == ".":
            self.take(".")
            return Fact(head)
        self.take(":-")
        body = [self.literal()]
        while self.peek() == ",":
            self.take(",")
            body.append(self.literal())
        self.take(".")
        return Rule(head, tuple(body))


def parse_program(data: bytes) -> list[Clause]:
    """Parse the whole input into clauses; raise DatalogError('parse') on any lexical or grammar error."""
    p = _Parser(_lex(data))
    out: list[Clause] = []
    while p.peek() != "EOF":
        out.append(p.clause())
    return out
