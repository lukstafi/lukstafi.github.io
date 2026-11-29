"""Bottom-up evaluation."""
from dtypes import (Anon, Atom, Cmp, Const, Fact, Model, Neg, Pos, Program,
                    Rule, Value, Var, value_key)

Env = dict[str, Value]


class _Store:
    def __init__(self) -> None:
        self.facts: Model = {}
        self.idx: dict[tuple[str, int, Value], list[Fact]] = {}

    def add(self, pred: str, f: Fact) -> bool:
        s = self.facts.setdefault(pred, set())
        if f in s:
            return False
        s.add(f)
        for i, v in enumerate(f):
            self.idx.setdefault((pred, i, v), []).append(f)
        return True


def _match(a: Atom, f: Fact, env: Env) -> Env | None:
    """Extend env so that atom a matches fact f, or None."""
    new = env
    copied = False
    for t, v in zip(a.args, f):
        if isinstance(t, Const):
            if t.value != v or type(t.value) is not type(v):
                return None
        elif isinstance(t, Var):
            if t.name in new:
                if new[t.name] != v or type(new[t.name]) is not type(v):
                    return None
            else:
                if not copied:
                    new = dict(new)
                    copied = True
                new[t.name] = v
    return new


def _candidates(a: Atom, env: Env, st: _Store) -> list[Fact] | set[Fact]:
    best: list[Fact] | None = None
    for i, t in enumerate(a.args):
        v: Value | None = None
        if isinstance(t, Const):
            v = t.value
        elif isinstance(t, Var) and t.name in env:
            v = env[t.name]
        if v is not None:
            c = st.idx.get((a.pred, i, v), [])
            if best is None or len(c) < len(best):
                best = c
    if best is not None:
        return best
    return st.facts.get(a.pred, set())


def _val(t: Const | Var | Anon, env: Env) -> Value:
    if isinstance(t, Const):
        return t.value
    assert isinstance(t, Var)
    return env[t.name]


def _same(x: Value, y: Value) -> bool:
    return type(x) is type(y) and x == y


def _tail_ok(r: Rule, env: Env, st: _Store) -> bool:
    for lit in r.body:
        if isinstance(lit, Cmp):
            a, b = _val(lit.left, env), _val(lit.right, env)
            if lit.op == "=":
                ok = _same(a, b)
            elif lit.op == "!=":
                ok = not _same(a, b)
            elif lit.op == "<":
                ok = value_key(a) < value_key(b)
            else:
                ok = value_key(a) <= value_key(b)
            if not ok:
                return False
        elif isinstance(lit, Neg):
            for f in _candidates(lit.atom, env, st):
                if _match(lit.atom, f, env) is not None:
                    return False
    return True


def _fire(r: Rule, positives: list[Atom], k: int, env: Env, st: _Store,
          delta_at: int, delta: set[Fact], out: list[Fact]) -> None:
    if k == len(positives):
        if _tail_ok(r, env, st):
            out.append(tuple(_val(t, env) for t in r.head.args))
        return
    a = positives[k]
    cands = delta if k == delta_at else _candidates(a, env, st)
    for f in list(cands):
        e = _match(a, f, env)
        if e is not None:
            _fire(r, positives, k + 1, e, st, delta_at, delta, out)


def evaluate(p: Program, strata: dict[str, int]) -> Model:
    """Compute the stratified model of the program given a stratification."""
    st = _Store()
    for fa in p.facts:
        st.add(fa.pred, tuple(t.value for t in fa.args if isinstance(t, Const)))
    top = max(strata.values(), default=0)
    for level in range(top + 1):
        rules = [r for r in p.rules if strata[r.head.pred] == level]
        if not rules:
            continue
        plans = []
        for r in rules:
            pos = [lit.atom for lit in r.body if isinstance(lit, Pos)]
            rec = [i for i, a in enumerate(pos) if strata.get(a.pred, 0) == level]
            plans.append((r, pos, rec))
        # round 0: everything fires over the full store
        delta: dict[str, set[Fact]] = {}
        out: list[Fact]
        for r, pos, rec in plans:
            out = []
            _fire(r, pos, 0, {}, st, -1, set(), out)
            for f in out:
                if st.add(r.head.pred, f):
                    delta.setdefault(r.head.pred, set()).add(f)
        while delta:
            new: dict[str, set[Fact]] = {}
            for r, pos, rec in plans:
                for i in rec:
                    d = delta.get(pos[i].pred)
                    if not d:
                        continue
                    out = []
                    _fire(r, pos, 0, {}, st, i, d, out)
                    for f in out:
                        if st.add(r.head.pred, f):
                            new.setdefault(r.head.pred, set()).add(f)
            delta = new
    return st.facts
