"""Query answering and formatting."""
from dtypes import Anon, Atom, Clause, Const, Query, Row, Term, Value, Var


def _key(v: Value) -> tuple[int, int, str]:
    if isinstance(v, int):
        return (0, v, "")
    return (1, 0, v)


def _show_val(v: Value) -> str:
    return str(v)


def _show_term(t: Term) -> str:
    if isinstance(t, Const):
        return _show_val(t.value)
    if isinstance(t, Var):
        return t.name
    return "_"


def _header(a: Atom) -> str:
    s = a.pred
    if a.args:
        s += "(" + ", ".join(_show_term(t) for t in a.args) + ")"
    return "?- " + s + "."


def _answer(a: Atom, rows: set[Row]) -> list[str]:
    names: list[str] = []
    for t in a.args:
        if isinstance(t, Var) and t.name not in names:
            names.append(t.name)
    tuples: set[tuple[Value, ...]] = set()
    for r in rows:
        env: dict[str, Value] = {}
        ok = True
        for t, v in zip(a.args, r):
            if isinstance(t, Const):
                if type(t.value) is not type(v) or t.value != v:
                    ok = False
                    break
            elif isinstance(t, Var):
                if t.name in env:
                    b = env[t.name]
                    if type(b) is not type(v) or b != v:
                        ok = False
                        break
                else:
                    env[t.name] = v
        if ok:
            tuples.add(tuple(env[n] for n in names))
    if not names:
        return ["yes" if tuples else "no"]
    if not tuples:
        return ["no"]
    ordered = sorted(tuples, key=lambda tp: [_key(v) for v in tp])
    return [", ".join(f"{n} = {_show_val(v)}" for n, v in zip(names, tp)) for tp in ordered]


def answer_queries(clauses: list[Clause], model: dict[str, set[Row]]) -> list[str]:
    """Return the output lines answering every query in program order."""
    out: list[str] = []
    for c in clauses:
        if isinstance(c, Query):
            out.append(_header(c.atom))
            out.extend(_answer(c.atom, model.get(c.atom.pred, set())))
    return out
