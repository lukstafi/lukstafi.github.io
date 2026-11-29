"""Query answering and printing."""
from dtypes import (Anon, Atom, Const, Model, Program, Strv, Term, Value, Var,
                    value_key)


def show_value(v: Value) -> str:
    """Decimal for integers, spelling for identifiers, quoted for strings."""
    if isinstance(v, Strv):
        return '"' + v.s.replace("\\", "\\\\").replace('"', '\\"') + '"'
    return str(v)


def _show_term(t: Term) -> str:
    if isinstance(t, Const):
        return show_value(t.value)
    if isinstance(t, Var):
        return t.name
    return "_"


def answer(q: Atom, m: Model, count: bool = False) -> list[str]:
    """Output lines (header included) for one query against the model."""
    head = q.pred
    if q.args:
        head += "(" + ", ".join(_show_term(t) for t in q.args) + ")"
    lines = ["?- " + ("count " if count else "") + head + "."]
    names: list[str] = []
    for t in q.args:
        if isinstance(t, Var) and t.name not in names:
            names.append(t.name)
    tuples: set[tuple[Value, ...]] = set()
    for f in m.get(q.pred, set()):
        env: dict[str, Value] = {}
        ok = True
        for t, v in zip(q.args, f):
            if isinstance(t, Const):
                if type(t.value) is not type(v) or t.value != v:
                    ok = False
                    break
            elif isinstance(t, Var):
                if t.name in env:
                    o = env[t.name]
                    if type(o) is not type(v) or o != v:
                        ok = False
                        break
                else:
                    env[t.name] = v
        if ok:
            tuples.add(tuple(env[n] for n in names))
    if count:
        lines.append("count = " + str(len(tuples)))
    elif not tuples:
        lines.append("no")
    elif not names:
        lines.append("yes")
    else:
        for tp in sorted(tuples, key=lambda x: [value_key(v) for v in x]):
            lines.append(", ".join(n + " = " + show_value(v) for n, v in zip(names, tp)))
    return lines


def render(p: Program, m: Model) -> str:
    """All query outputs in program order, each line ending in a newline."""
    out = ""
    for q, c in zip(p.queries, p.counts):
        for line in answer(q, m, c):
            out += line + "\n"
    return out
