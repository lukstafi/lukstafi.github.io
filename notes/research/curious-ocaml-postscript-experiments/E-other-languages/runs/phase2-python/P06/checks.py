"""Static checks."""
from dtypes import Anon, Atom, Cmp, Neg, Pos, Program, Var


def _arity_error(prog: Program) -> bool:
    seen: dict[str, int] = {}
    atoms: list[Atom] = list(prog.facts) + list(prog.queries)
    for r in prog.rules:
        atoms.append(r.head)
        for lit in r.body:
            if not isinstance(lit, Cmp):
                atoms.append(lit.atom)
    for a in atoms:
        if seen.setdefault(a.pred, len(a.args)) != len(a.args):
            return True
    return False


def _unsafe(prog: Program) -> bool:
    for f in prog.facts:
        if any(isinstance(t, (Var, Anon)) for t in f.args):
            return True
    for r in prog.rules:
        if any(isinstance(t, Anon) for t in r.head.args):
            return True
        safe: set[str] = set()
        needed: set[str] = {t.name for t in r.head.args if isinstance(t, Var)}
        for lit in r.body:
            if isinstance(lit, Pos):
                safe.update(t.name for t in lit.atom.args if isinstance(t, Var))
            elif isinstance(lit, Neg):
                needed.update(t.name for t in lit.atom.args if isinstance(t, Var))
            else:
                for t in (lit.left, lit.right):
                    if isinstance(t, Anon):
                        return True
                    if isinstance(t, Var):
                        needed.add(t.name)
        if not needed <= safe:
            return True
    return False


def _edges(prog: Program) -> list[tuple[str, str, bool]]:
    es: list[tuple[str, str, bool]] = []
    for r in prog.rules:
        for lit in r.body:
            if isinstance(lit, (Pos, Neg)):
                es.append((r.head.pred, lit.atom.pred, isinstance(lit, Neg)))
    return es


def _unstratifiable(prog: Program) -> bool:
    es = _edges(prog)
    adj: dict[str, set[str]] = {}
    for h, q, _ in es:
        adj.setdefault(h, set()).add(q)
    for h, q, neg in es:
        if not neg:
            continue
        seen = {q}
        stack = [q]
        while stack:
            x = stack.pop()
            if x == h:
                return True
            for y in adj.get(x, ()):
                if y not in seen:
                    seen.add(y)
                    stack.append(y)
    return False


def _undefined(prog: Program) -> bool:
    defined = {f.pred for f in prog.facts} | {r.head.pred for r in prog.rules}
    if any(q.pred not in defined for q in prog.queries):
        return True
    for r in prog.rules:
        for lit in r.body:
            if not isinstance(lit, Cmp) and lit.atom.pred not in defined:
                return True
    return False


def static_error(prog: Program) -> str | None:
    """Return the highest-priority error category (arity, unsafe, unstratifiable) or None."""
    if _arity_error(prog):
        return "arity"
    if _undefined(prog):
        return "undefined"
    if _unsafe(prog):
        return "unsafe"
    if _unstratifiable(prog):
        return "unstratifiable"
    return None


def stratify(prog: Program) -> dict[str, int]:
    """Assign each predicate a stratum number satisfying the stratification rules."""
    s: dict[str, int] = {}
    for a in prog.facts:
        s[a.pred] = 0
    es = _edges(prog)
    for h, q, _ in es:
        s[h] = 0
        s[q] = 0
    changed = True
    while changed:
        changed = False
        for h, q, neg in es:
            need = s[q] + (1 if neg else 0)
            if s[h] < need:
                s[h] = need
                changed = True
    return s
