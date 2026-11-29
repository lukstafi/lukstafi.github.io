"""Parser (spec section 3)."""
from dltypes import (Str, Anon, Atom, Clause, Cmp, Const, Fact, Literal, Neg,
                     ParseError, Pos, Query, Rule, Term, Token, TokKind, Var)


_OPS = {TokKind.EQ: "=", TokKind.NEQ: "!=", TokKind.LT: "<", TokKind.LE: "<="}


class _Parser:
    def __init__(self, tokens: list[Token]) -> None:
        self.toks = tokens
        self.i = 0

    def peek(self, k: int = 0) -> TokKind | None:
        j = self.i + k
        return self.toks[j].kind if j < len(self.toks) else None

    def take(self, kind: TokKind) -> Token:
        if self.peek() != kind:
            raise ParseError("unexpected token")
        t = self.toks[self.i]
        self.i += 1
        return t

    def term(self) -> Term:
        k = self.peek()
        if k == TokKind.LOWER:
            return Const(self.take(k).text)
        if k == TokKind.INT:
            return Const(int(self.take(k).text))
        if k == TokKind.STRING:
            return Const(Str(self.take(k).text))
        if k == TokKind.UPPER:
            return Var(self.take(k).text)
        if k == TokKind.ANON:
            self.take(k)
            return Anon()
        raise ParseError("term expected")

    def atom(self) -> Atom:
        name = self.take(TokKind.LOWER).text
        if self.peek() != TokKind.LPAREN:
            return Atom(name, ())
        self.take(TokKind.LPAREN)
        args = [self.term()]
        while self.peek() == TokKind.COMMA:
            self.take(TokKind.COMMA)
            args.append(self.term())
        self.take(TokKind.RPAREN)
        return Atom(name, tuple(args))

    def cmp(self) -> Cmp:
        left = self.term()
        k = self.peek()
        if k not in _OPS:
            raise ParseError("comparison expected")
        assert k is not None
        self.take(k)
        right = self.term()
        return Cmp(left, _OPS[k], right)

    def literal(self) -> Literal:
        k = self.peek()
        if k == TokKind.NOT:
            self.take(k)
            return Neg(self.atom())
        if k == TokKind.LOWER and self.peek(1) not in _OPS:
            return Pos(self.atom())
        return self.cmp()

    def clause(self) -> Clause:
        if self.peek() == TokKind.QUERY:
            self.take(TokKind.QUERY)
            cnt = False
            if self.peek() == TokKind.COUNT:
                self.take(TokKind.COUNT)
                cnt = True
            a = self.atom()
            self.take(TokKind.DOT)
            return Query(a, cnt)
        head = self.atom()
        if self.peek() == TokKind.DOT:
            self.take(TokKind.DOT)
            return Fact(head)
        self.take(TokKind.IMPLIES)
        body = [self.literal()]
        while self.peek() == TokKind.COMMA:
            self.take(TokKind.COMMA)
            body.append(self.literal())
        self.take(TokKind.DOT)
        return Rule(head, tuple(body))


def parse(tokens: list[Token]) -> list[Clause]:
    """Parse tokens into clauses; raise ParseError if the grammar is violated."""
    p = _Parser(tokens)
    out: list[Clause] = []
    while p.peek() is not None:
        out.append(p.clause())
    return out
