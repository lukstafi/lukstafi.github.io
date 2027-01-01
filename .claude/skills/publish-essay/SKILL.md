---
name: publish-essay
description: Take a finished essay in notes/ to publication on the website and Substack - final editorial pass, prompts page, study page with concept links, index entry, commit and push, Substack post (emailed at once or scheduled), and the link back in the index. Also for sending out the first part of an essay while the author is still reading the rest. Use when the author says an essay or a part of one is ready, asks to publish, land, release or schedule a note, to post one on Substack, to finish its prompts or study page, or to correct a post that is already out.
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
- A request that lists its steps ("the index entry, the prompts page, then post it") still includes
  the editorial pass of what is being sent. The author's own reading is not that pass. Leave it out
  only if they say it has been done.
- If only the first part of an essay is ready, the steps below apply to that part, with the
  differences given in "One part at a time".

## 1. Editorial pass

Read the essay from the first line to the last, as a reader who has not seen it. `AGENTS.md` has
the style. The faults that slipped through earlier drafts were mostly of these kinds:

- **A claim wider than its evidence**: "nothing", "always", "cannot", or an example stretched past
  what the source measured. Name the particular things instead.
- **A result of our own described past its measurement.** Open the record of the run (its README
  and output) and read what was run: what went in, what was left out, what the number compares. A
  margin between two tokens is not accuracy. A model run without the start token it was trained
  with is not the model as its makers run it. If the essay's opening says the model does something,
  find the number that says so.
- **An example a reader will argue with**, even where the argument would be beside the point. It
  costs attention. Change the example.
- **A name or a date written from memory.** Check every author's first name against the paper's own
  listing, and every date against the source.
- **A formula whose use is not shown**, or whose convention (row or column) is left open.
- **One thing under two names** in different sections, so that a reader cannot tell which is meant.
- **Narration about the essay itself**, a referent that dangles, a date that will age ("this autumn").

Then run the checker and look at what it reports:

```bash
python3 .claude/skills/publish-essay/scripts/check_essay.py notes/<slug>.md    # add --part N for one part
```

Check quotations against the source texts by script if they are still at hand. Report the edits to
the author. A change of position is theirs to make, not part of an editorial pass. So is a finding
that changes what the essay can claim: say what was found, recommend, and wait.

## 2. Prompts page

`notes/<slug>.prompts.md` holds the author's own prompts, in order, under headings by phase. Take the
form from the newest one. Keep their words. Leave out approvals, interface text, tool talk, and
material pasted from elsewhere (mark the gap with […]). Read it for anything private: it is public.

## 3. Index entry

Newest first; among close dates, an entry sits above those it builds on. Take the markup from a
neighbor: `<time>`, tags, title link, prompts and study links, description. Remove `Draft`.

- The description is the essay's subtitle followed by "By <model>, in my voice." Who is credited is
  the author's choice. Ask if more than one model wrote.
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

**In parts:** a body over about 11,000 words, or one the author wants split, goes out one post per
part. The website keeps one page. The essay marks its parts with headings `## Part I. <Title>`, and
its sections sit one level down.

```bash
$PY $S part notes/<slug>.md 1 --subtitle "<what this part shows> By <model>, in my voice." --out <dir>/p1
$PY scripts/publish_to_substack.py <dir>/p1/<slug>.md --site-url https://lukstafi.github.io/notes \
    --dry-run --json-out <dir>/p1/post.json --assets-dir <dir>/p1/assets --preview <dir>/p1/preview.html
$PY scripts/publish_to_substack.py <dir>/p1/<slug>.md --site-url https://lukstafi.github.io/notes   # a draft
$PY $S publish <draft-id> --slug <slug>-part-1        # at once, emailed; or: schedule ... --slug <slug>-part-1
```

- `part` writes the part under the essay's own filename, with the prompts page and the images beside
  it, so that the footer and the links point at the real page. Part 1 takes the opening. The last
  part takes the sources.
- The title is "<Title>, Part 1". The subtitle is the part's own, with the credit, in 250 characters.
- Substack's own slug drops the digit. Always create a draft and give the slug to `publish` or
  `schedule`. Do not use `--publish` for a part.
- A part that opens on something the one before it set up gets `--lead "<one italic line with a link
  to Part 1>"`. Earlier two-part essays opened Part 2 on its heading with no such line.

Then `$PY $S verify <slug>` shows whether it is public and whether the email went out.

**A correction to a post that is out** sends no email and keeps the date. Give all of them in one
command, because Substack refuses after about five requests in a row.

```bash
$PY $S replace <slug> "<old>" "<new>" ["<old>" "<new>" ...]   # each old text occurs once, within one
                                                              # run of plain text (no math or link inside)
$PY $S insert <slug> "<end of the paragraph before>" <file.md>   # whole paragraphs, such as a dated note
```

The public page is cached for some minutes. `verify` and the API show the new text at once.

## 7. Close the loop

- Index: add `<span class="substack-date">Substack: Jan 4</span>` and the `substack-link` before the
  title link. For a scheduled post, the date now and the link once it is out. For parts, one span
  (`Substack: Part 1 Jan 1, Part 2 Jan 4`) and one link for each part (`Substack part 1 ↗`).
- An earlier essay that promised this one: does its sentence still hold, on the site and on Substack?
- Commit, push, and update the notes on the essay queue.
- Tell the author what went out and where, what is unreviewed (the study page), and what was left
  uncommitted.

## One part at a time

The author may send Part 1 while still reading Part 2. Then each step covers the part that goes out,
and some steps wait.

**Now, for the part being sent:**

1. The editorial pass, on that part only (`check_essay.py ... --part 1`). It is not skipped because
   the rest is unread. The part goes to every subscriber.
2. The part has to stand alone. It does not point ahead to a part that may still change: the checker
   reports "Part II" and "the next part" in an earlier part. It does not need the sources note,
   because the post links to the whole page.
3. The prompts page, up to the reading of this part. Its opening says that the rest will be added.
4. The index entry, and the commit and push of the whole page. The post links to the page, so the
   unread part is public from then on. Say so before pushing. The author may keep the `Draft` mark
   on the entry until the last part has been read.
5. The Substack post for the part, as under "In parts", then the index span and link for it.

**After the author has read the last part:**

- The editorial pass of each later part, before it is sent.
- The study page, the concept links and the place in `study/tracks.yml`. Questions reach across the
  whole essay, and a later part can change what an earlier one is taken to have shown.
- The prompts for the later reading, added to the prompts page.
- The later posts, the rest of the index span, and the check of essays that promised this one.

**Keep the parts in step.** A change to a part that is already out goes to the site and, with the
author's approval, to the Substack post by `replace` or `insert`. Where a later finding changes what
an earlier part said, the text stays and a dated note in square brackets goes under the paragraph,
as in the older essays (`[*Added January 2027.* ...]`), on the site and in the post.

In the notes on the essay queue, record which part is out, what the author has read, and what waits.
