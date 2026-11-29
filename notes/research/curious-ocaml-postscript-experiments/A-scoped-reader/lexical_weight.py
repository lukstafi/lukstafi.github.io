#!/usr/bin/env python3
"""Lexical weight of the sources in this directory.

For each group of files, with comments removed and string contents emptied,
report what share of the non-blank characters is punctuation (anything that
is not a letter, a digit or an underscore) and what share needs the shift key
on a US keyboard (capitals and ~!@#$%^&*()_+{}|:"<>?).

Also reports the same for the three versions of `first_lines` printed in the
essay, and for the one type the essay respells.

Run: python3 lexical_weight.py
"""
import glob
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
SHIFTED = set('~!@#$%^&*()_+{}|:"<>?')


def strip(src, lang):
    if lang == "rs":
        src = re.sub(r"//.*", "", src)
        src = re.sub(r"/\*.*?\*/", "", src, flags=re.S)
    else:
        src = re.sub(r"\(\*.*?\*\)", "", src, flags=re.S)
    return re.sub(r'"(\\.|[^"\\])*"', '""', src)


def measure(src):
    chars = [c for c in src if not c.isspace()]
    punct = sum(1 for c in chars if not (c.isalnum() or c == "_"))
    shift = sum(1 for c in chars if c.isupper() or c in SHIFTED)
    lines = sum(1 for l in src.splitlines() if l.strip())
    return len(chars), punct, shift, lines


def row(name, n, total, punct, shift, lines):
    print(f"| {name} | {n} | {lines} | {total} | "
          f"{punct / total:.0%} | {shift / total:.0%} |")


GROUPS = [
    ("Rust", "rust_*.rs", "rs"),
    ("OCaml", "ocaml_*.ml", "ml"),
    ("OxCaml", "ox*.ml", "ml"),
]

SNIPPETS = [
    ("OCaml `first_lines` (book)", "ml", """
let first_lines n filename =
  Scoped.with_lines filename (fun next ->
    stake n (stream_of_reader next))
"""),
    ("OxCaml local stream and `first_lines`", "ml", """
type 'a lstream =
  | LNil
  | LCons of 'a @@ global * (unit -> 'a lstream @ local)

let rec lstake n s =
  match s with
  | LCons (a, t) when n > 0 -> a :: lstake (n - 1) (t ())
  | _ -> []

let rec lstream_of_reader next = exclave_
  match next () with
  | None -> LNil
  | Some x -> LCons (x, fun () -> exclave_ lstream_of_reader next)

let first_lines n filename =
  with_lines filename (fun next ->
    lstake n (lstream_of_reader next) [@nontail])
"""),
    ("Rust `first_lines`", "rs", """
fn first_lines(n: usize, path: &str) -> std::io::Result<Vec<String>> {
    BufReader::new(File::open(path)?).lines().take(n).collect()
}
"""),
    ("Rust type", "rs", "std::io::Result<Vec<String>>"),
    ("the same type, OCaml spelling", "ml", "string vec Std.Io.result"),
]

print("| Sources | Files | Code lines | Characters | Punctuation | Shifted |")
print("|---|---|---|---|---|---|")
for name, pattern, lang in GROUPS:
    files = sorted(glob.glob(os.path.join(HERE, pattern)))
    tot = [0, 0, 0, 0]
    shares = []
    for f in files:
        m = measure(strip(open(f).read(), lang))
        tot = [a + b for a, b in zip(tot, m)]
        shares.append(m[1] / m[0])
    row(name, len(files), *tot)
    print(f"|   per file, punctuation | | | | "
          f"{min(shares):.0%} to {max(shares):.0%} | |")

print()
print("| Snippet | Characters | Punctuation | Shifted | Shifted keys |")
print("|---|---|---|---|---|")
for name, lang, src in SNIPPETS:
    total, punct, shift, _ = measure(strip(src, lang))
    print(f"| {name} | {total} | {punct / total:.0%} | "
          f"{shift / total:.0%} | {shift} |")
