"""Entry point."""
import sys

from checks import static_error
from dtypes import ParseError
from engine import evaluate
from lexer import tokenize
from output import answer_queries
from parser import parse


def main() -> int:
    """Run the interpreter on stdin; return the exit status."""
    data = sys.stdin.buffer.read()
    sys.setrecursionlimit(10000)
    try:
        prog = parse(tokenize(data))
    except ParseError:
        sys.stdout.write("error: parse\n")
        return 1
    err = static_error(prog)
    if err is not None:
        sys.stdout.write("error: " + err + "\n")
        return 1
    lines = answer_queries(prog, evaluate(prog))
    sys.stdout.buffer.write("".join(line + "\n" for line in lines).encode("latin-1"))
    sys.stdout.flush()
    return 0


if __name__ == "__main__":
    sys.exit(main())
