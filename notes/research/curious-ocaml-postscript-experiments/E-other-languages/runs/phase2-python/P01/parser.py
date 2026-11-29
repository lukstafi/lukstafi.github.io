"""Parser."""
from dtypes import (
    Anon,
    Atom,
    Cmp,
    Const,
    Kind,
    Literal,
    Neg,
    ParseError,
    Pos,
    Program,
    Rule,
    Str,
    Term,
    Token,
    Var,
)
from lexer import tokenize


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
        return t is not None and t.kind is Kind.PUNCT and t.text == text

    def expect(self, text: str) -> None:
        t = self.next()
        if t.kind is not Kind.PUNCT or t.text != text:
            raise ParseError("expected " + text)

    def term(self) -> Term:
        t = self.next()
        if t.kind is Kind.LOWER:
            return Const(t.text)
        if t.kind is Kind.INT:
            return Const(int(t.text))
        if t.kind is Kind.STRING:
            return Const(Str(t.text))
        if t.kind is Kind.UPPER:
            return Var(t.text)
        if t.kind is Kind.ANON:
            return Anon()
        raise ParseError("expected term")

    def atom(self) -> Atom:
        t = self.next()
        if t.kind is not Kind.LOWER:
            raise ParseError("expected predicate")
        args: list[Term] = []
        if self.is_punct("("):
            self.next()
            args.append(self.term())
            while self.is_punct(","):
                self.next()
                args.append(self.term())
            self.expect(")")
        return Atom(t.text, tuple(args))

    def literal(self) -> Literal:
        t = self.peek()
        if t is None:
            raise ParseError("unexpected end")
        if t.kind is Kind.NOT:
            self.next()
            return Neg(self.atom())
        if t.kind is Kind.LOWER and any(self.is_punct(o, 1) for o in ("=", "!=", "<", "<=")):
            pass
        elif t.kind is Kind.LOWER:
            return Pos(self.atom())
        left = self.term()
        op = self.next()
        if op.kind is not Kind.PUNCT or op.text not in ("=", "!=", "<", "<="):
            raise ParseError("expected comparison")
        right = self.term()
        return Cmp(op.text, left, right)

    def program(self) -> Program:
        p = Program([], [], [])
        while self.peek() is not None:
            if self.is_punct("?-"):
                self.next()
                is_count = self.peek() is not None and self.peek().kind is Kind.COUNT  # type: ignore[union-attr]
                if is_count:
                    self.next()
                p.queries.append(self.atom())
                p.counts.append(is_count)
                self.expect(".")
                continue
            head = self.atom()
            if self.is_punct("."):
                self.next()
                p.facts.append(head)
                continue
            self.expect(":-")
            body = [self.literal()]
            while self.is_punct(","):
                self.next()
                body.append(self.literal())
            self.expect(".")
            p.rules.append(Rule(head, tuple(body)))
        return p


def parse_tokens(tokens: list[Token]) -> Program:
    """Parse a token list into a Program, raising ParseError on grammar errors."""
    return _Parser(tokens).program()


def parse(data: bytes) -> Program:
    """Lex and parse the raw input."""
    return parse_tokens(tokenize(data))
