"""Entry point."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from dparser import parse  # noqa: E402
from dtypes import ParseError  # noqa: E402
from engine import compute_model  # noqa: E402
from lexer import tokenize  # noqa: E402
from output import answer_queries  # noqa: E402
from static import static_error  # noqa: E402


def main() -> int:
    """Read stdin, run the pipeline, print output; return the exit status."""
    data = sys.stdin.buffer.read()
    try:
        clauses = parse(tokenize(data))
    except ParseError:
        sys.stdout.write("error: parse\n")
        return 1
    err = static_error(clauses)
    if err is not None:
        sys.stdout.write("error: " + err + "\n")
        return 1
    lines = answer_queries(clauses, compute_model(clauses))
    sys.stdout.buffer.write("".join(line + "\n" for line in lines).encode("latin-1"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
