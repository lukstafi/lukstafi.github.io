#!/usr/bin/env python3
"""Extract every tool call (with its result) from the Claude Code transcripts
of the Curious OCaml fourth-edition session.

Run:  python3 -I extract_claude.py OUTDIR
Writes OUTDIR/calls.jsonl (one record per tool call, transcript text inside:
keep OUTDIR outside the repository) and prints an inventory.
"""
import glob, json, os, re, sys, collections

ROOT = os.path.expanduser(
    '~/.claude/projects/-Users-lukstafi-curious-ocaml-worktrees-book-update-worthiness-91ac3d/')
SESSION = '25dc05d1-719b-4e6a-b70b-7cd67aab747e'
PERSIST = re.compile(r'Full output saved to: (\S+?\.txt)')


def text_of(content):
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        return '\n'.join(b.get('text', '') for b in content
                         if isinstance(b, dict) and b.get('type') == 'text')
    return ''


def main(outdir):
    os.makedirs(outdir, exist_ok=True)
    files = [ROOT + SESSION + '.jsonl'] + sorted(
        glob.glob(ROOT + SESSION + '/subagents/*.jsonl'))
    metas = {}
    for m in glob.glob(ROOT + SESSION + '/subagents/*.meta.json'):
        aid = os.path.basename(m).split('.')[0].replace('agent-', '')
        metas[aid] = json.load(open(m))
    calls = []
    inv = collections.Counter()
    tmin, tmax = None, None
    for f in files:
        agent = 'main' if f.endswith(SESSION + '.jsonl') else \
            os.path.basename(f).split('.')[0].replace('agent-', '')
        pending = {}
        seq = 0
        msg_ids = set()
        for line in open(f):
            r = json.loads(line)
            ts = r.get('timestamp')
            if ts:
                tmin = ts if tmin is None or ts < tmin else tmin
                tmax = ts if tmax is None or ts > tmax else tmax
            if r.get('type') not in ('assistant', 'user'):
                continue
            side = 'sidechain' if r.get('isSidechain') else 'main'
            c = r['message'].get('content')
            if r['type'] == 'assistant':
                mid = r['message'].get('id')
                if mid not in msg_ids:
                    msg_ids.add(mid)
                    inv[(agent == 'main', 'assistant_messages')] += 1
            if not isinstance(c, list):
                continue
            for b in c:
                if b.get('type') == 'tool_use':
                    seq += 1
                    inv[(agent == 'main', 'tool_calls')] += 1
                    rec = dict(agent=agent, sidechain=side, seq=seq,
                               id=b['id'], tool=b['name'], input=b['input'],
                               t_call=ts, t_result=None, is_error=None,
                               output=None)
                    pending[b['id']] = rec
                    calls.append(rec)
                elif b.get('type') == 'tool_result':
                    rec = pending.get(b['tool_use_id'])
                    if rec is None:
                        continue
                    out = text_of(b.get('content'))
                    m = PERSIST.search(out)
                    if m and os.path.exists(m.group(1)):
                        out = out + '\n[PERSISTED FULL OUTPUT]\n' + open(m.group(1), errors='replace').read()
                    rec.update(t_result=ts, is_error=bool(b.get('is_error')),
                               output=out)
    with open(os.path.join(outdir, 'calls.jsonl'), 'w') as o:
        for rec in calls:
            o.write(json.dumps(rec) + '\n')
    agents = sorted({c['agent'] for c in calls})
    print('transcript files:', len(files), ' agents with tool calls:', len(agents))
    print('time span (UTC):', tmin, '->', tmax)
    for k, v in sorted(inv.items()):
        print(('main' if k[0] else 'subagents'), k[1], v)
    tools = collections.Counter((c['agent'] == 'main', c['tool']) for c in calls)
    for k, v in sorted(tools.items(), key=lambda x: -x[1]):
        print(('main' if k[0] else 'sub '), k[1], v)
    json.dump({a: metas.get(a, {}).get('description') for a in agents},
              open(os.path.join(outdir, 'agents.json'), 'w'), indent=1)


if __name__ == '__main__':
    main(sys.argv[1])
