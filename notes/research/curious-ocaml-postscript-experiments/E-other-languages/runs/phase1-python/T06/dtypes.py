"""Core types of the Datalog interpreter."""
from __future__ import annotations

from dataclasses import dataclass
from enum import Enum

Value = int | str  # integer, or identifier spelling
Tuple_ = tuple[Value, ...]
Model = dict[str, set[Tuple_]]  # predicate name -> set of ground tuples


class ParseError(Exception):
    """Raised for any lexical or grammatical error."""


class Kind(Enum):
    LOWER = 1
    NOT = 2
    UPPER = 3
    ANON = 4
    INT = 5
    PUNCT = 6


@dataclass(frozen=True)
class Token:
    kind: Kind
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
    equal: bool  # True for '=', False for '!='


Literal = Pos | Neg | Cmp


@dataclass(frozen=True)
class Rule:
    head: Atom
    body: tuple[Literal, ...]


@dataclass
class Program:
    facts: list[Atom]
    rules: list[Rule]
    queries: list[Atom]  # in program order
