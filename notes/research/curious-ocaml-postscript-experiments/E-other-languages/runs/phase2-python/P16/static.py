"""Static checks and stratification."""
from dtypes import Anon, Atom, Clause, Cmp, Fact, Neg, Pos, Query, Rule, Term, Var


def _atoms(c: Clause) -> list[Atom]:
    if isinstance(c, (Fact, Query)):
        return [c.atom]
    out = [c.head]
    for lit in c.body:
        if isinstance(lit, (Pos, Neg)):
            out.append(lit.atom)
    return out


def _vars(terms: list[Term]) -> set[str]:
    return {t.name for t in terms if isinstance(t, Var)}


def _has_anon(terms: list[Term]) -> bool:
    return any(isinstance(t, Anon) for t in terms)


def _arity_error(clauses: list[Clause]) -> bool:
    seen: dict[str, int] = {}
    for c in clauses:
        for a in _atoms(c):
            if seen.setdefault(a.pred, len(a.args)) != len(a.args):
                return True
    return False


def _undefined(clauses: list[Clause]) -> bool:
    defined: set[str] = set()
    for c in clauses:
        if isinstance(c, Fact):
            defined.add(c.atom.pred)
        elif isinstance(c, Rule):
            defined.add(c.head.pred)
    for c in clauses:
        if isinstance(c, Query):
            if c.atom.pred not in defined:
                return True
        elif isinstance(c, Rule):
            for lit in c.body:
                if isinstance(lit, (Pos, Neg)) and lit.atom.pred not in defined:
                    return True
    return False


def _unsafe(clauses: list[Clause]) -> bool:
    for c in clauses:
        if isinstance(c, Fact):
            if any(not hasattr(t, "value") for t in c.atom.args):
                return True
        elif isinstance(c, Rule):
            if _has_anon(list(c.head.args)):
                return True
            safe: set[str] = set()
            need: set[str] = set(_vars(list(c.head.args)))
            for lit in c.body:
                if isinstance(lit, Pos):
                    safe |= _vars(list(lit.atom.args))
                elif isinstance(lit, Neg):
                    need |= _vars(list(lit.atom.args))
                else:
                    ts = [lit.left, lit.right]
                    if _has_anon(ts):
                        return True
                    need |= _vars(ts)
            if not need <= safe:
                return True
    return False


def _edges(clauses: list[Clause]) -> list[tuple[str, str, bool]]:
    es: list[tuple[str, str, bool]] = []
    for c in clauses:
        if isinstance(c, Rule):
            for lit in c.body:
                if isinstance(lit, Pos):
                    es.append((c.head.pred, lit.atom.pred, False))
                elif isinstance(lit, Neg):
                    es.append((c.head.pred, lit.atom.pred, True))
    return es


def _unstratifiable(clauses: list[Clause]) -> bool:
    es = _edges(clauses)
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


def static_error(clauses: list[Clause]) -> str | None:
    """Return the first static error category (arity, unsafe, unstratifiable) or None."""
    if _arity_error(clauses):
        return "arity"
    if _undefined(clauses):
        return "undefined"
    if _unsafe(clauses):
        return "unsafe"
    if _unstratifiable(clauses):
        return "unstratifiable"
    return None


def stratify(clauses: list[Clause]) -> dict[str, int]:
    """Assign each predicate a stratum number; requires a stratifiable program."""
    s: dict[str, int] = {}
    for c in clauses:
        for a in _atoms(c):
            s[a.pred] = 0
    es = _edges(clauses)
    changed = True
    while changed:
        changed = False
        for h, q, neg in es:
            need = s[q] + (1 if neg else 0)
            if s[h] < need:
                s[h] = need
                changed = True
    return s
