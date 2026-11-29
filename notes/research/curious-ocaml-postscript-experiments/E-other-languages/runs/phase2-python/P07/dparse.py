"""Parser (spec section 3)."""
from dtypes import (Token, Clause, TokKind, ParseError, Term, Const, Var, Anon,
                    Atom, Literal, Strv, Pos, Neg, Cmp, Fact, Rule, Query)
from lexer import tokenize


_OPS = ("=", "!=", "<", "<=")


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
        return t is not None and t.kind == TokKind.PUNCT and t.text == text

    def expect(self, text: str) -> None:
        t = self.next()
        if t.kind != TokKind.PUNCT or t.text != text:
            raise ParseError("expected " + text)

    def term(self) -> Term:
        t = self.next()
        if t.kind == TokKind.LOWER:
            return Const(t.text)
        if t.kind == TokKind.INT:
            return Const(int(t.text))
        if t.kind == TokKind.STRING:
            return Const(Strv(t.text))
        if t.kind == TokKind.UPPER:
            return Var(t.text)
        if t.kind == TokKind.ANON:
            return Anon()
        raise ParseError("expected term")

    def atom(self) -> Atom:
        t = self.next()
        if t.kind != TokKind.LOWER:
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
        if t.kind == TokKind.NOT:
            self.next()
            return Neg(self.atom())
        if t.kind == TokKind.LOWER and not any(self.is_punct(o, 1) for o in _OPS):
            return Pos(self.atom())
        left = self.term()
        op = self.next()
        if op.kind != TokKind.PUNCT or op.text not in _OPS:
            raise ParseError("expected comparison")
        right = self.term()
        return Cmp(left, right, op.text)

    def clause(self) -> Clause:
        if self.is_punct("?-"):
            self.next()
            cnt = False
            t = self.peek()
            if t is not None and t.kind == TokKind.COUNT:
                self.next()
                cnt = True
            a = self.atom()
            self.expect(".")
            return Query(a, cnt)
        head = self.atom()
        if self.is_punct("."):
            self.next()
            return Fact(head)
        self.expect(":-")
        body = [self.literal()]
        while self.is_punct(","):
            self.next()
            body.append(self.literal())
        self.expect(".")
        return Rule(head, tuple(body))

    def program(self) -> list[Clause]:
        out: list[Clause] = []
        while self.peek() is not None:
            out.append(self.clause())
        return out


def parse_tokens(tokens: list[Token]) -> list[Clause]:
    """Parse a token list into clauses in program order; raise ParseError if invalid."""
    return _Parser(tokens).program()


def parse_program(data: bytes) -> list[Clause]:
    """Lex and parse raw input bytes; raise ParseError if invalid."""
    return parse_tokens(tokenize(data))
