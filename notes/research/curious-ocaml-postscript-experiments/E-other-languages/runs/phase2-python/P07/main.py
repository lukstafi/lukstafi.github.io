"""Entry point."""
import sys

from dtypes import ParseError
from dparse import parse_program
from static import static_error
from engine import compute_model
from render import answer_queries


def main() -> int:
    """Read stdin, run the pipeline, print output; return the exit status."""
    sys.setrecursionlimit(100000)
    data = sys.stdin.buffer.read()
    try:
        clauses = parse_program(data)
    except ParseError:
        sys.stdout.write("error: parse\n")
        return 1
    err = static_error(clauses)
    if err is not None:
        sys.stdout.write("error: " + err + "\n")
        return 1
    lines = answer_queries(clauses, compute_model(clauses))
    sys.stdout.flush()
    sys.stdout.buffer.write("".join(line + "\n" for line in lines).encode("latin-1"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
