"""Query answering and formatting."""
from dtypes import Anon, Atom, Const, Term, Value, Var


def _fmt(v: Value) -> str:
    return str(v)


def _sortkey(v: Value) -> tuple[int, int, bytes]:
    if isinstance(v, int):
        return (0, v, b"")
    return (1, 0, v.encode("latin-1"))


def _term(t: Term) -> str:
    if isinstance(t, Const):
        return _fmt(t.value)
    if isinstance(t, Var):
        return t.name
    return "_"


def answer_query(query: Atom, model: dict[str, set[tuple[Value, ...]]]) -> list[str]:
    """Return the output lines (header and answers) for one query."""
    header = "?- " + query.pred
    if query.args:
        header += "(" + ", ".join(_term(t) for t in query.args) + ")"
    header += "."
    names: list[str] = []
    for t in query.args:
        if isinstance(t, Var) and t.name not in names:
            names.append(t.name)
    tuples: set[tuple[Value, ...]] = set()
    for row in model.get(query.pred, ()):
        env: dict[str, Value] = {}
        ok = True
        for t, v in zip(query.args, row):
            if isinstance(t, Const):
                if t.value != v:
                    ok = False
                    break
            elif isinstance(t, Var):
                if env.setdefault(t.name, v) != v:
                    ok = False
                    break
        if ok:
            tuples.add(tuple(env[n] for n in names))
    if not names:
        return [header, "yes" if tuples else "no"]
    if not tuples:
        return [header, "no"]
    lines = [header]
    for tup in sorted(tuples, key=lambda tp: [_sortkey(v) for v in tp]):
        lines.append(", ".join(n + " = " + _fmt(v) for n, v in zip(names, tup)))
    return lines
