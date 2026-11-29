"""Core types of the Datalog interpreter."""
from __future__ import annotations
from dataclasses import dataclass
from enum import Enum
from typing import Union


class ParseError(Exception):
    """Raised by the lexer or parser on malformed input."""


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


@dataclass(frozen=True)
class Token:
    kind: TokKind
    text: str


# A value is an integer or an identifier.
Value = Union[int, str]


@dataclass(frozen=True)
class Var:
    name: str


@dataclass(frozen=True)
class Anon:
    pass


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
    right: Term
    equal: bool  # True for "=", False for "!="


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


Clause = Union[Fact, Rule, Query]

# A ground fact's argument tuple.
Row = tuple[Value, ...]
