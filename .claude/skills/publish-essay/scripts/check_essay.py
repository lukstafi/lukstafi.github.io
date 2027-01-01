#!/usr/bin/env python3
"""Checks an essay in notes/ before publication. Reads only; prints what deserves a look.

usage: python3 check_essay.py notes/<slug>.md [--part N]

With --part N the essay is going out one part at a time and part N is the one being sent: the
phrase checks and the word count cover that part, a part that is not the last may not point ahead,
and the study page is not expected before the last part.
"""
import argparse
import html
import pathlib
import re
import sys

ap = argparse.ArgumentParser()
ap.add_argument("md")
ap.add_argument("--part", type=int)
args = ap.parse_args()
md = pathlib.Path(args.md).resolve()
root, slug, text = md.parent.parent, md.stem, md.read_text()
parts = text.split("---", 2)
front, body = (parts[1], parts[2]) if text.startswith("---") and len(parts) == 3 else ("", text)
sent, later = body, []
if args.part:
    heads = list(re.finditer(r"^## (Part \S+)\.", body, re.M))
    if len(heads) < 2 or not 1 <= args.part <= len(heads):
        sys.exit(f"the essay has {len(heads)} headings of the form '## Part I. Title'; part {args.part} is not among them")
    start = 0 if args.part == 1 else heads[args.part - 1].start()
    sent = body[start:heads[args.part].start() if args.part < len(heads) else len(body)]
    later = [h[1] for h in heads[args.part:]]
prose = re.split(r"\n\*Sources\.\*", sent)[0]
problems = 0


def report(what, ok, detail=""):
    global problems
    problems += not ok
    print(("ok    " if ok else "LOOK  ") + what + (f": {detail}" if detail else ""))


index = (root / "index.html").read_text()
at = index.find(f'href="notes/{slug}.html"')
report("index entry", at >= 0)
if at >= 0:
    entry = index[index.rindex("<li", 0, at):index.index("</li>", at)]
    desc = html.unescape((re.search(r'class="description">(.*?)</span>', entry, re.S) or [0, ""])[1])
    report("description length", 0 < len(desc) <= 250, f"{len(desc)} characters, limit 250")
    subtitle = (re.search(r'^subtitle:\s*"(.*)"', front, re.M) or [0, ""])[1]
    report("description starts with the subtitle", bool(subtitle) and desc.startswith(subtitle.rstrip(".")))
    dates = re.findall(r"^date:\s*(\S+)", front, re.M) + re.findall(r"<time>(.*?)</time>", entry)
    report("dates agree", len(set(dates)) == 1, ", ".join(dates))
    report("no Draft mark", "Draft</span>" not in entry)
    for kind in ("prompts", "study"):
        exists = (md.parent / f"{slug}.{kind}.md").exists()
        if kind == "study" and later and not exists:
            print("wait  study page and its link: after the last part has been read")
            continue
        report(f"{kind} page and its link", exists and f"{slug}.{kind}.html" in entry)

for target, anchor in sorted(set(re.findall(r"(?:lukstafi\.github\.io/notes|\]\(/notes)/([\w.-]+)\.html(?:#([\w-]+))?", body))):
    page = md.parent / f"{target}.html"
    ok = page.exists() and (not anchor or f'id="{anchor}"' in page.read_text())
    if not ok:
        report("internal link", False, f"{target}#{anchor}" if anchor else target)
for image in re.findall(r"\]\((images/[^)\s]+)\)", body):
    if not (md.parent / image).exists():
        report("image", False, image)

plain = re.sub(r"\$\$.*?\$\$|\$[^$\n]*\$|\]\([^)]*\)", " ", prose, flags=re.S)
ahead = [re.escape(name) + r"\b" for name in later] + ([r"\b(next|second|third|later|following) part\b"] if later else [])
for pattern in (*ahead, r"this (essay|section|post)", r"as we (saw|have seen)", r"later section", r"it (must|should) be (said|noted|stated)",
                r"worth noting", r"\bthis (year|month|week|spring|summer|autumn|winter)\b", r"\brecently\b"):
    for m in re.finditer(pattern, plain, re.I):
        report("phrase", False, "..." + " ".join(plain[max(0, m.start() - 40):m.end() + 40].split()) + "...")
print(f"      {'part ' + str(args.part) + ', ' if args.part else ''}words: {len(re.findall(r'[^\W_]+', plain))}, em dashes: {plain.count('—')}; {problems} to look at")
