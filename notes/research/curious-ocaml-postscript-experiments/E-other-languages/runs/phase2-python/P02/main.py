"""Entry point."""
import sys

from dl_checks import check_program
from dl_engine import compute_model
from dl_output import answer_queries
from dl_parser import parse_program
from dl_types import DatalogError


def main() -> int:
    """Read stdin, run the pipeline, print output; return the exit status."""
    data = sys.stdin.buffer.read()
    try:
        clauses = parse_program(data)
        check_program(clauses)
    except DatalogError as e:
        sys.stdout.write("error: " + e.category + "\n")
        return 1
    lines = answer_queries(clauses, compute_model(clauses))
    sys.stdout.buffer.write("".join(l + "\n" for l in lines).encode("latin-1"))
    return 0


if __name__ == "__main__":
    sys.setrecursionlimit(10000)
    raise SystemExit(main())
