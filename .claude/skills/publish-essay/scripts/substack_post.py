#!/usr/bin/env python3
"""The Substack steps around scripts/publish_to_substack.py. Run with .venv-substack/bin/python.

  status                          check the login and list scheduled posts
  part NOTE.md N --subtitle S --out DIR [--lead TEXT]   cut part N of an essay into DIR, ready to post
  inspect POST.json               summarize a dry run: equations, leftovers, length
  schedule ID --at 2027-01-04T16:00 [--slug SLUG]     schedule a draft (UTC); it will be emailed
  publish ID [--slug SLUG]        publish a draft now; it is emailed, and that cannot be undone
  verify SLUG                     is the post public, and did its email go out?
  replace SLUG OLD NEW [OLD NEW ...]   change sentences of a published post, without an email
  insert SLUG AFTER NOTE.md       add the paragraphs of NOTE.md after the paragraph that ends with AFTER

Corrections go in one request however many there are: Substack refuses after about five in a row.
"""
import argparse
import collections
import datetime
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[4]
sys.path.insert(0, str(ROOT / "scripts"))


def connect():
    import publish_to_substack as P
    P.load_env(P.REPO_ROOT)
    api = P.make_api()
    return api, api.publication_url.split("/api/")[0]


def public(api, site, slug):
    r = api._session.get(f"{site}/api/v1/posts/{slug}")
    if not r.ok:
        sys.exit(f"no public post at {site}/p/{slug} (status {r.status_code})")
    return r.json()


PART_HEADING = r"^## Part \S+\."


def part_bounds(body, n):
    """Where part n (from 1) of an essay body starts and ends, and how many parts there are.
    Part 1 takes what stands before its heading. The last part takes what follows it (sources)."""
    heads = [m.start() for m in re.finditer(PART_HEADING, body, re.M)]
    if len(heads) < 2 or not 1 <= n <= len(heads):
        sys.exit(f"the essay has {len(heads)} headings of the form '## Part I. Title'; part {n} is not among them")
    return (0 if n == 1 else heads[n - 1]), (heads[n] if n < len(heads) else len(body)), len(heads)


def part(a):
    md = pathlib.Path(a.md).resolve()
    _, front, body = md.read_text().split("---", 2)
    start, end, count = part_bounds(body, a.n)
    piece = body[start:end].strip() + "\n"
    if a.lead:
        piece = a.lead.strip() + "\n\n" + piece
    title = re.search(r'^title:\s*"(.*)"', front, re.M)[1]
    title += (" " if title[-1] in "?!" else ", ") + f"Part {a.n}"
    if len(a.subtitle) > 250:
        sys.exit(f"the subtitle has {len(a.subtitle)} characters; Substack takes 250")
    keep = "".join(line + "\n" for line in front.splitlines() if re.match(r"(author|date):", line))
    out = pathlib.Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    (out / md.name).write_text(f"---\ntitle: {json.dumps(title, ensure_ascii=False)}\n"
                               f"subtitle: {json.dumps(a.subtitle, ensure_ascii=False)}\n{keep}---\n\n{piece}")
    prompts = md.with_name(md.stem + ".prompts.md")
    if prompts.exists():
        (out / prompts.name).write_text(prompts.read_text())
    if (md.parent / "images").exists() and not (out / "images").exists():
        (out / "images").symlink_to(md.parent / "images")
    slug = f"{md.stem}-part-{a.n}"
    print(f"{out / md.name}: part {a.n} of {count}, {len(piece.split())} words, "
          f"{piece.count('$$') // 2} display equations\n"
          f"  title: {title}\n  slug to set: {slug}\n"
          f"  next: scripts/publish_to_substack.py {out / md.name} --site-url https://lukstafi.github.io/notes --dry-run ...")


def status(a):
    api, site = connect()
    api.get_user_id()
    r = api._session.get(f"{api.publication_url}/post_management/scheduled",
                         params=dict(offset=0, limit=25, order_by="trigger_at", order_direction="asc"))
    r.raise_for_status()
    posts = r.json().get("posts", [])
    print(f"login works for {site}; {len(posts)} scheduled")
    for p in posts:
        when = p.get("trigger_at") or (p.get("postSchedules") or [{}])[0].get("trigger_at")
        print(" ", p.get("id"), when, p.get("draft_title") or p.get("title"))


def inspect(a):
    post = json.loads(pathlib.Path(a.json).read_text())
    kinds, blocks = collections.Counter(), []

    def text(n):
        return n["text"] if n.get("type") == "text" else "".join(map(text, n.get("content") or []))

    def walk(n):
        kinds[n.get("type")] += 1
        if n.get("type") == "latex_block":
            blocks.append(n["attrs"]["persistentExpression"])
        for c in n.get("content") or []:
            walk(c)

    walk(post["body"])
    s = "\n".join(text(n) for n in post["body"]["content"])
    print(post["title"], "|", post.get("subtitle"), f"({len(post.get('subtitle') or '')} characters, limit 250)")
    print(f"{len(s.split())} words, {kinds['captionedImage']} images, {len(blocks)} block equations "
          "(compare with the essay's display equations):")
    for b in blocks:
        print("   ", b[:100])
    print("leftover TeX:", sorted(set(re.findall(r"\S*[\\$]\S*", s))) or "none")
    print("scripts Unicode could not set:", sorted(set(re.findall(r"[^\s/]*[_^][^\s/]*", s))) or "none")


def schedule(a):
    at = datetime.datetime.fromisoformat(a.at).replace(tzinfo=datetime.timezone.utc)
    if at <= datetime.datetime.now(datetime.timezone.utc):
        sys.exit("that time has passed")
    api, _ = connect()
    if a.slug:
        api.put_draft(a.id, slug=a.slug)
    api.prepublish_draft(a.id)
    api.schedule_draft(a.id, at)
    print("scheduled", a.id, "for", at.isoformat())


def publish(a):
    api, site = connect()
    if api.get_draft(a.id).get("is_published"):
        sys.exit("that post is already published; nothing was sent")
    if a.slug:
        api.put_draft(a.id, slug=a.slug)
    api.prepublish_draft(a.id)
    r = api.publish_draft(a.id, send=True)
    print(f"published {a.id}: {site}/p/{r.get('slug')}, email sent {r.get('email_sent_at') or 'NO'}")


def verify(a):
    api, site = connect()
    post = public(api, site, a.slug)
    d = api.get_draft(post["id"])
    print(f"{site}/p/{a.slug}\n  id {post['id']}, {post['title']}\n  published {d.get('post_date')}, "
          f"email sent {d.get('email_sent_at') or 'NO'}, audience {d.get('audience')}")


def text_of(n):
    return n["text"] if n.get("type") == "text" else "".join(map(text_of, n.get("content") or []))


def replace_in(doc, pairs):
    """Apply (old, new) pairs to the text runs of doc. Each old must occur exactly once, in one run."""
    runs = []

    def walk(n):
        if n.get("type") == "text":
            runs.append(n)
        for c in n.get("content") or []:
            walk(c)

    walk(doc)
    for old, new in pairs:
        hits = sum(r["text"].count(old) for r in runs)
        if hits != 1:
            sys.exit(f"{old[:60]!r} occurs {hits} times in one run of plain text; nothing changed")
        for r in runs:
            r["text"] = r["text"].replace(old, new)


def insert_after(doc, after, new):
    """Put the nodes `new` after the one top-level paragraph whose text ends with `after`."""
    top = doc["content"]
    if text_of(new[0]) in [text_of(n) for n in top]:
        sys.exit("the first new paragraph is already in the post; nothing changed")
    at = [i for i, n in enumerate(top) if n.get("type") == "paragraph" and text_of(n).rstrip().endswith(after)]
    if len(at) != 1:
        sys.exit(f"{len(at)} paragraphs end with that text; nothing changed")
    top[at[0] + 1:at[0] + 1] = new


def correct(slug, change):
    """Change the body of a published post with one request and republish it without an email."""
    api, site = connect()
    pid = public(api, site, slug)["id"]
    before = api.get_draft(pid)
    raw = before["draft_body"]
    doc = json.loads(raw) if isinstance(raw, str) else raw
    change(doc)
    api.put_draft(pid, draft_body=json.dumps(doc, ensure_ascii=False))
    api.prepublish_draft(pid)
    api.publish_draft(pid, send=False)
    after = api.get_draft(pid)
    same = all(before.get(k) == after.get(k) for k in ("post_date", "email_sent_at"))
    print("changed; date and email record", "unchanged" if same else "CHANGED, look at the post")


def replace(a):
    if len(a.pairs) % 2:
        sys.exit("give OLD NEW pairs")
    pairs = list(zip(a.pairs[::2], a.pairs[1::2]))
    correct(a.slug, lambda doc: replace_in(doc, pairs))
    print(f"{len(pairs)} replaced")


def insert(a):
    import publish_to_substack as P
    new = P.substackify(P.convert(pathlib.Path(a.md))["body"])["content"]
    correct(a.slug, lambda doc: insert_after(doc, a.after, new))
    print(f"{len(new)} paragraphs inserted")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(required=True)
    sub.add_parser("status").set_defaults(run=status)
    q = sub.add_parser("part"); q.add_argument("md"); q.add_argument("n", type=int); q.add_argument("--subtitle", required=True)
    q.add_argument("--out", required=True); q.add_argument("--lead"); q.set_defaults(run=part)
    q = sub.add_parser("inspect"); q.add_argument("json"); q.set_defaults(run=inspect)
    q = sub.add_parser("schedule"); q.add_argument("id", type=int); q.add_argument("--at", required=True); q.add_argument("--slug"); q.set_defaults(run=schedule)
    q = sub.add_parser("publish"); q.add_argument("id", type=int); q.add_argument("--slug"); q.set_defaults(run=publish)
    q = sub.add_parser("verify"); q.add_argument("slug"); q.set_defaults(run=verify)
    q = sub.add_parser("replace"); q.add_argument("slug"); q.add_argument("pairs", nargs="+", metavar="OLD NEW"); q.set_defaults(run=replace)
    q = sub.add_parser("insert"); q.add_argument("slug"); q.add_argument("after"); q.add_argument("md"); q.set_defaults(run=insert)
    args = p.parse_args()
    args.run(args)
