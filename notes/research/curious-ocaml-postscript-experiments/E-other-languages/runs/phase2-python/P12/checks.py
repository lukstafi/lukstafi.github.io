"""Static checks."""
from dtypes import Anon, Atom, Cmp, Neg, Pos, Program, Var


def _all_atoms(p: Program) -> list[Atom]:
    out: list[Atom] = list(p.facts) + list(p.queries)
    for r in p.rules:
        out.append(r.head)
        for lit in r.body:
            if not isinstance(lit, Cmp):
                out.append(lit.atom)
    return out


def has_arity_error(p: Program) -> bool:
    """True if some predicate name is used with two different arities."""
    seen: dict[str, int] = {}
    for a in _all_atoms(p):
        if seen.setdefault(a.pred, len(a.args)) != len(a.args):
            return True
    return False


def has_undefined(p: Program) -> bool:
    """True if a body atom or query uses a predicate with no fact or rule head."""
    defined = {a.pred for a in p.facts} | {r.head.pred for r in p.rules}
    for q in p.queries:
        if q.pred not in defined:
            return True
    for r in p.rules:
        for lit in r.body:
            if not isinstance(lit, Cmp) and lit.atom.pred not in defined:
                return True
    return False


def has_unsafe(p: Program) -> bool:
    """True if any safety condition of the spec is violated."""
    for f in p.facts:
        if f.args and any(isinstance(t, (Var, Anon)) for t in f.args):
            return True
    for r in p.rules:
        if any(isinstance(t, Anon) for t in r.head.args):
            return True
        safe: set[str] = set()
        need: set[str] = {t.name for t in r.head.args if isinstance(t, Var)}
        for lit in r.body:
            if isinstance(lit, Pos):
                safe |= {t.name for t in lit.atom.args if isinstance(t, Var)}
            elif isinstance(lit, Neg):
                need |= {t.name for t in lit.atom.args if isinstance(t, Var)}
            else:
                for t in (lit.left, lit.right):
                    if isinstance(t, Anon):
                        return True
                    if isinstance(t, Var):
                        need.add(t.name)
        if not need <= safe:
            return True
    return False


def strata(p: Program) -> dict[str, int] | None:
    """Return a minimal stratification, or None if the program is unstratifiable."""
    edges: list[tuple[str, str, bool]] = []
    for r in p.rules:
        for lit in r.body:
            if isinstance(lit, Pos):
                edges.append((r.head.pred, lit.atom.pred, False))
            elif isinstance(lit, Neg):
                edges.append((r.head.pred, lit.atom.pred, True))
    s: dict[str, int] = {a.pred: 0 for a in _all_atoms(p)}
    limit = len(s) + 1
    changed = True
    while changed:
        changed = False
        for h, q, neg in edges:
            want = s[q] + (1 if neg else 0)
            if s[h] < want:
                if want > limit:
                    return None
                s[h] = want
                changed = True
    return s


def check(p: Program) -> str | None:
    """Return the highest-priority static error category among arity, unsafe, unstratifiable, or None."""
    if has_arity_error(p):
        return "arity"
    if has_undefined(p):
        return "undefined"
    if has_unsafe(p):
        return "unsafe"
    if strata(p) is None:
        return "unstratifiable"
    return None
