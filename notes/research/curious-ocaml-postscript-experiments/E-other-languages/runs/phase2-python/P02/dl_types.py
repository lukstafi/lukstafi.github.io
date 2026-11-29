"""Core types of the Datalog interpreter."""
from __future__ import annotations
from dataclasses import dataclass
from typing import Union

Value = Union[int, str, bytes]  # integer, identifier (str) or string constant (bytes)
Tuple_ = tuple[Value, ...]
Model = dict[str, set[Tuple_]]


def value_key(v: Value) -> tuple[int, int, bytes]:
    """Sort key: integers, then identifiers, then strings."""
    if isinstance(v, int):
        return (0, v, b"")
    if isinstance(v, str):
        return (1, 0, v.encode("ascii"))
    return (2, 0, v)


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
    op: str  # one of = != < <=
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
