"""Static checks."""
from dtypes import Anon, Atom, Cmp, Neg, Pos, Program, Term, Var


def _vars(terms: tuple[Term, ...] | list[Term]) -> set[str]:
    return {t.name for t in terms if isinstance(t, Var)}


def _has_anon(terms: tuple[Term, ...] | list[Term]) -> bool:
    return any(isinstance(t, Anon) for t in terms)


def _all_atoms(prog: Program) -> list[Atom]:
    atoms = list(prog.facts) + list(prog.queries)
    for r in prog.rules:
        atoms.append(r.head)
        for lit in r.body:
            if isinstance(lit, (Pos, Neg)):
                atoms.append(lit.atom)
    return atoms


def _arity_error(prog: Program) -> bool:
    seen: dict[str, int] = {}
    for a in _all_atoms(prog):
        if seen.setdefault(a.pred, len(a.args)) != len(a.args):
            return True
    return False


def _unsafe(prog: Program) -> bool:
    for f in prog.facts:
        if any(isinstance(t, (Var, Anon)) for t in f.args):
            return True
    for r in prog.rules:
        if _has_anon(r.head.args):
            return True
        safe: set[str] = set()
        need: set[str] = set(_vars(r.head.args))
        for lit in r.body:
            if isinstance(lit, Pos):
                safe |= _vars(lit.atom.args)
            elif isinstance(lit, Neg):
                need |= _vars(lit.atom.args)
            else:
                assert isinstance(lit, Cmp)
                if _has_anon([lit.left, lit.right]):
                    return True
                need |= _vars([lit.left, lit.right])
        if not need <= safe:
            return True
    return False


def _edges(prog: Program) -> list[tuple[str, str, bool]]:
    out: list[tuple[str, str, bool]] = []
    for r in prog.rules:
        for lit in r.body:
            if isinstance(lit, Pos):
                out.append((r.head.pred, lit.atom.pred, False))
            elif isinstance(lit, Neg):
                out.append((r.head.pred, lit.atom.pred, True))
    return out


def _unstratifiable(prog: Program) -> bool:
    edges = _edges(prog)
    succ: dict[str, set[str]] = {}
    for h, q, _ in edges:
        succ.setdefault(h, set()).add(q)
    for h, q, neg in edges:
        if not neg:
            continue
        seen = {q}
        stack = [q]
        while stack:
            x = stack.pop()
            if x == h:
                return True
            for y in succ.get(x, ()):
                if y not in seen:
                    seen.add(y)
                    stack.append(y)
    return False


def _undefined(prog: Program) -> bool:
    defined = {f.pred for f in prog.facts} | {r.head.pred for r in prog.rules}
    for q in prog.queries:
        if q.pred not in defined:
            return True
    for r in prog.rules:
        for lit in r.body:
            if isinstance(lit, (Pos, Neg)) and lit.atom.pred not in defined:
                return True
    return False


def static_error(prog: Program) -> str | None:
    """Return the highest-priority static error category (arity, unsafe, unstratifiable) or None."""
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
    """Return a stratum number for every predicate name of a stratifiable program."""
    s: dict[str, int] = {a.pred: 0 for a in _all_atoms(prog)}
    edges = _edges(prog)
    changed = True
    while changed:
        changed = False
        for h, q, neg in edges:
            want = s[q] + (1 if neg else 0)
            if s[h] < want:
                s[h] = want
                changed = True
    return s
