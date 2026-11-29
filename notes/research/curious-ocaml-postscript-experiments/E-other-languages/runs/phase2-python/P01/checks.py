"""Static checks."""
from dtypes import Anon, Atom, Cmp, Neg, Pos, Program, StaticError, Term, Var


def _all_atoms(p: Program) -> list[Atom]:
    out: list[Atom] = list(p.facts) + list(p.queries)
    for r in p.rules:
        out.append(r.head)
        for lit in r.body:
            if isinstance(lit, (Pos, Neg)):
                out.append(lit.atom)
    return out


def check_arity(p: Program) -> bool:
    """True if every predicate name is used with a single arity."""
    seen: dict[str, int] = {}
    for a in _all_atoms(p):
        if seen.setdefault(a.pred, len(a.args)) != len(a.args):
            return False
    return True


def _vars(ts: tuple[Term, ...]) -> set[str]:
    return {t.name for t in ts if isinstance(t, Var)}


def _has_anon(ts: tuple[Term, ...]) -> bool:
    return any(isinstance(t, Anon) for t in ts)


def check_safe(p: Program) -> bool:
    """True if the program satisfies all safety conditions."""
    for f in p.facts:
        if _vars(f.args) or _has_anon(f.args):
            return False
    for r in p.rules:
        if _has_anon(r.head.args):
            return False
        bound: set[str] = set()
        need = _vars(r.head.args)
        for lit in r.body:
            if isinstance(lit, Pos):
                bound |= _vars(lit.atom.args)
            elif isinstance(lit, Neg):
                need |= _vars(lit.atom.args)
            else:
                assert isinstance(lit, Cmp)
                pair = (lit.left, lit.right)
                if _has_anon(pair):
                    return False
                need |= _vars(pair)
        if not need <= bound:
            return False
    return True


def strata(p: Program) -> dict[str, int] | None:
    """Return a minimal stratification, or None if the program is unstratifiable."""
    preds = {a.pred for a in _all_atoms(p)}
    edges: list[tuple[str, str, bool]] = []
    for r in p.rules:
        for lit in r.body:
            if isinstance(lit, Pos):
                edges.append((r.head.pred, lit.atom.pred, False))
            elif isinstance(lit, Neg):
                edges.append((r.head.pred, lit.atom.pred, True))
    adj: dict[str, set[str]] = {}
    for h, q, _ in edges:
        adj.setdefault(h, set()).add(q)
    for h, q, neg in edges:
        if not neg:
            continue
        seen = {q}
        stack = [q]
        while stack:
            x = stack.pop()
            for y in adj.get(x, ()):
                if y not in seen:
                    seen.add(y)
                    stack.append(y)
        if h in seen:
            return None
    s = {x: 0 for x in preds}
    changed = True
    while changed:
        changed = False
        for h, q, neg in edges:
            need = s[q] + (1 if neg else 0)
            if s[h] < need:
                s[h] = need
                changed = True
    return s


def check_defined(p: Program) -> bool:
    """True if every body atom and query uses a defined predicate."""
    defined = {f.pred for f in p.facts} | {r.head.pred for r in p.rules}
    for q in p.queries:
        if q.pred not in defined:
            return False
    for r in p.rules:
        for lit in r.body:
            if isinstance(lit, (Pos, Neg)) and lit.atom.pred not in defined:
                return False
    return True


def check_program(p: Program) -> dict[str, int]:
    """Raise StaticError for the first failing category, else return the stratification."""
    if not check_arity(p):
        raise StaticError("arity")
    if not check_defined(p):
        raise StaticError("undefined")
    if not check_safe(p):
        raise StaticError("unsafe")
    s = strata(p)
    if s is None:
        raise StaticError("unstratifiable")
    return s
