"""Query answering and formatting."""
from dl_types import Anon, Atom, Clause, Const, Model, Query, Term, Value, Var


def value_key(v: Value) -> tuple[int, int, bytes]:
    """Sort key: integers before identifiers, numeric / bytewise."""
    if isinstance(v, int):
        return (0, v, b"")
    return (1, 0, v.encode("ascii"))


def show_value(v: Value) -> str:
    """Print a value as in the spec."""
    return str(v)


def _show_term(t: Term) -> str:
    if isinstance(t, Const):
        return show_value(t.value)
    if isinstance(t, Var):
        return t.name
    return "_"


def show_atom(a: Atom) -> str:
    """Normal form of an atom."""
    if not a.args:
        return a.pred
    return a.pred + "(" + ", ".join(_show_term(t) for t in a.args) + ")"


def _answer(q: Atom, model: Model) -> list[str]:
    names: list[str] = []
    for t in q.args:
        if isinstance(t, Var) and t.name not in names:
            names.append(t.name)
    found: set[tuple[Value, ...]] = set()
    for row in model.get(q.pred, ()):
        b: dict[str, Value] = {}
        ok = True
        for t, v in zip(q.args, row):
            if isinstance(t, Const):
                if t.value != v:
                    ok = False
                    break
            elif isinstance(t, Var):
                if b.setdefault(t.name, v) != v:
                    ok = False
                    break
        if ok:
            found.add(tuple(b[n] for n in names))
    if not names:
        return ["yes" if found else "no"]
    if not found:
        return ["no"]
    rows = sorted(found, key=lambda tup: [value_key(v) for v in tup])
    return [", ".join(f"{n} = {show_value(v)}" for n, v in zip(names, r)) for r in rows]


def answer_queries(clauses: list[Clause], model: Model) -> list[str]:
    """Output lines for all queries in program order."""
    out: list[str] = []
    for c in clauses:
        if isinstance(c, Query):
            out.append("?- " + show_atom(c.atom) + ".")
            out.extend(_answer(c.atom, model))
    return out
