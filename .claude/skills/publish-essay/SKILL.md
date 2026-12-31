---
name: publish-essay
description: Take a finished essay in notes/ to publication on the website and Substack - final editorial pass, prompts page, study page with concept links, index entry, commit and push, Substack post (emailed at once or scheduled), and the link back in the index. Use when the author says an essay is ready, asks to publish, land, release or schedule a note, to post one on Substack, to finish its prompts or study page, or to correct a post that is already out.
---

# Publish an essay

Carries an essay from "the author has finished reading it" to "subscribers have it". The author
decides when it is ready. If the reading pass is still going on, keep editing and do not commit.

The order matters because the last steps cannot be undone. A page on the site can be corrected
quietly. An email cannot, so everything a reader could object to is settled before Substack.

## What the request covers

- "Publish", "land" or "finish line" covers the site: commit and push the essay's own files.
- An email to subscribers needs the author's word on timing: at once, or a slot. The custom is
  Monday, Wednesday or Friday at 16:00 UTC. If they gave neither, prepare everything, then ask.
- Correcting a published Substack post needs their approval each time.
- If the author says to wait, stop before the next commit, push or send.

## 1. Editorial pass

Read the essay from the first line to the last, as a reader who has not seen it. `AGENTS.md` has
the style. The faults that slipped through earlier drafts were mostly of these kinds:

- **A claim wider than its evidence**: "nothing", "always", "cannot", or an example stretched past
  what the source measured. Name the particular things instead.
- **An example a reader will argue with**, even where the argument would be beside the point. It
  costs attention. Change the example.
- **A name written from memory.** Check every author's first name against the paper's own listing.
- **A formula whose use is not shown**, or whose convention (row or column) is left open.
- **Narration about the essay itself**, a referent that dangles, a date that will age ("this autumn").

Then run the checker and look at what it reports:

```bash
python3 .claude/skills/publish-essay/scripts/check_essay.py notes/<slug>.md
```

Check quotations against the source texts by script if they are still at hand. Report the edits to
the author. A change of position is theirs to make, not part of an editorial pass.

## 2. Prompts page

`notes/<slug>.prompts.md` holds the author's own prompts, in order, under headings by phase. Take the
form from the newest one. Keep their words. Leave out approvals, interface text, tool talk, and
material pasted from elsewhere (mark the gap with […]). Read it for anything private: it is public.

## 3. Index entry

Newest first; among close dates, an entry sits above those it builds on. Take the markup from a
neighbor: `<time>`, tags, title link, prompts and study links, description. Remove `Draft`.

- The description is the essay's subtitle followed by "By <model>, in my voice."
- It becomes the Substack subtitle word for word, so keep it to 250 characters.
- The frontmatter `date` and `<time>` agree.

## 4. Commit the essay, then write the study page

A study page names the commit it was written against, so the essay is committed first. Build with
`scripts/build_notes_html.sh <file>`: prompts page first, then the essay, so its footer finds it.

Stage by name. The working tree often holds other sessions' unfinished files: leave them, and tell
the author which ones the essay's notes link to.

`notes/<slug>.study.md`: the format is at the top of `scripts/study.lua`. Use the newest sidecar as
the model. Conventions:

- 20 to 30 questions of 150 to 200 words with the answer. Prefer what a reader can compute, derive
  or tell apart. Never ask for a number that a paper reported.
- Answers keep the essay's marks of what is proved, measured or conjectured.
- `introduces` lists terms with a gloss and `related` terms, spelled as in other sidecars. This
  is what feeds the concept graph.
- Place the essay in `study/tracks.yml` with a `check:` note saying that the placement is
  provisional and the sidecar unreviewed. Add two or so cross-essay questions to the track's file.

Build the sidecar, the essay again, and `python3 scripts/build_study_guide.py`. A silent build is a
good one: the filter reports missing sections, unknown terms and unpaired questions on stderr.

## 5. Push

```bash
git fetch && git log --oneline origin/main..HEAD
```

If commits from another session are listed, ask before pushing them. After the push, wait until the
study page answers 200, which means that the whole build is live.

## 6. Substack

Posting needs `.env` and the saved login. If `status` fails, say so; the author renews the cookie.

```bash
S=.claude/skills/publish-essay/scripts/substack_post.py; PY=.venv-substack/bin/python
$PY $S status                                   # login, and what is queued
$PY scripts/publish_to_substack.py notes/<slug>.md --title "<title>" --subtitle "<description>" \
    --dry-run --json-out <dir>/post.json --assets-dir <dir>/assets --preview <dir>/preview.html
$PY $S inspect <dir>/post.json                  # equations, leftovers, length
```

Look at the preview as a picture. When inline math comes out badly, improve the converter and its
tests (`scripts/test_substack.py`). The essay's source is never made poorer for Substack.

**At once, with email:** run the same command with `--publish` in place of `--dry-run`, once. If it
fails halfway, look with `status` and `verify` before trying again: a second run makes a second post.

**In a slot:** run it with neither flag to create a draft, then
`$PY $S schedule <draft-id> --at 2027-01-04T16:00`.

**In parts:** a body over about 11,000 words is split at a part heading, one post per slot, with
titles "<Title>, Part 1" and slugs `<slug>-part-1`. The website keeps one page.

Then `$PY $S verify <slug>` shows whether it is public and whether the email went out.

**A correction to a post that is out:** `$PY $S replace <slug> "<old>" "<new>"`. It sends no email and
keeps the date. The old text has to occur exactly once.

## 7. Close the loop

- Index: add `<span class="substack-date">Substack: Jan 4</span>` and the `substack-link` before the
  title link. For a scheduled post, the date now and the link once it is out.
- An earlier essay that promised this one: does its sentence still hold, on the site and on Substack?
- Commit, push, and update the notes on the essay queue.
- Tell the author what went out and where, what is unreviewed (the study page), and what was left
  uncommitted.
