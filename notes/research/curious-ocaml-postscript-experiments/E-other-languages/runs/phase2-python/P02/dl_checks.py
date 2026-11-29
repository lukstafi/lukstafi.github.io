"""Static checks."""
from dl_types import Anon, Atom, Clause, Cmp, DatalogError, Fact, Neg, Pos, Query, Rule, Term, Var


def _atoms(clauses: list[Clause]) -> list[Atom]:
    """Every atom of the program."""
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


def _arity_ok(clauses: list[Clause]) -> bool:
    """True when each predicate name has a single arity."""
    ar: dict[str, int] = {}
    for a in _atoms(clauses):
        if ar.setdefault(a.pred, len(a.args)) != len(a.args):
            return False
    return True


def _vars(terms: tuple[Term, ...]) -> set[str]:
    return {t.name for t in terms if isinstance(t, Var)}


def _has_anon(terms: tuple[Term, ...]) -> bool:
    return any(isinstance(t, Anon) for t in terms)


def _safe(clauses: list[Clause]) -> bool:
    """True when no clause violates the safety conditions."""
    for c in clauses:
        if isinstance(c, Fact):
            if any(not hasattr(t, "value") for t in c.atom.args):
                return False
        elif isinstance(c, Rule):
            if _has_anon(c.head.args):
                return False
            bound: set[str] = set()
            need = _vars(c.head.args)
            for lit in c.body:
                if isinstance(lit, Pos):
                    bound |= _vars(lit.atom.args)
                elif isinstance(lit, Neg):
                    need |= _vars(lit.atom.args)
                else:
                    pair = (lit.left, lit.right)
                    if _has_anon(pair):
                        return False
                    need |= _vars(pair)
            if not need <= bound:
                return False
    return True


def _edges(clauses: list[Clause]) -> list[tuple[str, str, bool]]:
    """Dependency edges (head, body predicate, negative?)."""
    out: list[tuple[str, str, bool]] = []
    for c in clauses:
        if isinstance(c, Rule):
            for lit in c.body:
                if isinstance(lit, Pos):
                    out.append((c.head.pred, lit.atom.pred, False))
                elif isinstance(lit, Neg):
                    out.append((c.head.pred, lit.atom.pred, True))
    return out


def _stratifiable(clauses: list[Clause]) -> bool:
    """True when no negative edge lies on a cycle."""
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
            if x == h:
                return False
            for y in adj.get(x, ()):
                if y not in seen:
                    seen.add(y)
                    stack.append(y)
    return True


def _defined_ok(clauses: list[Clause]) -> bool:
    """True when every body atom and query predicate is defined."""
    defined = {c.atom.pred for c in clauses if isinstance(c, Fact)}
    defined |= {c.head.pred for c in clauses if isinstance(c, Rule)}
    for c in clauses:
        if isinstance(c, Query):
            if c.atom.pred not in defined:
                return False
        elif isinstance(c, Rule):
            for lit in c.body:
                if isinstance(lit, (Pos, Neg)) and lit.atom.pred not in defined:
                    return False
    return True


def check_program(clauses: list[Clause]) -> None:
    """Raise DatalogError with the first failing category (arity, unsafe, unstratifiable)."""
    if not _arity_ok(clauses):
        raise DatalogError("arity")
    if not _defined_ok(clauses):
        raise DatalogError("undefined")
    if not _safe(clauses):
        raise DatalogError("unsafe")
    if not _stratifiable(clauses):
        raise DatalogError("unstratifiable")


def stratify(clauses: list[Clause]) -> dict[str, int]:
    """Return a stratum number for every predicate name of a stratifiable program."""
    s: dict[str, int] = {a.pred: 0 for a in _atoms(clauses)}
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
