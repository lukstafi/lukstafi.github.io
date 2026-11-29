"""Core types of the Datalog interpreter."""
from __future__ import annotations
from dataclasses import dataclass
from typing import Union

Value = Union[int, str]  # integer or identifier
Tuple_ = tuple[Value, ...]
Model = dict[str, set[Tuple_]]


class DatalogError(Exception):
    """A static error; category is parse, arity, unsafe or unstratifiable."""

    def __init__(self, category: str) -> None:
        super().__init__(category)
        self.category = category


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
    equal: bool  # True for '=', False for '!='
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


Clause = Union[Fact, Rule, Query]
