"""Bottom-up stratified evaluation (spec section 5)."""
from dtypes import (Clause, Model, Fact, Rule, Atom, Pos, Neg, Cmp, Const, Var,
                    Anon, Term, Value, GroundFact, Literal)
from static import stratify
from render import value_key

Binding = dict[str, Value]
Index = dict[tuple[str, int], dict[Value, list[GroundFact]]]


def _term_value(t: Term, b: Binding) -> Value:
    if isinstance(t, Const):
        return t.value
    assert isinstance(t, Var)
    return b[t.name]


def _match(atom: Atom, fact: GroundFact, b: Binding) -> Binding | None:
    nb = b
    copied = False
    for t, v in zip(atom.args, fact):
        if isinstance(t, Const):
            if t.value != v or type(t.value) is not type(v):
                return None
        elif isinstance(t, Var):
            if t.name in nb:
                cur = nb[t.name]
                if cur != v or type(cur) is not type(v):
                    return None
            else:
                if not copied:
                    nb = dict(nb)
                    copied = True
                nb[t.name] = v
    return nb


def _eq(a: Value, b: Value) -> bool:
    return type(a) is type(b) and a == b


def _cmp(op: str, a: Value, b: Value) -> bool:
    if op == "=":
        return _eq(a, b)
    if op == "!=":
        return not _eq(a, b)
    ka, kb = value_key(a), value_key(b)
    return ka < kb if op == "<" else ka <= kb


def _neg_holds(atom: Atom, b: Binding, model: Model) -> bool:
    """True when no model fact matches the atom under b (anonymous matches anything)."""
    pat: list[Value | None] = []
    for t in atom.args:
        pat.append(None if isinstance(t, Anon) else _term_value(t, b))
    for f in model.get(atom.pred, ()):
        ok = True
        for p, v in zip(pat, f):
            if p is not None and not _eq(p, v):
                ok = False
                break
        if ok:
            return False
    return True


def _candidates(atom: Atom, b: Binding, model: Model, index: Index) -> list[GroundFact] | set[GroundFact]:
    for k, t in enumerate(atom.args):
        val: Value | None = None
        if isinstance(t, Const):
            val = t.value
        elif isinstance(t, Var) and t.name in b:
            val = b[t.name]
        if val is not None:
            return index.get((atom.pred, k), {}).get(val, [])
    return model.get(atom.pred, set())


def _fire(rule: Rule, model: Model, index: Index, delta: dict[str, list[GroundFact]],
          dpos: int | None) -> set[GroundFact]:
    """Derive head facts; body atom at position dpos (if any) ranges over delta only."""
    out: set[GroundFact] = set()
    pos_idx = [i for i, lit in enumerate(rule.body) if isinstance(lit, Pos)]
    others = [lit for lit in rule.body if not isinstance(lit, Pos)]

    def finish(b: Binding) -> None:
        for lit in others:
            if isinstance(lit, Cmp):
                if not _cmp(lit.op, _term_value(lit.left, b), _term_value(lit.right, b)):
                    return
            elif isinstance(lit, Neg):
                if not _neg_holds(lit.atom, b, model):
                    return
        out.add(tuple(_term_value(t, b) for t in rule.head.args))

    def go(k: int, b: Binding) -> None:
        if k == len(pos_idx):
            finish(b)
            return
        i = pos_idx[k]
        lit = rule.body[i]
        assert isinstance(lit, Pos)
        if i == dpos:
            cands: list[GroundFact] | set[GroundFact] = delta.get(lit.atom.pred, [])
        else:
            cands = _candidates(lit.atom, b, model, index)
        for f in list(cands):
            nb = _match(lit.atom, f, b)
            if nb is not None:
                go(k + 1, nb)

    go(0, {})
    return out


def compute_model(clauses: list[Clause]) -> Model:
    """The model of a statically correct program."""
    strata = stratify(clauses)
    model: Model = {}
    index: Index = {}

    def add(pred: str, f: GroundFact) -> bool:
        s = model.setdefault(pred, set())
        if f in s:
            return False
        s.add(f)
        for k, v in enumerate(f):
            index.setdefault((pred, k), {}).setdefault(v, []).append(f)
        return True

    for c in clauses:
        if isinstance(c, Fact):
            add(c.atom.pred, tuple(t.value for t in c.atom.args if isinstance(t, Const)))
    rules = [c for c in clauses if isinstance(c, Rule)]
    top = max(strata.values(), default=0)
    for i in range(top + 1):
        srules = [r for r in rules if strata[r.head.pred] == i]
        if not srules:
            continue
        delta: dict[str, list[GroundFact]] = {}
        for r in srules:
            for f in _fire(r, model, index, {}, None):
                if add(r.head.pred, f):
                    delta.setdefault(r.head.pred, []).append(f)
        while delta:
            new: dict[str, list[GroundFact]] = {}
            for r in srules:
                for k, lit in enumerate(r.body):
                    if isinstance(lit, Pos) and strata[lit.atom.pred] == i and lit.atom.pred in delta:
                        for f in _fire(r, model, index, delta, k):
                            if add(r.head.pred, f):
                                new.setdefault(r.head.pred, []).append(f)
            delta = new
    return model
