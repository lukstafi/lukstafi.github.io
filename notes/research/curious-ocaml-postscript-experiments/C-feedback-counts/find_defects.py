#!/usr/bin/env python3
"""Search the Claude Code transcripts for the moments the known defects
surfaced: tool outputs and the agents' own text (never the human's
prompts or the prompts the main agent wrote for subagents).

Run:  python3 -I find_defects.py OUTFILE
Writes hits (timestamp, agent, where, excerpt) to OUTFILE (keep it out of
the repository: it contains transcript text).
"""
import glob, json, os, re, sys

ROOT = os.path.expanduser(
    '~/.claude/projects/-Users-lukstafi-curious-ocaml-worktrees-book-update-worthiness-91ac3d/')
SESSION = '25dc05d1-719b-4e6a-b70b-7cd67aab747e'

PATTERNS = {
    'pp-off-by-one': r'off[- ]by[- ]one|GBeg 9|docpos.{0,80}(wrong|bug|off)|line end',
    'rb-bubble': r'LEAVES FAILS|check fails at depth|bubble.{0,120}(wrong|bug|fail|incorrect|double black)|(wrong|bug|fail|incorrect).{0,120}bubble',
    'honey-missed': r'(?i)honey.{0,200}(miss|lose|lost|fewer|oracle)|(miss|lose|lost|fewer).{0,120}solution',
    'pf-double-count': r'(?i)(twice|double[- ]count|counted .{0,30}twice|observ\w* .{0,40}twice)',
    'resample-zero': r'(?i)zero[- ]weight|weight 0\b|weight of zero',
    'subst-twice': r'(?i)substitut\w* .{0,60}twice|applied twice|twice.{0,60}substitut',
    'freevars-no-var': r'(?i)(free[- ]?var\w*).{0,160}(no |missing |without ).{0,30}(var|variable) case|(no|missing) `?Var`? case',
    'bogue-queue-scale': r'(?i)(queued? .{0,60}(inside|within|from) .{0,40}(queued|command)|pixel scale|BOGUE_SCALE|scale factor|hidpi|retina)',
    'Y-f-claim': r'Y f\)? (reduces|->|→|=β|beta)|f \(Y f\)',
}


def texts(f):
    agent = 'main' if f.endswith(SESSION + '.jsonl') else os.path.basename(f).split('.')[0].replace('agent-', '')
    first_user = True
    for line in open(f):
        r = json.loads(line)
        if r.get('type') not in ('assistant', 'user'):
            continue
        ts = r.get('timestamp')
        c = r['message'].get('content')
        if r['type'] == 'user':
            if isinstance(c, str):
                continue  # a prompt (human, or main agent to a subagent): skip
            for b in c:
                if b.get('type') == 'tool_result':
                    cc = b.get('content')
                    t = cc if isinstance(cc, str) else '\n'.join(x.get('text', '') for x in (cc or []) if isinstance(x, dict))
                    # skip subagent reports and SendMessage texts relayed to main
                    yield ts, agent, 'tool_output', t
                # plain text blocks in user records are prompts: skipped
        else:
            for b in c or []:
                if b.get('type') == 'text':
                    yield ts, agent, 'agent_text', b['text']
                elif b.get('type') == 'tool_use':
                    inp = b['input']
                    if b['name'] == 'Bash':
                        yield ts, agent, 'bash_cmd', inp.get('command', '')
                    elif b['name'] in ('Edit', 'Write'):
                        yield ts, agent, 'edit:' + inp.get('file_path', '').split('/')[-1], \
                            inp.get('new_string', '') + inp.get('content', '')


def main(outfile):
    files = [ROOT + SESSION + '.jsonl'] + sorted(glob.glob(ROOT + SESSION + '/subagents/*.jsonl'))
    with open(outfile, 'w') as o:
        for key, pat in PATTERNS.items():
            rx = re.compile(pat, re.S)
            hits = []
            for f in files:
                for ts, agent, where, t in texts(f):
                    for m in rx.finditer(t or ''):
                        hits.append((ts, agent, where, t[max(0, m.start() - 300): m.end() + 300].replace('\n', ' | ')))
                        break
            hits.sort()
            o.write(f'##### {key}: {len(hits)} hits\n')
            for h in hits[:60]:
                o.write(f'{h[0]} [{h[1][:8]}] {h[2]}: {h[3]}\n')
            o.write('\n')


if __name__ == '__main__':
    main(sys.argv[1])
