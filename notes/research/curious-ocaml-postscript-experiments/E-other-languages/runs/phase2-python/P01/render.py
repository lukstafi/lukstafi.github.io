"""Output."""
from dtypes import Anon, Atom, Const, Model, Row, Str, Term, Value, Var


def sort_key(v: Value) -> tuple[int, int, str]:
    """Ordering key: integers first by value, then identifiers by bytes."""
    if isinstance(v, int):
        return (0, v, "")
    if isinstance(v, Str):
        return (2, 0, v.s)
    return (1, 0, v)


def show_value(v: Value) -> str:
    """Print a value."""
    if isinstance(v, Str):
        return '"' + v.s.replace("\\", "\\\\").replace('"', '\\"') + '"'
    return str(v)


def show_term(t: Term) -> str:
    """Print a term in normal form."""
    if isinstance(t, Const):
        return show_value(t.value)
    if isinstance(t, Var):
        return t.name
    assert isinstance(t, Anon)
    return "_"


def show_atom(a: Atom) -> str:
    """Print an atom in normal form."""
    if not a.args:
        return a.pred
    return a.pred + "(" + ", ".join(show_term(t) for t in a.args) + ")"


def answer(q: Atom, model: Model, count: bool = False) -> list[str]:
    """Return the output lines (header and answers) for a query."""
    lines = ["?- " + ("count " if count else "") + show_atom(q) + "."]
    names: list[str] = []
    for t in q.args:
        if isinstance(t, Var) and t.name not in names:
            names.append(t.name)
    tuples: set[Row] = set()
    for row in model.get(q.pred, ()):
        env: dict[str, Value] = {}
        ok = True
        for t, v in zip(q.args, row):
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
    if count:
        lines.append("count = " + str(len(tuples)))
    elif not tuples:
        lines.append("no")
    elif not names:
        lines.append("yes")
    else:
        for tup in sorted(tuples, key=lambda r: [sort_key(v) for v in r]):
            lines.append(", ".join(n + " = " + show_value(v) for n, v in zip(names, tup)))
    return lines
