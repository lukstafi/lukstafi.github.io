"""Query answering and formatting."""
from dtypes import Anon, Atom, Const, Model, Program, Str, Term, Tuple_, Value, Var, vkey


def format_value(v: Value) -> str:
    """Print a value: identifier as written, integer in decimal."""
    if isinstance(v, Str):
        return '"' + bytes(v).decode("latin-1").replace("\\", "\\\\").replace('"', '\\"') + '"'
    return str(v)


def _format_term(t: Term) -> str:
    if isinstance(t, Const):
        return format_value(t.value)
    if isinstance(t, Var):
        return t.name
    return "_"


def format_atom(a: Atom) -> str:
    """Normal form of an atom for a query header."""
    if not a.args:
        return a.pred
    return a.pred + "(" + ", ".join(_format_term(t) for t in a.args) + ")"


def _answer(q: Atom, model: Model, count: bool = False) -> list[str]:
    names: list[str] = []
    for t in q.args:
        if isinstance(t, Var) and t.name not in names:
            names.append(t.name)
    results: set[Tuple_] = set()
    for fact in model.get(q.pred, ()):
        b: dict[str, Value] = {}
        ok = True
        for t, v in zip(q.args, fact):
            if isinstance(t, Const):
                if type(t.value) is not type(v) or t.value != v:
                    ok = False
                    break
            elif isinstance(t, Var):
                if t.name in b:
                    w = b[t.name]
                    if type(w) is not type(v) or w != v:
                        ok = False
                        break
                else:
                    b[t.name] = v
        if ok:
            results.add(tuple(b[n] for n in names))
    if count:
        return ["count = " + str(len(results))]
    if not results:
        return ["no"]
    if not names:
        return ["yes"]
    rows = sorted(results, key=lambda tup: [vkey(v) for v in tup])
    return [", ".join(n + " = " + format_value(v) for n, v in zip(names, row)) for row in rows]


def answer_queries(prog: Program, model: Model) -> list[str]:
    """Output lines for all queries, in program order."""
    lines: list[str] = []
    counts = prog.counts or [False] * len(prog.queries)
    for q, c in zip(prog.queries, counts):
        lines.append("?- " + ("count " if c else "") + format_atom(q) + ".")
        lines.extend(_answer(q, model, c))
    return lines
