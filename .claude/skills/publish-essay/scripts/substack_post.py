#!/usr/bin/env python3
"""The Substack steps around scripts/publish_to_substack.py. Run with .venv-substack/bin/python.

  status                          check the login and list scheduled posts
  inspect POST.json               summarize a dry run: equations, leftovers, length
  schedule ID --at 2027-01-04T16:00 [--slug SLUG]     schedule a draft (UTC); it will be emailed
  verify SLUG                     is the post public, and did its email go out?
  replace SLUG OLD NEW            change one sentence of a published post, without an email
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


def verify(a):
    api, site = connect()
    post = public(api, site, a.slug)
    d = api.get_draft(post["id"])
    print(f"{site}/p/{a.slug}\n  id {post['id']}, {post['title']}\n  published {d.get('post_date')}, "
          f"email sent {d.get('email_sent_at') or 'NO'}, audience {d.get('audience')}")


def replace(a):
    api, site = connect()
    pid = public(api, site, a.slug)["id"]
    before = api.get_draft(pid)
    raw = before["draft_body"]
    raw = raw if isinstance(raw, str) else json.dumps(raw, ensure_ascii=False)
    doc, hits = json.loads(raw), 0

    def walk(n):
        nonlocal hits
        if n.get("type") == "text" and a.old in n["text"]:
            hits += n["text"].count(a.old)
            n["text"] = n["text"].replace(a.old, a.new)
        for c in n.get("content") or []:
            walk(c)

    walk(doc)
    if hits != 1:
        sys.exit(f"the old text occurs {hits} times in one run of plain text; nothing changed")
    api.put_draft(pid, draft_body=json.dumps(doc, ensure_ascii=False))
    api.prepublish_draft(pid)
    api.publish_draft(pid, send=False)
    after = api.get_draft(pid)
    same = all(before.get(k) == after.get(k) for k in ("post_date", "email_sent_at"))
    print("replaced; date and email record", "unchanged" if same else "CHANGED, look at the post")


p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
sub = p.add_subparsers(required=True)
sub.add_parser("status").set_defaults(run=status)
q = sub.add_parser("inspect"); q.add_argument("json"); q.set_defaults(run=inspect)
q = sub.add_parser("schedule"); q.add_argument("id", type=int); q.add_argument("--at", required=True); q.add_argument("--slug"); q.set_defaults(run=schedule)
q = sub.add_parser("verify"); q.add_argument("slug"); q.set_defaults(run=verify)
q = sub.add_parser("replace"); q.add_argument("slug"); q.add_argument("old"); q.add_argument("new"); q.set_defaults(run=replace)
args = p.parse_args()
args.run(args)
