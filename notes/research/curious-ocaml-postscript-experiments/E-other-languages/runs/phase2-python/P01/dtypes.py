"""Core types of the Datalog interpreter."""
from __future__ import annotations

from dataclasses import dataclass, field
from enum import Enum
from typing import Union

# A value is an integer or an identifier (a str).
@dataclass(frozen=True)
class Str:
    """A string value (distinct from identifiers, which are plain str)."""

    s: str


Value = Union[int, str, Str]
# A ground fact's argument tuple.
Row = tuple[Value, ...]


class ParseError(Exception):
    """Raised for any lexical or grammatical error."""


class Kind(Enum):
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
    kind: Kind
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
    op: str  # "=", "!=", "<" or "<="
    left: Term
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
    counts: list[bool] = field(default_factory=list)  # parallel to queries


class StaticError(Exception):
    """A static error; category is parse, arity, unsafe or unstratifiable."""

    def __init__(self, category: str) -> None:
        super().__init__(category)
        self.category = category


# Model: predicate name -> set of rows.
Model = dict[str, set[Row]]
