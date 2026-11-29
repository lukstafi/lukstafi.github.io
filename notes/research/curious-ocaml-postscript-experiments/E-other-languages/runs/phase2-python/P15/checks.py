"""Static checks (spec section 4)."""
from dltypes import Anon, Atom, Clause, Cmp, Fact, Neg, Pos, Query, Rule, Var


def _atoms(clauses: list[Clause]) -> list[Atom]:
    out: list[Atom] = []
    for c in clauses:
        if isinstance(c, (Fact, Query)):
            out.append(c.atom)
        else:
            out.append(c.head)
            for lit in c.body:
                if not isinstance(lit, Cmp):
                    out.append(lit.atom)
    return out


def arity_error(clauses: list[Clause]) -> bool:
    """True if some predicate name occurs with two different arities."""
    seen: dict[str, int] = {}
    for a in _atoms(clauses):
        if seen.setdefault(a.pred, len(a.args)) != len(a.args):
            return True
    return False


def undefined_error(clauses: list[Clause]) -> bool:
    """True if a body atom or query uses a predicate with no fact and no rule head."""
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
                if not isinstance(lit, Cmp) and lit.atom.pred not in defined:
                    return True
    return False


def unsafe_error(clauses: list[Clause]) -> bool:
    """True if any safety condition 1-4 is violated."""
    for c in clauses:
        if isinstance(c, Fact):
            if any(isinstance(t, (Var, Anon)) for t in c.atom.args):
                return True
        elif isinstance(c, Rule):
            if any(isinstance(t, Anon) for t in c.head.args):
                return True
            safe: set[str] = set()
            need: set[str] = {t.name for t in c.head.args if isinstance(t, Var)}
            for lit in c.body:
                if isinstance(lit, Pos):
                    safe.update(t.name for t in lit.atom.args if isinstance(t, Var))
                elif isinstance(lit, Neg):
                    need.update(t.name for t in lit.atom.args if isinstance(t, Var))
                else:
                    for t in (lit.left, lit.right):
                        if isinstance(t, Anon):
                            return True
                        if isinstance(t, Var):
                            need.add(t.name)
            if not need <= safe:
                return True
    return False


def unstratifiable_error(clauses: list[Clause]) -> bool:
    """True if a negative edge lies on a dependency cycle."""
    edges: dict[str, set[str]] = {}
    neg: list[tuple[str, str]] = []
    for c in clauses:
        if isinstance(c, Rule):
            for lit in c.body:
                if isinstance(lit, Cmp):
                    continue
                edges.setdefault(c.head.pred, set()).add(lit.atom.pred)
                if isinstance(lit, Neg):
                    neg.append((c.head.pred, lit.atom.pred))
    for h, q in neg:
        seen = {q}
        stack = [q]
        while stack:
            x = stack.pop()
            if x == h:
                return True
            for y in edges.get(x, ()):
                if y not in seen:
                    seen.add(y)
                    stack.append(y)
    return False


def static_error(clauses: list[Clause]) -> str | None:
    """The first error category in priority order (arity, unsafe, unstratifiable), or None."""
    if arity_error(clauses):
        return "arity"
    if undefined_error(clauses):
        return "undefined"
    if unsafe_error(clauses):
        return "unsafe"
    if unstratifiable_error(clauses):
        return "unstratifiable"
    return None
