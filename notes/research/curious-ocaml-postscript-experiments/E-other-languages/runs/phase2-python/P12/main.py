"""Entry point."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from checks import check, strata  # noqa: E402
from dlparse import parse  # noqa: E402
from dtypes import ParseError  # noqa: E402
from engine import evaluate  # noqa: E402
from output import render  # noqa: E402


def main() -> int:
    """Read stdin, run the pipeline, print result; return the exit status."""
    sys.setrecursionlimit(10000)
    data = sys.stdin.buffer.read()
    try:
        prog = parse(data)
    except ParseError:
        sys.stdout.write("error: parse\n")
        return 1
    err = check(prog)
    if err is not None:
        sys.stdout.write("error: " + err + "\n")
        return 1
    st = strata(prog)
    assert st is not None
    sys.stdout.write(render(prog, evaluate(prog, st)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
