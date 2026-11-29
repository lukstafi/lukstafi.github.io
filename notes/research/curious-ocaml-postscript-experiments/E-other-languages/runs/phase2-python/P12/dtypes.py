"""Core types of the Datalog interpreter."""
from __future__ import annotations
from dataclasses import dataclass
from typing import Union

@dataclass(frozen=True)
class Strv:
    """A string value (contents as latin-1 text)."""
    s: str


Value = Union[int, str, Strv]  # int: integer; str: identifier; Strv: string
Fact = tuple[Value, ...]  # argument values of a ground fact


class ParseError(Exception):
    """Input violates the lexical or grammatical rules."""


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
    op: str  # "=", "!=", "<", "<="
    right: Term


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
    counts: list[bool]


Model = dict[str, set[Fact]]


def value_key(v: Value) -> tuple[int, int, str]:
    """Sort key: integers, then identifiers, then strings."""
    if isinstance(v, int):
        return (0, v, "")
    if isinstance(v, Strv):
        return (2, 0, v.s)
    return (1, 0, v)
