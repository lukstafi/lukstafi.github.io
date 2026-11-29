"""Evaluation: stratified semi-naive bottom-up."""
from render import sort_key
from dtypes import Anon, Atom, Cmp, Const, Model, Neg, Pos, Program, Row, Rule, Value, Var

_Env = dict[str, Value]


class _Store:
    """Rows of every predicate with lazily built, incrementally maintained indexes."""

    def __init__(self) -> None:
        self.rows: Model = {}
        self.idx: dict[tuple[str, tuple[int, ...]], dict[Row, list[Row]]] = {}

    def add(self, pred: str, row: Row) -> bool:
        s = self.rows.setdefault(pred, set())
        if row in s:
            return False
        s.add(row)
        for (p, cols), ix in self.idx.items():
            if p == pred:
                ix.setdefault(tuple(row[c] for c in cols), []).append(row)
        return True

    def lookup(self, pred: str, cols: tuple[int, ...], key: Row) -> list[Row]:
        if not cols:
            return list(self.rows.get(pred, ()))
        ix = self.idx.get((pred, cols))
        if ix is None:
            ix = {}
            for row in self.rows.get(pred, ()):
                ix.setdefault(tuple(row[c] for c in cols), []).append(row)
            self.idx[(pred, cols)] = ix
        return ix.get(key, [])


def _match(a: Atom, rows: list[Row], env: _Env) -> list[_Env]:
    out: list[_Env] = []
    for row in rows:
        e = env
        copied = False
        ok = True
        for t, v in zip(a.args, row):
            if isinstance(t, Var):
                if t.name in e:
                    if e[t.name] != v:
                        ok = False
                        break
                else:
                    if not copied:
                        e = dict(e)
                        copied = True
                    e[t.name] = v
        if ok:
            out.append(e)
    return out


def _bound_cols(a: Atom, env: _Env) -> tuple[tuple[int, ...], Row]:
    cols: list[int] = []
    key: list[Value] = []
    for i, t in enumerate(a.args):
        if isinstance(t, Const):
            cols.append(i)
            key.append(t.value)
        elif isinstance(t, Var) and t.name in env:
            cols.append(i)
            key.append(env[t.name])
    return tuple(cols), tuple(key)


def _val(t: Const | Var | Anon, env: _Env) -> Value:
    if isinstance(t, Const):
        return t.value
    assert isinstance(t, Var)
    return env[t.name]


def _fire(rule: Rule, store: _Store, delta_pos: int, delta: dict[str, list[Row]]) -> list[Row]:
    """All head rows derived by the rule; the positive literal at delta_pos (or -1) reads delta."""
    pos = [i for i, lit in enumerate(rule.body) if isinstance(lit, Pos)]
    order = ([delta_pos] if delta_pos >= 0 else []) + [i for i in pos if i != delta_pos]
    rest = [lit for lit in rule.body if not isinstance(lit, Pos)]
    envs: list[_Env] = [{}]
    for i in order:
        lit = rule.body[i]
        assert isinstance(lit, Pos)
        a = lit.atom
        nxt: list[_Env] = []
        for env in envs:
            cols, key = _bound_cols(a, env)
            if i == delta_pos:
                rows = [r for r in delta.get(a.pred, []) if all(r[c] == k for c, k in zip(cols, key))]
            else:
                rows = store.lookup(a.pred, cols, key)
            nxt.extend(_match(a, rows, env))
        envs = nxt
        if not envs:
            return []
    out: list[Row] = []
    for env in envs:
        ok = True
        for lit in rest:
            if isinstance(lit, Cmp):
                lv = _val(lit.left, env)
                rv = _val(lit.right, env)
                if lit.op == "=":
                    good = lv == rv
                elif lit.op == "!=":
                    good = lv != rv
                else:
                    a, b = sort_key(lv), sort_key(rv)
                    good = a < b if lit.op == "<" else a <= b
                if not good:
                    ok = False
                    break
            else:
                assert isinstance(lit, Neg)
                cols, key = _bound_cols(lit.atom, env)
                if store.lookup(lit.atom.pred, cols, key):
                    ok = False
                    break
        if ok:
            out.append(tuple(_val(t, env) for t in rule.head.args))
    return out


def evaluate(p: Program, strat: dict[str, int]) -> Model:
    """Compute the stratified model of the program."""
    store = _Store()
    for f in p.facts:
        store.add(f.pred, tuple(t.value for t in f.args if isinstance(t, Const)))
    k = max(strat.values(), default=0)
    for level in range(k + 1):
        rules = [r for r in p.rules if strat[r.head.pred] == level]
        if not rules:
            continue
        delta: dict[str, list[Row]] = {}
        for r in rules:
            for row in _fire(r, store, -1, {}):
                if store.add(r.head.pred, row):
                    delta.setdefault(r.head.pred, []).append(row)
        while delta:
            new: dict[str, list[Row]] = {}
            for r in rules:
                for i, lit in enumerate(r.body):
                    if isinstance(lit, Pos) and lit.atom.pred in delta and strat[lit.atom.pred] == level:
                        for row in _fire(r, store, i, delta):
                            if store.add(r.head.pred, row):
                                new.setdefault(r.head.pred, []).append(row)
            delta = new
    return store.rows
