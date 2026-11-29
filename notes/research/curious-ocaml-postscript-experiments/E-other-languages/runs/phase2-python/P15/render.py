"""Query answering and output (spec section 6)."""
from dltypes import Str, value_key, Anon, Atom, Clause, Const, Model, Query, Term, Tuple_, Value, Var


def show_value(v: Value) -> str:
    """Print a value in decimal or as its identifier."""
    if isinstance(v, Str):
        return '"' + v.s.replace("\\", "\\\\").replace('"', '\\"') + '"'
    return str(v)


def _show_term(t: Term) -> str:
    if isinstance(t, Const):
        return show_value(t.value)
    if isinstance(t, Var):
        return t.name
    return "_"


def show_atom(a: Atom) -> str:
    """The normal form of an atom, without trailing dot."""
    if not a.args:
        return a.pred
    return a.pred + "(" + ", ".join(_show_term(t) for t in a.args) + ")"


def _answer(q: Atom, model: Model, count: bool = False) -> list[str]:
    names: list[str] = []
    for t in q.args:
        if isinstance(t, Var) and t.name not in names:
            names.append(t.name)
    rows: set[Tuple_] = set()
    for fact in model.get(q.pred, ()):
        b: dict[str, Value] = {}
        ok = True
        for t, v in zip(q.args, fact):
            if isinstance(t, Const):
                ok = t.value == v
            elif isinstance(t, Var):
                if b.setdefault(t.name, v) != v:
                    ok = False
            if not ok:
                break
        if ok:
            rows.add(tuple(b[n] for n in names))
    if count:
        return ["count = " + str(len(rows) if names else (1 if rows else 0))]
    if not rows:
        return ["no"]
    if not names:
        return ["yes"]
    out = []
    for row in sorted(rows, key=lambda r: [value_key(v) for v in r]):
        out.append(", ".join(n + " = " + show_value(v) for n, v in zip(names, row)))
    return out


def answer_queries(clauses: list[Clause], model: Model) -> list[str]:
    """Output lines for every query in program order."""
    out: list[str] = []
    for c in clauses:
        if isinstance(c, Query):
            out.append("?- " + ("count " if c.count else "") + show_atom(c.atom) + ".")
            out.extend(_answer(c.atom, model, c.count))
    return out
