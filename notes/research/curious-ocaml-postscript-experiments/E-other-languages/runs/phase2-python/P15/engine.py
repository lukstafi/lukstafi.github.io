"""Stratified bottom-up evaluation (spec section 5)."""
from typing import Iterator

from dltypes import (value_key, Anon, Atom, Clause, Cmp, Const, Fact, Model, Neg, Pos,
                     Rule, Term, Tuple_, Value, Var)


def stratify(clauses: list[Clause]) -> dict[str, int]:
    """Assign each predicate a minimal stratum number satisfying the edge constraints."""
    s: dict[str, int] = {}
    edges: list[tuple[str, str, int]] = []
    for c in clauses:
        if isinstance(c, Rule):
            s.setdefault(c.head.pred, 0)
            for lit in c.body:
                if not isinstance(lit, Cmp):
                    s.setdefault(lit.atom.pred, 0)
                    edges.append((c.head.pred, lit.atom.pred, 1 if isinstance(lit, Neg) else 0))
    changed = True
    while changed:
        changed = False
        for h, q, w in edges:
            if s[h] < s[q] + w:
                s[h] = s[q] + w
                changed = True
    return s


class _Store:
    """Facts with lazily built single-column indexes."""

    def __init__(self) -> None:
        self.facts: Model = {}
        self.index: dict[tuple[str, int], dict[Value, list[Tuple_]]] = {}

    def add(self, pred: str, t: Tuple_) -> bool:
        fs = self.facts.setdefault(pred, set())
        if t in fs:
            return False
        fs.add(t)
        for (p, pos), idx in self.index.items():
            if p == pred:
                idx.setdefault(t[pos], []).append(t)
        return True

    def lookup(self, pred: str, pos: int, v: Value) -> list[Tuple_]:
        key = (pred, pos)
        idx = self.index.get(key)
        if idx is None:
            idx = {}
            for t in self.facts.get(pred, ()):
                idx.setdefault(t[pos], []).append(t)
            self.index[key] = idx
        return idx.get(v, [])


Binding = dict[str, Value]


def _val(t: Term, b: Binding) -> Value | None:
    if isinstance(t, Const):
        return t.value
    if isinstance(t, Var):
        return b.get(t.name)
    return None


def _match(a: Atom, b: Binding, store: _Store, delta: set[Tuple_] | None) -> Iterator[Binding]:
    bound_pos = -1
    bound_val: Value = 0
    for i, t in enumerate(a.args):
        v = _val(t, b)
        if v is not None:
            bound_pos, bound_val = i, v
            break
    cands: list[Tuple_] | set[Tuple_]
    if delta is not None:
        cands = delta
    elif bound_pos >= 0:
        cands = store.lookup(a.pred, bound_pos, bound_val)
    else:
        cands = store.facts.get(a.pred, set())
    for tup in list(cands):
        nb = b
        copied = False
        ok = True
        for t, v in zip(a.args, tup):
            if isinstance(t, Anon):
                continue
            cur = _val(t, nb)
            if cur is None:
                assert isinstance(t, Var)
                if not copied:
                    nb = dict(nb)
                    copied = True
                nb[t.name] = v
            elif cur != v:
                ok = False
                break
        if ok:
            yield nb


def _neg_holds(a: Atom, b: Binding, store: _Store) -> bool:
    for tup in store.facts.get(a.pred, ()):
        if all(isinstance(t, Anon) or _val(t, b) == v for t, v in zip(a.args, tup)):
            return False
    return True


def _cmp_holds(lit: Cmp, b: Binding) -> bool:
    l, r = _val(lit.left, b), _val(lit.right, b)
    assert l is not None and r is not None
    if lit.op == "=":
        return l == r
    if lit.op == "!=":
        return l != r
    kl, kr = value_key(l), value_key(r)
    return kl < kr if lit.op == "<" else kl <= kr


def _fire(rule: Rule, store: _Store, delta_at: int, delta: set[Tuple_] | None) -> list[Tuple_]:
    pos = [(i, lit.atom) for i, lit in enumerate(rule.body) if isinstance(lit, Pos)]
    others = [lit for lit in rule.body if not isinstance(lit, Pos)]
    out: list[Tuple_] = []

    def go(k: int, b: Binding) -> None:
        if k == len(pos):
            for lit in others:
                if isinstance(lit, Neg):
                    if not _neg_holds(lit.atom, b, store):
                        return
                elif isinstance(lit, Cmp):
                    if not _cmp_holds(lit, b):
                        return
            head = tuple(_val(t, b) for t in rule.head.args)
            out.append(head)  # type: ignore[arg-type]
            return
        i, a = pos[k]
        for nb in _match(a, b, store, delta if i == delta_at else None):
            go(k + 1, nb)

    go(0, {})
    return out


def evaluate(clauses: list[Clause]) -> Model:
    """Compute the model of an error-free program."""
    strata = stratify(clauses)
    store = _Store()
    for c in clauses:
        if isinstance(c, Fact):
            store.add(c.atom.pred, tuple(t.value for t in c.atom.args if isinstance(t, Const)))
    rules = [c for c in clauses if isinstance(c, Rule)]
    top = max(strata.values(), default=0)
    for lvl in range(top + 1):
        rs = [r for r in rules if strata[r.head.pred] == lvl]
        if not rs:
            continue
        delta: dict[str, set[Tuple_]] = {}
        for r in rs:
            for h in _fire(r, store, -1, None):
                if store.add(r.head.pred, h):
                    delta.setdefault(r.head.pred, set()).add(h)
        while delta:
            new: dict[str, set[Tuple_]] = {}
            for r in rs:
                for i, lit in enumerate(r.body):
                    if isinstance(lit, Pos) and lit.atom.pred in delta \
                            and strata.get(lit.atom.pred, -1) == lvl:
                        for h in _fire(r, store, i, delta[lit.atom.pred]):
                            if store.add(r.head.pred, h):
                                new.setdefault(r.head.pred, set()).add(h)
            delta = new
    return store.facts
