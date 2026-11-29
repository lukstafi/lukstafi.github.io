"""Parser."""
from dtypes import (
    Anon, Atom, Cmp, Const, Literal, Neg, ParseError, Pos, Program, Rule,
    Str, Term, Token, Var,
)


class _Parser:
    def __init__(self, tokens: list[Token]) -> None:
        self.toks = tokens
        self.i = 0

    def peek(self, k: int = 0) -> str | None:
        j = self.i + k
        return self.toks[j].kind if j < len(self.toks) else None

    def next(self) -> Token:
        if self.i >= len(self.toks):
            raise ParseError("unexpected end")
        t = self.toks[self.i]
        self.i += 1
        return t

    def expect(self, kind: str) -> Token:
        t = self.next()
        if t.kind != kind:
            raise ParseError("unexpected " + t.kind)
        return t

    def term(self) -> Term:
        t = self.next()
        if t.kind == "LOWER":
            return Const(t.text)
        if t.kind == "STRING":
            return Const(Str(t.text))
        if t.kind == "INT":
            return Const(int(t.text))
        if t.kind == "UPPER":
            return Var(t.text)
        if t.kind == "ANON":
            return Anon()
        raise ParseError("term expected")

    def atom(self) -> Atom:
        name = self.expect("LOWER").text
        args: list[Term] = []
        if self.peek() == "(":
            self.next()
            args.append(self.term())
            while self.peek() == ",":
                self.next()
                args.append(self.term())
            self.expect(")")
        return Atom(name, tuple(args))

    def literal(self) -> Literal:
        k = self.peek()
        if k == "NOT":
            self.next()
            return Neg(self.atom())
        if k == "LOWER" and self.peek(1) not in ("=", "!=", "<", "<="):
            return Pos(self.atom())
        left = self.term()
        op = self.next()
        if op.kind not in ("=", "!=", "<", "<="):
            raise ParseError("comparison expected")
        right = self.term()
        return Cmp(left, right, op.kind)

    def program(self) -> Program:
        prog = Program([], [], [], [])
        while self.i < len(self.toks):
            if self.peek() == "?-":
                self.next()
                is_count = self.peek() == "COUNT"
                if is_count:
                    self.next()
                prog.counts.append(is_count)
                prog.queries.append(self.atom())
                self.expect(".")
                continue
            head = self.atom()
            t = self.next()
            if t.kind == ".":
                prog.facts.append(head)
            elif t.kind == ":-":
                body = [self.literal()]
                while self.peek() == ",":
                    self.next()
                    body.append(self.literal())
                self.expect(".")
                prog.rules.append(Rule(head, tuple(body)))
            else:
                raise ParseError("unexpected " + t.kind)
        return prog


def parse(tokens: list[Token]) -> Program:
    """Build a Program from tokens, raising ParseError if the grammar is violated."""
    return _Parser(tokens).program()
