"""Entry point."""
import sys

from checks import static_error
from dtypes import ParseError
from engine import compute_model
from lexer import tokenize
from output import answer_query
from parser import parse


def main() -> int:
    """Run the interpreter on stdin; return the exit status."""
    data = sys.stdin.buffer.read().decode("latin-1")
    try:
        prog = parse(tokenize(data))
    except ParseError:
        sys.stdout.write("error: parse\n")
        return 1
    err = static_error(prog)
    if err is not None:
        sys.stdout.write("error: " + err + "\n")
        return 1
    model = compute_model(prog)
    out: list[str] = []
    for q, cnt in zip(prog.queries, prog.counts):
        out.extend(answer_query(q, model, cnt))
    sys.stdout.write("".join(line + "\n" for line in out))
    return 0


if __name__ == "__main__":
    sys.setrecursionlimit(10000)
    raise SystemExit(main())
