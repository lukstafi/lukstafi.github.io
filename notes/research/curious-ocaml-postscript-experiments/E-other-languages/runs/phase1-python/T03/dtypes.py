"""Core types of the Datalog interpreter."""
from __future__ import annotations
from dataclasses import dataclass
from typing import Union

Value = Union[int, str]  # int: integer; str: identifier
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
    equal: bool  # True for "=", False for "!="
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


Model = dict[str, set[Fact]]
