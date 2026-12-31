#!/usr/bin/env python3
"""Checks an essay in notes/ before publication. Reads only; prints what deserves a look.

usage: python3 check_essay.py notes/<slug>.md
"""
import html
import pathlib
import re
import sys

md = pathlib.Path(sys.argv[1]).resolve()
root, slug, text = md.parent.parent, md.stem, md.read_text()
parts = text.split("---", 2)
front, body = (parts[1], parts[2]) if text.startswith("---") and len(parts) == 3 else ("", text)
prose = re.split(r"\n\*Sources\.\*", body)[0]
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
for pattern in (r"this (essay|section|post)", r"as we (saw|have seen)", r"later section", r"it (must|should) be (said|noted|stated)",
                r"worth noting", r"\bthis (year|month|week|spring|summer|autumn|winter)\b", r"\brecently\b"):
    for m in re.finditer(pattern, plain, re.I):
        report("phrase", False, "..." + " ".join(plain[max(0, m.start() - 40):m.end() + 40].split()) + "...")
print(f"      words: {len(re.findall(r'[^\W_]+', plain))}, em dashes: {plain.count('—')}; {problems} to look at")
