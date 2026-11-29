"""Bottom-up evaluation."""
from typing import Iterator

from dtypes import Anon, Atom, Clause, Cmp, Const, Fact, Neg, Pos, Row, Rule, Term, Value, Var
from dtypes import vkey
from static import stratify


class _Rel:
    """A set of rows with lazily built per-column indexes."""

    def __init__(self) -> None:
        self.rows: set[Row] = set()
        self.idx: dict[int, dict[Value, list[Row]]] = {}

    def add(self, r: Row) -> bool:
        if r in self.rows:
            return False
        self.rows.add(r)
        for col, d in self.idx.items():
            d.setdefault(r[col], []).append(r)
        return True

    def lookup(self, col: int, v: Value) -> list[Row]:
        d = self.idx.get(col)
        if d is None:
            d = {}
            for r in self.rows:
                d.setdefault(r[col], []).append(r)
            self.idx[col] = d
        return d.get(v, [])


_EMPTY = _Rel()
Env = dict[str, Value]


def _match(atom: Atom, rel: _Rel, env: Env) -> Iterator[Env]:
    """Yield extensions of env matching atom against rows of rel."""
    key: tuple[int, Value] | None = None
    for i, t in enumerate(atom.args):
        if isinstance(t, Const):
            key = (i, t.value)
            break
        if isinstance(t, Var) and t.name in env:
            key = (i, env[t.name])
            break
    cands = rel.lookup(key[0], key[1]) if key is not None else rel.rows
    for r in cands:
        e = env
        copied = False
        ok = True
        for t, v in zip(atom.args, r):
            if isinstance(t, Const):
                if t.value != v or type(t.value) is not type(v):
                    ok = False
                    break
            elif isinstance(t, Var):
                if t.name in e:
                    b = e[t.name]
                    if b != v or type(b) is not type(v):
                        ok = False
                        break
                else:
                    if not copied:
                        e = dict(e)
                        copied = True
                    e[t.name] = v
        if ok:
            yield e


def _val(t: Term, env: Env) -> Value:
    if isinstance(t, Const):
        return t.value
    assert isinstance(t, Var)
    return env[t.name]


def _same(a: Value, b: Value) -> bool:
    return type(a) is type(b) and a == b


def _cmp(op: str, a: Value, b: Value) -> bool:
    if op == "=":
        return _same(a, b)
    if op == "!=":
        return not _same(a, b)
    if op == "<":
        return vkey(a) < vkey(b)
    return vkey(a) <= vkey(b)


def _neg_holds(atom: Atom, rel: _Rel, env: Env) -> bool:
    for _ in _match(atom, rel, env):
        return False
    return True


def _fire(rule: Rule, delta_pos: int | None, model: dict[str, _Rel],
          delta: dict[str, _Rel]) -> Iterator[Row]:
    pos = [(i, lit.atom) for i, lit in enumerate(rule.body) if isinstance(lit, Pos)]
    rest = [lit for lit in rule.body if not isinstance(lit, Pos)]

    def go(k: int, env: Env) -> Iterator[Row]:
        if k == len(pos):
            for lit in rest:
                if isinstance(lit, Neg):
                    if not _neg_holds(lit.atom, model.get(lit.atom.pred, _EMPTY), env):
                        return
                elif isinstance(lit, Cmp):
                    if not _cmp(lit.op, _val(lit.left, env), _val(lit.right, env)):
                        return
            yield tuple(_val(t, env) for t in rule.head.args)
            return
        i, a = pos[k]
        src = delta if i == delta_pos else model
        for e in _match(a, src.get(a.pred, _EMPTY), env):
            yield from go(k + 1, e)

    yield from go(0, {})


def compute_model(clauses: list[Clause]) -> dict[str, set[Row]]:
    """Compute the stratified model of the program's facts and rules."""
    strata = stratify(clauses)
    model: dict[str, _Rel] = {}
    for c in clauses:
        if isinstance(c, Fact):
            row = tuple(t.value for t in c.atom.args if isinstance(t, Const))
            model.setdefault(c.atom.pred, _Rel()).add(row)
    rules = [c for c in clauses if isinstance(c, Rule)]
    top = max(strata.values(), default=0)
    for lvl in range(top + 1):
        rs = [r for r in rules if strata[r.head.pred] == lvl]
        if not rs:
            continue
        delta: dict[str, _Rel] = {}
        for r in rs:
            new = list(_fire(r, None, model, delta))
            for row in new:
                if model.setdefault(r.head.pred, _Rel()).add(row):
                    delta.setdefault(r.head.pred, _Rel()).add(row)
        while delta:
            cur = delta
            delta = {}
            for r in rs:
                for i, lit in enumerate(r.body):
                    if isinstance(lit, Pos) and strata[lit.atom.pred] == lvl \
                            and lit.atom.pred in cur:
                        new = list(_fire(r, i, model, cur))
                        for row in new:
                            if model.setdefault(r.head.pred, _Rel()).add(row):
                                delta.setdefault(r.head.pred, _Rel()).add(row)
    return {p: rel.rows for p, rel in model.items()}
