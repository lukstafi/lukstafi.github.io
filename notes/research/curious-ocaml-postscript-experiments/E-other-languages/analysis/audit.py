#!/usr/bin/env python3
"""Audit writer/extender transcripts: model used, tool calls, and any path outside the run dir.

Usage: python3 -I audit_transcripts.py <subagents-dir> <map.tsv>
map.tsv lines: agent_id <TAB> label <TAB> run_dir
Prints, per agent: models seen, tool-call count, tool names, the commands it ran
(check.sh invocations counted), and every absolute path in tool inputs that is not
inside run_dir.
"""
import json, os, re, sys
sub, mp = sys.argv[1], sys.argv[2]
for line in open(mp):
    if not line.strip(): continue
    aid, label, rd = line.rstrip('\n').split('\t')
    f = os.path.join(sub, 'agent-%s.jsonl' % aid)
    if not os.path.exists(f):
        print(label, 'NO TRANSCRIPT'); continue
    models, tools, outside, cmds = set(), [], set(), []
    for l in open(f):
        try: e = json.loads(l)
        except ValueError: continue
        msg = e.get('message') or {}
        if msg.get('model'): models.add(msg['model'])
        if e.get('type') == 'assistant' and isinstance(msg.get('content'), list):
            for c in msg['content']:
                if c.get('type') == 'tool_use':
                    tools.append(c['name'])
                    s = json.dumps(c.get('input'))
                    if c['name'] == 'Bash': cmds.append(c['input'].get('command', ''))
                    for p in re.findall(r'(?<![\w.])(/(?:Users|private|tmp|var|etc|opt|home|usr)[^\s"\'`;|&)<>]*)', s):
                        p = p.rstrip('\\n').rstrip(',')
                        if not p.startswith(rd.rstrip('/')) and not p.startswith('/dev/null'):
                            outside.add(p)
                    if c['name'] == 'Bash' and re.search(r'(^|[\s;&|(])(cd\s+\.\.|\.\./|~/|\$HOME)', c['input'].get('command','')):
                        outside.add('RELATIVE-ESCAPE: ' + c['input']['command'][:120])
    from collections import Counter
    print('%s\tmodels=%s\ttools=%d %s\tcheck_calls=%d\toutside=%s' % (label, sorted(models), len(tools), dict(Counter(tools)), sum('check.sh' in c for c in cmds), sorted(outside)))
