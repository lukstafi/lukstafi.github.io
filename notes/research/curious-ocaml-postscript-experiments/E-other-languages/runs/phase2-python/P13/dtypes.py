"""Core types for the Datalog interpreter."""
from __future__ import annotations
from dataclasses import dataclass, field
from typing import Union

@dataclass(frozen=True)
class Str:
    """A string constant (contents as latin-1 decoded text)."""
    s: str


Value = Union[int, str, Str]  # int = integer, str = identifier


class ParseError(Exception):
    """Input violates the lexical structure or grammar."""


@dataclass(frozen=True)
class Token:
    kind: str  # LOWER NOT UPPER ANON INT or the punctuation text
    text: str


@dataclass(frozen=True)
class Const:
    value: Value


@dataclass(frozen=True)
class Var:
    name: str


@dataclass(frozen=True)
class Anon:
    pass


Term = Union[Const, Var, Anon]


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
    op: str  # "=", "!=", "<", "<="


Literal = Union[Pos, Neg, Cmp]


@dataclass(frozen=True)
class Rule:
    head: Atom
    body: tuple[Literal, ...]


@dataclass
class Program:
    facts: list[Atom]
    rules: list[Rule]
    queries: list[Atom]
    counts: list[bool] = field(default_factory=list)


def sortkey(v: Value) -> tuple[int, int, bytes]:
    if isinstance(v, int):
        return (0, v, b"")
    if isinstance(v, Str):
        return (2, 0, v.s.encode("latin-1"))
    return (1, 0, v.encode("latin-1"))


Fact = tuple[str, tuple[Value, ...]]
