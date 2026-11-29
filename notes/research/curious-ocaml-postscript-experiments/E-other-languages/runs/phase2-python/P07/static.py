"""Static checks (spec section 4)."""
from dtypes import Clause, Fact, Rule, Query, Atom, Pos, Neg, Cmp, Var, Anon, Term


def _atoms(clauses: list[Clause]) -> list[Atom]:
    out: list[Atom] = []
    for c in clauses:
        if isinstance(c, (Fact, Query)):
            out.append(c.atom)
        else:
            out.append(c.head)
            for lit in c.body:
                if isinstance(lit, (Pos, Neg)):
                    out.append(lit.atom)
    return out


def _vars(terms: tuple[Term, ...]) -> set[str]:
    return {t.name for t in terms if isinstance(t, Var)}


def _has_anon(terms: tuple[Term, ...]) -> bool:
    return any(isinstance(t, Anon) for t in terms)


def check_arity(clauses: list[Clause]) -> bool:
    """True when every predicate name is used with a single arity."""
    seen: dict[str, int] = {}
    for a in _atoms(clauses):
        if seen.setdefault(a.pred, len(a.args)) != len(a.args):
            return False
    return True


def check_safety(clauses: list[Clause]) -> bool:
    """True when no fact or rule violates the safety conditions."""
    for c in clauses:
        if isinstance(c, Fact):
            if _vars(c.atom.args) or _has_anon(c.atom.args):
                return False
        elif isinstance(c, Rule):
            if _has_anon(c.head.args):
                return False
            safe: set[str] = set()
            need = _vars(c.head.args)
            for lit in c.body:
                if isinstance(lit, Pos):
                    safe |= _vars(lit.atom.args)
                elif isinstance(lit, Neg):
                    need |= _vars(lit.atom.args)
                else:
                    pair = (lit.left, lit.right)
                    if _has_anon(pair):
                        return False
                    need |= _vars(pair)
            if not need <= safe:
                return False
    return True


def _edges(clauses: list[Clause]) -> list[tuple[str, str, bool]]:
    out: list[tuple[str, str, bool]] = []
    for c in clauses:
        if isinstance(c, Rule):
            for lit in c.body:
                if isinstance(lit, Pos):
                    out.append((c.head.pred, lit.atom.pred, False))
                elif isinstance(lit, Neg):
                    out.append((c.head.pred, lit.atom.pred, True))
    return out


def check_stratifiable(clauses: list[Clause]) -> bool:
    """True when no negative edge lies on a dependency cycle."""
    edges = _edges(clauses)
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
            return False
    return True


def check_defined(clauses: list[Clause]) -> bool:
    """True when every body atom and query atom has a defined predicate."""
    defined: set[str] = set()
    for c in clauses:
        if isinstance(c, Fact):
            defined.add(c.atom.pred)
        elif isinstance(c, Rule):
            defined.add(c.head.pred)
    for c in clauses:
        if isinstance(c, Query):
            if c.atom.pred not in defined:
                return False
        elif isinstance(c, Rule):
            for lit in c.body:
                if isinstance(lit, (Pos, Neg)) and lit.atom.pred not in defined:
                    return False
    return True


def static_error(clauses: list[Clause]) -> str | None:
    """The first failing category among arity, undefined, unsafe, unstratifiable, else None."""
    if not check_arity(clauses):
        return "arity"
    if not check_defined(clauses):
        return "undefined"
    if not check_safety(clauses):
        return "unsafe"
    if not check_stratifiable(clauses):
        return "unstratifiable"
    return None


def stratify(clauses: list[Clause]) -> dict[str, int]:
    """A stratum number for every predicate, for a program without static errors."""
    s = {a.pred: 0 for a in _atoms(clauses)}
    edges = _edges(clauses)
    changed = True
    while changed:
        changed = False
        for h, q, neg in edges:
            want = s[q] + (1 if neg else 0)
            if s[h] < want:
                s[h] = want
                changed = True
    return s
