"""Entry point."""
import sys

from checks import check_program
from dtypes import ParseError, StaticError
from engine import evaluate
from parser import parse
from render import answer


def run(data: bytes) -> tuple[str, int]:
    """Return (standard output text, exit status) for the program text."""
    try:
        prog = parse(data)
    except ParseError:
        return "error: parse\n", 1
    try:
        strat = check_program(prog)
    except StaticError as e:
        return "error: " + e.category + "\n", 1
    model = evaluate(prog, strat)
    out: list[str] = []
    for q, c in zip(prog.queries, prog.counts):
        out.extend(answer(q, model, c))
    return "".join(line + "\n" for line in out), 0


def main() -> None:
    """Read stdin, run, write stdout, exit."""
    sys.setrecursionlimit(10000)
    text, status = run(sys.stdin.buffer.read())
    sys.stdout.buffer.write(text.encode("latin-1"))
    sys.stdout.flush()
    sys.exit(status)


if __name__ == "__main__":
    main()
