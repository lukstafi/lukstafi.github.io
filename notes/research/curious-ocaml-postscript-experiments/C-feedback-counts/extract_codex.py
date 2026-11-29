#!/usr/bin/env python3
"""Extract shell commands and their results from the Codex sessions of the
third edition (3-4 Oct 2026) into the same calls.jsonl format as
extract_claude.py, so that analyze.py can run on them unchanged.

Run:  python3 -I extract_codex.py OUTDIR
Reads ~/.codex/sessions/2026/10/0[3-4]/ rollouts whose cwd is a
curious-ocaml checkout (decompressed with zstdcat into OUTDIR/raw/).

Format notes. Each `custom_tool_call` named `exec` carries a JavaScript
snippet that calls one or more tools (`tools.exec_command({cmd: ...})`,
`tools.write_stdin({session_id: ...})`, `tools.apply_patch(...)`, ...). Its
`custom_tool_call_output` holds one text item per awaited result; a shell
result is a JSON object with `exit_code` (finished) or `session_id`
(still running; later `write_stdin` polls return the rest). Long outputs
are truncated by Codex with a "Warning: truncated output" prefix.
"""
import glob, json, os, re, subprocess, sys, datetime, collections

SESSIONS = ['01a10339-297d-7fc3-b45e-7801b5bc6161', '01a10608-295a-7493-9663-00171dfdb8f4']
INVOKE = re.compile(r'tools\.(exec_command|write_stdin|apply_patch|view_image|web__run|\w+)\(')
CHUNK = re.compile(r'\{"chunk_id":')


def js_string_after(s, key):
    """Decode the JS/JSON string literal that follows `key:` in s."""
    m = re.search(r'\b' + key + r'\s*:\s*"', s)
    if not m:
        return None
    i, out = m.end(), []
    while i < len(s):
        ch = s[i]
        if ch == '\\' and i + 1 < len(s):
            out.append(s[i:i + 2]); i += 2; continue
        if ch == '"':
            break
        out.append(ch); i += 1
    try:
        return json.loads('"' + ''.join(out) + '"')
    except Exception:
        return ''.join(out).replace('\\n', '\n').replace('\\"', '"')


def split_invocations(inp):
    pos = [(m.start(), m.group(1)) for m in INVOKE.finditer(inp)]
    res = []
    for k, (p, name) in enumerate(pos):
        seg = inp[p: pos[k + 1][0] if k + 1 < len(pos) else len(inp)]
        if name == 'exec_command':
            res.append(('exec', js_string_after(seg, 'cmd') or ''))
        elif name == 'write_stdin':
            m = re.search(r'session_id\s*:\s*(\d+)', seg)
            res.append(('poll', int(m.group(1)) if m else None))
        else:
            res.append((name, seg[:200]))
    return res


def parse_chunks(text):
    res = []
    starts = [m.start() for m in CHUNK.finditer(text)]
    for k, s in enumerate(starts):
        seg = text[s: starts[k + 1] if k + 1 < len(starts) else len(text)]
        d = None
        try:
            d = json.loads(seg.strip().rstrip(','))
        except Exception:
            d = {}
            for key in ('exit_code', 'session_id'):
                m = re.search(r'"' + key + r'":(\d+)', seg)
                if m:
                    d[key] = int(m.group(1))
            m = re.search(r'"wall_time_seconds":([\d.e-]+)', seg)
            if m:
                d['wall_time_seconds'] = float(m.group(1))
            o = js_string_after(seg, '"output"'.strip('"'))
            d['output'] = o or seg
        res.append(d)
    return res


def main(outdir):
    raw = os.path.join(outdir, 'raw')
    os.makedirs(raw, exist_ok=True)
    files = []
    for sid in SESSIONS:
        for f in glob.glob(os.path.expanduser('~/.codex/sessions/2026/10/*/rollout-*' + sid + '.jsonl.zst')):
            dst = os.path.join(raw, os.path.basename(f)[:-4])
            if not os.path.exists(dst):
                with open(dst, 'w') as o:
                    subprocess.run(['zstdcat', f], stdout=o, check=True)
            files.append((sid, dst))
    calls = []
    stats = collections.Counter()
    for sid, f in files:
        agent = 'codex-' + sid[:8]
        pending = {}           # call_id -> (timestamp, invocations)
        running = {}           # session_id -> call record
        seq = 0
        tmin = tmax = None
        for line in open(f):
            r = json.loads(line)
            ts = r.get('timestamp')
            if ts:
                tmin = ts if tmin is None or ts < tmin else tmin
                tmax = ts if tmax is None or ts > tmax else tmax
            p = r.get('payload')
            if not isinstance(p, dict):
                continue
            if p.get('type') == 'message' and p.get('role') == 'assistant':
                stats[(agent, 'assistant_messages')] += 1
            if p.get('type') == 'custom_tool_call':
                stats[(agent, 'exec_scripts')] += 1
                inv = split_invocations(p.get('input', ''))
                pending[p['call_id']] = (ts, inv)
                for kind, arg in inv:
                    stats[(agent, 'tool:' + kind)] += 1
            elif p.get('type') == 'function_call':
                stats[(agent, 'tool:fc:' + p.get('name', ''))] += 1
            elif p.get('type') == 'custom_tool_call_output' and p.get('call_id') in pending:
                t0, inv = pending.pop(p['call_id'])
                outs = p.get('output') or []
                if isinstance(outs, str):
                    outs = [{'text': outs}]
                text = '\n'.join(o.get('text', '') for o in outs if isinstance(o, dict))
                chunks = parse_chunks(text)
                shell_inv = [x for x in inv if x[0] in ('exec', 'poll')]
                aligned = len(chunks) == len(shell_inv)
                if not aligned and len(shell_inv) == 1 and not chunks:
                    # plain-text result of a single command: output known, exit code not
                    chunks = [{'output': text.split('Output:\n', 1)[-1]}]
                    stats[(agent, 'single command, plain-text result (no exit code)')] += 1
                elif not aligned:
                    stats[(agent, 'scripts with result count != command count')] += 1
                for (kind, arg), ch in zip(shell_inv, chunks):
                    if kind == 'exec':
                        seq += 1
                        rec = dict(agent=agent, sidechain='main', seq=seq, id=f'{agent}-{seq}', tool='Bash',
                                   input={'command': arg}, t_call=t0, t_result=ts, is_error=None,
                                   output=ch.get('output') or '', wall=ch.get('wall_time_seconds'),
                                   aligned=aligned)
                        calls.append(rec)
                        if 'exit_code' in ch:
                            rec['is_error'] = ch['exit_code'] != 0
                            rec['exit_code'] = ch['exit_code']
                        elif 'session_id' in ch:
                            running[ch['session_id']] = rec
                            rec['background'] = True
                    else:
                        rec = running.get(arg)
                        if rec is None:
                            continue
                        rec['output'] += ch.get('output') or ''
                        rec['t_result'] = ts
                        rec['wall'] = (rec.get('wall') or 0) + (ch.get('wall_time_seconds') or 0)
                        rec['polls'] = rec.get('polls', 0) + 1
                        if 'exit_code' in ch:
                            rec['is_error'] = ch['exit_code'] != 0
                            rec['exit_code'] = ch['exit_code']
                            running.pop(arg, None)
                # apply_patch counts as an edit
                for kind, arg in inv:
                    if kind == 'apply_patch':
                        seq += 1
                        calls.append(dict(agent=agent, sidechain='main', seq=seq, id=f'{agent}-{seq}', tool='Edit',
                                          input={}, t_call=t0, t_result=ts, is_error=None, output=''))
        print(agent, 'span', tmin, '->', tmax)
    for rec in calls:
        if rec.get('exit_code'):
            rec['output'] = f"Exit code {rec['exit_code']}\n" + rec['output']
        if rec['tool'] == 'Bash' and rec.get('is_error') is None:
            stats[(rec['agent'], 'commands with no final exit code')] += 1
        if rec['tool'] == 'Bash' and not rec.get('aligned', True):
            stats[(rec['agent'], 'commands from scripts with misaligned results')] += 1
    with open(os.path.join(outdir, 'calls.jsonl'), 'w') as o:
        for rec in calls:
            o.write(json.dumps(rec) + '\n')
    for k, v in sorted(stats.items()):
        print(k[0], k[1], v)


if __name__ == '__main__':
    main(sys.argv[1])
