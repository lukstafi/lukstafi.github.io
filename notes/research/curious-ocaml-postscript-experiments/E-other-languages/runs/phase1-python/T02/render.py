"""Query answering and output (spec section 6)."""
from dtypes import Clause, Model, Value, Term, Atom, Query, Const, Var, Anon


def value_key(v: Value) -> tuple[int, int, str]:
    """Sort key: integers by value before identifiers by byte order."""
    if isinstance(v, int):
        return (0, v, "")
    return (1, 0, v)


def show_value(v: Value) -> str:
    """Decimal for integers, spelling for identifiers."""
    return str(v)


def show_term(t: Term) -> str:
    """Normal form of a term."""
    if isinstance(t, Const):
        return show_value(t.value)
    if isinstance(t, Var):
        return t.name
    return "_"


def show_atom(a: Atom) -> str:
    """Normal form of an atom."""
    if not a.args:
        return a.pred
    return a.pred + "(" + ", ".join(show_term(t) for t in a.args) + ")"


def _answer(q: Atom, model: Model) -> list[str]:
    names: list[str] = []
    for t in q.args:
        if isinstance(t, Var) and t.name not in names:
            names.append(t.name)
    tuples: set[tuple[Value, ...]] = set()
    for f in model.get(q.pred, ()):
        b: dict[str, Value] = {}
        ok = True
        for t, v in zip(q.args, f):
            if isinstance(t, Const):
                if t.value != v:
                    ok = False
                    break
            elif isinstance(t, Var):
                if t.name in b and b[t.name] != v:
                    ok = False
                    break
                b[t.name] = v
        if ok:
            tuples.add(tuple(b[n] for n in names))
    if not tuples:
        return ["no"]
    if not names:
        return ["yes"]
    rows = sorted(tuples, key=lambda tup: [value_key(v) for v in tup])
    return [", ".join(n + " = " + show_value(v) for n, v in zip(names, row)) for row in rows]


def answer_queries(clauses: list[Clause], model: Model) -> list[str]:
    """Output lines for all queries in program order."""
    out: list[str] = []
    for c in clauses:
        if isinstance(c, Query):
            out.append("?- " + show_atom(c.atom) + ".")
            out.extend(_answer(c.atom, model))
    return out
