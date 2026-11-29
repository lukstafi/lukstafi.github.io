"""Parser."""
from dtypes import (Anon, Atom, Cmp, Const, Kind, Literal, Neg, ParseError, Pos,
                    Program, Rule, Str, Term, Token, Var)


class _Parser:
    def __init__(self, tokens: list[Token]) -> None:
        self.toks = tokens
        self.i = 0

    def peek(self, k: int = 0) -> Token | None:
        j = self.i + k
        return self.toks[j] if j < len(self.toks) else None

    def next(self) -> Token:
        t = self.peek()
        if t is None:
            raise ParseError("unexpected end")
        self.i += 1
        return t

    def is_punct(self, text: str, k: int = 0) -> bool:
        t = self.peek(k)
        return t is not None and t.kind == Kind.PUNCT and t.text == text

    def expect(self, text: str) -> None:
        t = self.next()
        if t.kind != Kind.PUNCT or t.text != text:
            raise ParseError("expected " + text)

    def term(self) -> Term:
        t = self.next()
        if t.kind == Kind.LOWER:
            return Const(t.text)
        if t.kind == Kind.INT:
            return Const(int(t.text))
        if t.kind == Kind.STRING:
            return Const(Str(t.text.encode("latin-1")))
        if t.kind == Kind.UPPER:
            return Var(t.text)
        if t.kind == Kind.ANON:
            return Anon()
        raise ParseError("expected term")

    def atom(self) -> Atom:
        t = self.next()
        if t.kind != Kind.LOWER:
            raise ParseError("expected predicate")
        if not self.is_punct("("):
            return Atom(t.text, ())
        self.next()
        args = [self.term()]
        while self.is_punct(","):
            self.next()
            args.append(self.term())
        self.expect(")")
        return Atom(t.text, tuple(args))

    def literal(self) -> Literal:
        t = self.peek()
        if t is None:
            raise ParseError("unexpected end")
        if t.kind == Kind.NOT:
            self.next()
            return Neg(self.atom())
        if t.kind == Kind.LOWER and not (any(self.is_punct(o, 1) for o in ("=", "!=", "<", "<="))):
            return Pos(self.atom())
        left = self.term()
        op = self.next()
        if op.kind != Kind.PUNCT or op.text not in ("=", "!=", "<", "<="):
            raise ParseError("expected comparison")
        right = self.term()
        return Cmp(left, right, op.text)

    def program(self) -> Program:
        prog = Program([], [], [], [])
        while self.peek() is not None:
            if self.is_punct("?-"):
                self.next()
                cnt = False
                t = self.peek()
                if t is not None and t.kind == Kind.COUNT:
                    self.next()
                    cnt = True
                assert prog.counts is not None
                prog.counts.append(cnt)
                prog.queries.append(self.atom())
                self.expect(".")
                continue
            head = self.atom()
            if self.is_punct("."):
                self.next()
                prog.facts.append(head)
                continue
            self.expect(":-")
            body = [self.literal()]
            while self.is_punct(","):
                self.next()
                body.append(self.literal())
            self.expect(".")
            prog.rules.append(Rule(head, tuple(body)))
        return prog


def parse(tokens: list[Token]) -> Program:
    """Build a Program from tokens; raise ParseError if the grammar is violated."""
    return _Parser(tokens).program()
