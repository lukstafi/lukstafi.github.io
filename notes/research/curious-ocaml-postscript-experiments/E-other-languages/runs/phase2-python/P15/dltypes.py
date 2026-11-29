"""Shared types for the Datalog interpreter."""
from __future__ import annotations

from dataclasses import dataclass
from enum import Enum
from typing import Union

# A value is an integer or an identifier (spelling).  Identifiers are ASCII.
@dataclass(frozen=True)
class Str:
    """A string value (contents as latin-1 text); distinct from identifiers."""
    s: str


Value = Union[int, str, Str]
Tuple_ = tuple[Value, ...]


class ParseError(Exception):
    """Raised by the lexer or parser when the input violates sections 2-3."""


class TokKind(Enum):
    LOWER = "lower"
    NOT = "not"
    UPPER = "upper"
    ANON = "anon"
    INT = "int"
    LPAREN = "("
    RPAREN = ")"
    COMMA = ","
    DOT = "."
    IMPLIES = ":-"
    QUERY = "?-"
    EQ = "="
    NEQ = "!="
    LT = "<"
    LE = "<="
    STRING = "string"
    COUNT = "count"


@dataclass(frozen=True)
class Token:
    kind: TokKind
    text: str


@dataclass(frozen=True)
class Var:
    """A named variable."""
    name: str


@dataclass(frozen=True)
class Anon:
    """The anonymous variable."""


@dataclass(frozen=True)
class Const:
    value: Value


Term = Union[Var, Anon, Const]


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
    op: str  # "=", "!=", "<" or "<="
    right: Term


Literal = Union[Pos, Neg, Cmp]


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


Clause = Union[Fact, Rule, Query]

# The model: predicate name -> set of ground tuples.
Model = dict[str, set[Tuple_]]


def value_key(v: Value) -> tuple[int, int, str]:
    """Sort key: integers, then identifiers, then strings."""
    if isinstance(v, int):
        return (0, v, "")
    if isinstance(v, Str):
        return (2, 0, v.s)
    return (1, 0, v)
