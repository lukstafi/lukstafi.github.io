"""Core types of the Datalog interpreter."""
from __future__ import annotations
from dataclasses import dataclass
from enum import Enum

@dataclass(frozen=True)
class Strv:
    """A string constant (contents decoded as latin-1, one char per byte)."""
    s: str


Value = int | str | Strv  # int: integer; str: identifier; Strv: string


class ParseError(Exception):
    """Raised by the lexer or parser on input violating sections 2 and 3."""


class TokKind(Enum):
    LOWER = "lower"
    NOT = "not"
    UPPER = "upper"
    ANON = "anon"
    INT = "int"
    STRING = "string"
    COUNT = "count"
    PUNCT = "punct"


@dataclass(frozen=True)
class Token:
    kind: TokKind
    text: str  # spelling; for PUNCT the punctuation itself


@dataclass(frozen=True)
class Const:
    value: Value


@dataclass(frozen=True)
class Var:
    name: str


@dataclass(frozen=True)
class Anon:
    pass


Term = Const | Var | Anon


@dataclass(frozen=True)
class Atom:
    pred: str
    args: tuple[Term, ...]


@dataclass(frozen=True)
class Pos:
    atom: Atom


@dataclass(frozen=True)
class Neg:
    atom: Atom


@dataclass(frozen=True)
class Cmp:
    left: Term
    right: Term
    op: str  # "=", "!=", "<" or "<="


Literal = Pos | Neg | Cmp


@dataclass(frozen=True)
class Fact:
    atom: Atom


@dataclass(frozen=True)
class Rule:
    head: Atom
    body: tuple[Literal, ...]


@dataclass(frozen=True)
class Query:
    atom: Atom
    count: bool = False


Clause = Fact | Rule | Query

GroundFact = tuple[Value, ...]  # arguments of a fact of a known predicate
Model = dict[str, set[GroundFact]]
