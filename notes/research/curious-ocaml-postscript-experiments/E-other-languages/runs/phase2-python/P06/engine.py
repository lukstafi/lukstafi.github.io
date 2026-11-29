"""Bottom-up evaluation."""
from collections.abc import Iterator

from checks import stratify
from dtypes import Anon, Atom, Cmp, Const, Model, Neg, Pos, Program, Rule, Term, Tuple_, Value, Var, vkey

Binding = dict[str, Value]


def _match(atom: Atom, tup: Tuple_, b: Binding) -> Binding | None:
    """Extend binding b so atom matches tup, or None."""
    nb = b
    copied = False
    for t, v in zip(atom.args, tup):
        if isinstance(t, Const):
            if t.value != v or type(t.value) is not type(v):
                return None
        elif isinstance(t, Var):
            if t.name in nb:
                w = nb[t.name]
                if w != v or type(w) is not type(v):
                    return None
            else:
                if not copied:
                    nb = dict(nb)
                    copied = True
                nb[t.name] = v
    return nb


def _val(t: Term, b: Binding) -> Value:
    if isinstance(t, Const):
        return t.value
    assert isinstance(t, Var)
    return b[t.name]


def _same(x: Value, y: Value) -> bool:
    return type(x) is type(y) and x == y


def _join(positives: list[tuple[Atom, set[Tuple_] | list[Tuple_]]], k: int,
          b: Binding) -> Iterator[Binding]:
    if k == len(positives):
        yield b
        return
    atom, rel = positives[k]
    for tup in rel:
        nb = _match(atom, tup, b)
        if nb is not None:
            yield from _join(positives, k + 1, nb)


def _holds(rule: Rule, b: Binding, model: Model) -> bool:
    for lit in rule.body:
        if isinstance(lit, Cmp):
            x, y = _val(lit.left, b), _val(lit.right, b)
            if lit.op == "=":
                ok = _same(x, y)
            elif lit.op == "!=":
                ok = not _same(x, y)
            elif lit.op == "<":
                ok = vkey(x) < vkey(y)
            else:
                ok = vkey(x) <= vkey(y)
            if not ok:
                return False
        elif isinstance(lit, Neg):
            found = False
            for tup in model.get(lit.atom.pred, ()):
                if _match(lit.atom, tup, b) is not None:
                    found = True
                    break
            if found:
                return False
    return True


def _fire(rule: Rule, rels: list[set[Tuple_] | list[Tuple_]], model: Model) -> Iterator[Tuple_]:
    positives = [(lit.atom, rel) for lit, rel in
                 zip([x for x in rule.body if isinstance(x, Pos)], rels)]
    for b in _join(positives, 0, {}):
        if _holds(rule, b, model):
            yield tuple(_val(t, b) for t in rule.head.args)


def evaluate(prog: Program) -> Model:
    """Compute the stratified model of a statically valid program."""
    model: Model = {}
    for f in prog.facts:
        model.setdefault(f.pred, set()).add(tuple(t.value for t in f.args if isinstance(t, Const)))
    strata = stratify(prog)
    top = max(strata.values(), default=0)
    for i in range(top + 1):
        rules = [r for r in prog.rules if strata[r.head.pred] == i]
        if not rules:
            continue
        preds = {r.head.pred for r in rules}
        delta: dict[str, set[Tuple_]] = {}

        def add(p: str, tup: Tuple_, sink: dict[str, set[Tuple_]]) -> None:
            if tup not in model.setdefault(p, set()):
                sink.setdefault(p, set()).add(tup)

        for r in rules:
            pos = [x.atom for x in r.body if isinstance(x, Pos)]
            for tup in list(_fire(r, [model.get(a.pred, set()) for a in pos], model)):
                add(r.head.pred, tup, delta)
        while delta:
            for p, ts in delta.items():
                model[p].update(ts)
            cur = delta
            delta = {}
            for r in rules:
                pos = [x.atom for x in r.body if isinstance(x, Pos)]
                for j, a in enumerate(pos):
                    if a.pred not in preds or a.pred not in cur:
                        continue
                    rels: list[set[Tuple_] | list[Tuple_]] = [
                        cur[a.pred] if k == j else model.get(q.pred, set())
                        for k, q in enumerate(pos)]
                    for tup in list(_fire(r, rels, model)):
                        add(r.head.pred, tup, delta)
    return model
