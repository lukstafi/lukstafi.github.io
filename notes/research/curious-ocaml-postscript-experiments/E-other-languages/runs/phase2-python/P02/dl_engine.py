"""Bottom-up evaluation."""
from dl_checks import stratify
from dl_types import (Anon, Atom, Clause, Cmp, Const, Fact, Model, Neg, Pos, Rule, Term,
                      Tuple_, Value, Var, value_key)

Binding = dict[str, Value]
Index = dict[tuple[str, tuple[int, ...]], dict[tuple[Value, ...], list[Tuple_]]]


def _match(atom: Atom, b: Binding, rows: set[Tuple_] | list[Tuple_],
           idx: Index, key: str) -> list[Binding]:
    """All extensions of binding b by matching atom against rows (index cache idx, name key)."""
    bpos: list[int] = []
    bval: list[Value] = []
    for i, t in enumerate(atom.args):
        if isinstance(t, Const):
            bpos.append(i)
            bval.append(t.value)
        elif isinstance(t, Var) and t.name in b:
            bpos.append(i)
            bval.append(b[t.name])
    cands: set[Tuple_] | list[Tuple_]
    if bpos and len(rows) > 8:
        ck = (key, tuple(bpos))
        table = idx.get(ck)
        if table is None:
            table = {}
            for r in rows:
                table.setdefault(tuple(r[i] for i in bpos), []).append(r)
            idx[ck] = table
        cands = table.get(tuple(bval), [])
    else:
        cands = rows
    out: list[Binding] = []
    for r in cands:
        nb = b
        copied = False
        ok = True
        for i, t in enumerate(atom.args):
            if isinstance(t, Const):
                if t.value != r[i]:
                    ok = False
                    break
            elif isinstance(t, Var):
                if t.name in nb:
                    if nb[t.name] != r[i]:
                        ok = False
                        break
                else:
                    if not copied:
                        nb = dict(nb)
                        copied = True
                    nb[t.name] = r[i]
        if ok:
            out.append(nb if copied else dict(nb))
    return out


def _val(t: Term, b: Binding) -> Value:
    return t.value if isinstance(t, Const) else b[t.name]  # type: ignore[union-attr]


def _fire(rule: Rule, model: Model, delta: dict[str, set[Tuple_]] | None,
          dpos: int, idx: Index, didx: Index) -> list[Tuple_]:
    """Derive head tuples; if delta given, positive literal number dpos uses delta."""
    bs: list[Binding] = [{}]
    pos_atoms = [lit.atom for lit in rule.body if isinstance(lit, Pos)]
    k = 0
    for a in pos_atoms:
        if delta is not None and k == dpos:
            rows = delta.get(a.pred, set())
            cache, key = didx, a.pred
        else:
            rows = model.get(a.pred, set())
            cache, key = idx, a.pred
        nbs: list[Binding] = []
        for b in bs:
            nbs.extend(_match(a, b, rows, cache, key))
        bs = nbs
        k += 1
        if not bs:
            return []
    out: list[Tuple_] = []
    for b in bs:
        ok = True
        for lit in rule.body:
            if isinstance(lit, Neg):
                a = lit.atom
                rows = model.get(a.pred, set())
                if any(isinstance(t, Anon) for t in a.args):
                    for r in rows:
                        if all(isinstance(t, Anon) or _val(t, b) == r[i]
                               for i, t in enumerate(a.args)):
                            ok = False
                            break
                elif tuple(_val(t, b) for t in a.args) in rows:
                    ok = False
            elif isinstance(lit, Cmp):
                lv, rv = _val(lit.left, b), _val(lit.right, b)
                if lit.op == "=":
                    ok = lv == rv
                elif lit.op == "!=":
                    ok = lv != rv
                elif lit.op == "<":
                    ok = value_key(lv) < value_key(rv)
                else:
                    ok = value_key(lv) <= value_key(rv)
            if not ok:
                break
        if ok:
            out.append(tuple(_val(t, b) for t in rule.head.args))
    return out


def compute_model(clauses: list[Clause]) -> Model:
    """Return the stratified model of the program's facts and rules."""
    strata = stratify(clauses)
    model: Model = {}
    for c in clauses:
        if isinstance(c, Fact):
            model.setdefault(c.atom.pred, set()).add(
                tuple(t.value for t in c.atom.args if isinstance(t, Const)))
    rules = [c for c in clauses if isinstance(c, Rule)]
    top = max(strata.values(), default=0)
    for i in range(top + 1):
        rs = [r for r in rules if strata[r.head.pred] == i]
        if not rs:
            continue
        delta: dict[str, set[Tuple_]] | None = None
        while True:
            idx: Index = {}
            didx: Index = {}
            new: dict[str, set[Tuple_]] = {}
            for r in rs:
                runs: list[tuple[dict[str, set[Tuple_]] | None, int]] = []
                if delta is None:
                    runs.append((None, 0))
                else:
                    k = 0
                    for lit in r.body:
                        if isinstance(lit, Pos):
                            if strata[lit.atom.pred] == i:
                                runs.append((delta, k))
                            k += 1
                for d, k in runs:
                    for t in _fire(r, model, d, k, idx, didx):
                        if t not in model.get(r.head.pred, ()):
                            new.setdefault(r.head.pred, set()).add(t)
            if not new:
                break
            for p, ts in new.items():
                model.setdefault(p, set()).update(ts)
            delta = new
    return model
