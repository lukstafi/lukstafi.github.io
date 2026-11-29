"""Parser."""
from dtypes import (
    Anon, Atom, Clause, Cmp, Const, Fact, Literal, Neg, ParseError, Pos, Query,
    Rule, Term, Token, TokKind, Var,
)


_OPS = {TokKind.EQ: "=", TokKind.NEQ: "!=", TokKind.LT: "<", TokKind.LE: "<="}


class _Parser:
    def __init__(self, tokens: list[Token]) -> None:
        self.toks = tokens
        self.pos = 0

    def peek(self, k: int = 0) -> TokKind | None:
        p = self.pos + k
        return self.toks[p].kind if p < len(self.toks) else None

    def next(self, kind: TokKind) -> Token:
        if self.peek() != kind:
            raise ParseError("unexpected token")
        t = self.toks[self.pos]
        self.pos += 1
        return t

    def term(self) -> Term:
        k = self.peek()
        if k is None:
            raise ParseError("eof")
        t = self.toks[self.pos]
        if k == TokKind.LOWER:
            self.pos += 1
            return Const(t.text)
        if k == TokKind.INT:
            self.pos += 1
            return Const(int(t.text))
        if k == TokKind.STRING:
            self.pos += 1
            return Const(t.text.encode("latin-1"))
        if k == TokKind.UPPER:
            self.pos += 1
            return Var(t.text)
        if k == TokKind.ANON:
            self.pos += 1
            return Anon()
        raise ParseError("term expected")

    def atom(self) -> Atom:
        name = self.next(TokKind.LOWER).text
        if self.peek() != TokKind.LPAREN:
            return Atom(name, ())
        self.pos += 1
        args = [self.term()]
        while self.peek() == TokKind.COMMA:
            self.pos += 1
            args.append(self.term())
        self.next(TokKind.RPAREN)
        return Atom(name, tuple(args))

    def literal(self) -> Literal:
        k = self.peek()
        if k == TokKind.NOT:
            self.pos += 1
            return Neg(self.atom())
        if k == TokKind.LOWER and self.peek(1) not in _OPS:
            return Pos(self.atom())
        left = self.term()
        op = self.peek()
        if op in _OPS:
            self.pos += 1
            right = self.term()
            return Cmp(left, right, _OPS[op])
        raise ParseError("literal expected")

    def clause(self) -> Clause:
        if self.peek() == TokKind.QUERY:
            self.pos += 1
            cnt = False
            if self.peek() == TokKind.COUNT:
                self.pos += 1
                cnt = True
            a = self.atom()
            self.next(TokKind.DOT)
            return Query(a, cnt)
        head = self.atom()
        if self.peek() == TokKind.DOT:
            self.pos += 1
            return Fact(head)
        self.next(TokKind.IMPLIES)
        body = [self.literal()]
        while self.peek() == TokKind.COMMA:
            self.pos += 1
            body.append(self.literal())
        self.next(TokKind.DOT)
        return Rule(head, tuple(body))


def parse(tokens: list[Token]) -> list[Clause]:
    """Parse tokens into clauses per the grammar; raise ParseError otherwise."""
    p = _Parser(tokens)
    out: list[Clause] = []
    while p.peek() is not None:
        out.append(p.clause())
    return out
