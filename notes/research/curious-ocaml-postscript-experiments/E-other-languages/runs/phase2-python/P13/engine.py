"""Bottom-up evaluation."""
from typing import Iterable

from checks import stratify
from dtypes import sortkey,  Anon, Atom, Cmp, Const, Neg, Pos, Program, Rule, Value, Var

Tup = tuple[Value, ...]


class _Rel:
    """A set of tuples with per-position indexes."""

    def __init__(self) -> None:
        self.rows: set[Tup] = set()
        self.index: dict[tuple[int, Value], list[Tup]] = {}

    def add(self, t: Tup) -> bool:
        if t in self.rows:
            return False
        self.rows.add(t)
        for i, v in enumerate(t):
            self.index.setdefault((i, v), []).append(t)
        return True


def _candidates(rel: _Rel, atom: Atom, env: dict[str, Value]) -> Iterable[Tup]:
    best: list[Tup] | None = None
    for i, t in enumerate(atom.args):
        v: Value
        if isinstance(t, Const):
            v = t.value
        elif isinstance(t, Var) and t.name in env:
            v = env[t.name]
        else:
            continue
        lst = rel.index.get((i, v))
        if lst is None:
            return ()
        if best is None or len(lst) < len(best):
            best = lst
    return rel.rows if best is None else best


def _match(atom: Atom, row: Tup, env: dict[str, Value]) -> dict[str, Value] | None:
    new = env
    copied = False
    for t, v in zip(atom.args, row):
        if isinstance(t, Const):
            if t.value != v:
                return None
        elif isinstance(t, Var):
            if t.name in new:
                if new[t.name] != v:
                    return None
            else:
                if not copied:
                    new = dict(new)
                    copied = True
                new[t.name] = v
    return new


def _val(t: object, env: dict[str, Value]) -> Value:
    if isinstance(t, Const):
        return t.value
    assert isinstance(t, Var)
    return env[t.name]


def _fire(rule: Rule, rels: dict[str, _Rel], delta: dict[str, _Rel] | None,
          delta_idx: int, out: set[Tup]) -> None:
    pos = [lit.atom for lit in rule.body if isinstance(lit, Pos)]
    rest = [lit for lit in rule.body if not isinstance(lit, Pos)]
    empty = _Rel()

    def check(env: dict[str, Value]) -> bool:
        for lit in rest:
            if isinstance(lit, Neg):
                rel = rels.get(lit.atom.pred, empty)
                for row in _candidates(rel, lit.atom, env):
                    ok = True
                    for t, v in zip(lit.atom.args, row):
                        if isinstance(t, Anon):
                            continue
                        if _val(t, env) != v:
                            ok = False
                            break
                    if ok:
                        return False
            elif isinstance(lit, Cmp):
                a, b = _val(lit.left, env), _val(lit.right, env)
                if lit.op == "=":
                    r = a == b
                elif lit.op == "!=":
                    r = a != b
                elif lit.op == "<":
                    r = sortkey(a) < sortkey(b)
                else:
                    r = sortkey(a) <= sortkey(b)
                if not r:
                    return False
        return True

    def go(k: int, env: dict[str, Value]) -> None:
        if k == len(pos):
            if check(env):
                out.add(tuple(_val(t, env) for t in rule.head.args))
            return
        a = pos[k]
        if k == delta_idx and delta is not None:
            rel = delta.get(a.pred, empty)
        else:
            rel = rels.get(a.pred, empty)
        for row in list(_candidates(rel, a, env)):
            e = _match(a, row, env)
            if e is not None:
                go(k + 1, e)

    go(0, {})


def compute_model(prog: Program) -> dict[str, set[tuple[Value, ...]]]:
    """Return the stratified model as a map from predicate name to its set of tuples."""
    strata = stratify(prog)
    rels: dict[str, _Rel] = {}
    for f in prog.facts:
        rels.setdefault(f.pred, _Rel()).add(
            tuple(t.value for t in f.args if isinstance(t, Const)))
    top = max(strata.values(), default=0)
    for i in range(top + 1):
        rules = [r for r in prog.rules if strata[r.head.pred] == i]
        if not rules:
            continue
        # round 0: everything in full
        delta: dict[str, _Rel] = {}
        for r in rules:
            out: set[Tup] = set()
            _fire(r, rels, None, -1, out)
            for t in out:
                if rels.setdefault(r.head.pred, _Rel()).add(t):
                    delta.setdefault(r.head.pred, _Rel()).add(t)
        while delta:
            new: dict[str, set[Tup]] = {}
            for r in rules:
                pos = [lit.atom for lit in r.body if isinstance(lit, Pos)]
                for k, a in enumerate(pos):
                    if strata[a.pred] == i and a.pred in delta:
                        _fire(r, rels, delta, k, new.setdefault(r.head.pred, set()))
            delta = {}
            for p, ts in new.items():
                for t in ts:
                    if rels.setdefault(p, _Rel()).add(t):
                        delta.setdefault(p, _Rel()).add(t)
    return {p: r.rows for p, r in rels.items()}
