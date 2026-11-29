"""Entry point: read stdin, check, evaluate, print."""
import sys

from checks import static_error
from dltypes import ParseError
from engine import evaluate
from lexer import tokenize
from parser import parse
from render import answer_queries


def main() -> int:
    """Run the whole pipeline; return the exit status."""
    src = sys.stdin.buffer.read()
    try:
        clauses = parse(tokenize(src))
    except ParseError:
        sys.stdout.write("error: parse\n")
        return 1
    err = static_error(clauses)
    if err is not None:
        sys.stdout.write("error: " + err + "\n")
        return 1
    lines = answer_queries(clauses, evaluate(clauses))
    sys.stdout.buffer.write("".join(line + "\n" for line in lines).encode("latin-1"))
    sys.stdout.flush()
    return 0


if __name__ == "__main__":
    sys.exit(main())
