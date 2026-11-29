#!/usr/bin/env python3
"""Measurements 2-4 on the extracted tool calls.

Run:  python3 -I analyze.py DATADIR        (DATADIR holds calls.jsonl from an extractor)
Writes DATADIR/runs.json (every check run, with its output excerpt) and
prints the tables in Markdown.
"""
import json, os, sys, re, collections, datetime, statistics
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rules


def ts(s):
    return datetime.datetime.fromisoformat(s.replace('Z', '+00:00')) if s else None


def pct(xs, p):
    xs = sorted(xs)
    if not xs:
        return None
    k = (len(xs) - 1) * p
    lo, hi = int(k), min(int(k) + 1, len(xs) - 1)
    return xs[lo] + (xs[hi] - xs[lo]) * (k - lo)


def fmt(x, unit='s'):
    if x is None:
        return '-'
    if unit == 's':
        return f'{x:.0f}' if x >= 10 else f'{x:.1f}'
    return f'{x:.0f}'


TARGET = re.compile(r'(chapter\d+|projects/[\w-]+|@[\w/.-]+|[\w./-]+\.(exe|bc|cma|ml|opam|md))')


def target_key(cmd, cls):
    keys = set()
    for seg in rules.segments(cmd):
        for name, rx in rules.CLASS_RULES:
            if rx.search(seg):
                if name == cls:
                    seg2 = re.sub(r'--build-dir\s+\S+|2>&1|>\s*\S+', '', seg)
                    t = {m.group(1) for m in TARGET.finditer(seg2.split(None, 2)[-1] if len(seg2.split()) > 2 else '')}
                    keys |= t or {'ALL'}
                break
    return tuple(sorted(keys))


def main(d, label='Claude Code (fourth edition)'):
    calls = [json.loads(l) for l in open(os.path.join(d, 'calls.jsonl'))]
    by_agent = collections.defaultdict(list)
    for c in calls:
        by_agent[c['agent']].append(c)
    runs = []
    notrun = []
    for agent, cs in by_agent.items():
        for i, c in enumerate(cs):
            if c['tool'] not in ('Bash', 'shell', 'exec_command'):
                continue
            cmd = c['input'].get('command', '')
            if isinstance(cmd, list):
                cmd = ' '.join(cmd)
            cl = rules.check_classes(cmd)
            if not cl:
                continue
            prim = rules.primary_class(cl)
            st = rules.status(c)
            if st == 'not-run':
                notrun.append(c['id'])
                continue
            f = st == 'fail'
            lat = None
            if c['t_call'] and c['t_result']:
                lat = (ts(c['t_result']) - ts(c['t_call'])).total_seconds()
            out = c.get('output') or ''
            r = dict(agent=agent, idx=i, id=c['id'], classes=cl, cls=prim, cmd=cmd,
                     target=target_key(cmd, prim), t_call=c['t_call'], t_result=c['t_result'],
                     latency=lat, failed=f, status=st, exit_flag=c.get('is_error'),
                     background='moved to the background' in out,
                     timeout_param=c['input'].get('timeout'),
                     scratch=bool(re.search(r'cd\s+"?(\$S\b|\$SP\b|\$\{?S\}?/|/private/tmp|/tmp/)', cmd)))
            if f:
                fc = rules.first_cause(c)
                r['cause'] = fc[1]
                r['cause_detail'] = fc[2]
                r['via_mdx'] = fc[4] == 'via-mdx' or (isinstance(fc[4], bool) and fc[4])
                r['excerpt'] = fc[3][:700] if isinstance(fc[3], str) else ''
                occ = rules.run_causes(c)
                r['occurrences'] = collections.Counter(o[1] for o in occ)
            r['out_head'] = out[:1500]
            r['out_len'] = len(out)
            runs.append(r)
    # edits to green
    for agent, cs in by_agent.items():
        aruns = [r for r in runs if r['agent'] == agent]
        aruns.sort(key=lambda r: r['idx'])
        for j, r in enumerate(aruns):
            if not r['failed']:
                continue
            for mode in ('class', 'target'):
                nxt = None
                for r2 in aruns[j + 1:]:
                    if r2['cls'] != r['cls'] or r2['failed']:
                        continue
                    if mode == 'target' and r2['target'] != r['target']:
                        continue
                    nxt = r2
                    break
                if nxt is None:
                    r['green_' + mode] = None
                    continue
                edits = sum(1 for c in cs[r['idx'] + 1: nxt['idx']] if rules.is_edit(c))
                # the green command itself may carry an edit (sed -i ...; dune runtest)
                if rules.is_edit(cs[nxt['idx']]):
                    edits += 1
                el = (ts(nxt['t_result']) - ts(r['t_result'])).total_seconds() if nxt['t_result'] and r['t_result'] else None
                fails_between = sum(1 for r3 in aruns[j + 1:] if r3['idx'] < nxt['idx'] and r3['failed'] and r3['cls'] == r['cls'])
                r['green_' + mode] = dict(edits=edits, elapsed=el, runs_between=nxt['idx'] - r['idx'],
                                          fails_between=fails_between)
            # episode start: previous same-class run of this agent did not fail
            prev = [r2 for r2 in aruns[:j] if r2['cls'] == r['cls']]
            r['episode_start'] = not prev or not prev[-1]['failed']
    json.dump(runs, open(os.path.join(d, 'runs.json'), 'w'), indent=0, default=list)
    print(f'(check commands refused before running, excluded: {len(notrun)})')
    report(runs, label)
    return runs


def report(runs, label):
    P = print
    P(f'\n### {label}: check runs by class (primary class of each shell call)\n')
    P('| class | runs (main / sub) | failed (main / sub) | fail % | latency median s | p90 s | max s |')
    P('|---|---|---|---|---|---|---|')
    classes = rules.PRIORITY
    tot = collections.Counter()
    for k in classes:
        rs = [r for r in runs if r['cls'] == k]
        if not rs:
            continue
        m = [r for r in rs if r['agent'] == 'main']
        s = [r for r in rs if r['agent'] != 'main']
        fm = sum(r['failed'] for r in m); fs = sum(r['failed'] for r in s)
        lats = [r['latency'] for r in rs if r['latency'] is not None]
        P(f'| {k} | {len(rs)} ({len(m)} / {len(s)}) | {fm + fs} ({fm} / {fs}) | {100*(fm+fs)/len(rs):.0f} | '
          f'{fmt(pct(lats,.5))} | {fmt(pct(lats,.9))} | {fmt(max(lats) if lats else None)} |')
        tot['n'] += len(rs); tot['f'] += fm + fs
    P(f'| all | {tot["n"]} | {tot["f"]} | {100*tot["f"]/max(1,tot["n"]):.0f} | | | |')
    # latency split pass / fail
    P('\nLatency by outcome (s): ')
    for k in classes:
        rs = [r for r in runs if r['cls'] == k and r['latency'] is not None]
        if not rs:
            continue
        ok = [r['latency'] for r in rs if not r['failed']]
        bad = [r['latency'] for r in rs if r['failed']]
        P(f'- {k}: pass median {fmt(pct(ok,.5))} / p90 {fmt(pct(ok,.9))} (n={len(ok)}); '
          f'fail median {fmt(pct(bad,.5))} / p90 {fmt(pct(bad,.9))} (n={len(bad)})')
    bg = [r for r in runs if r['background']]
    P(f'\nRuns moved to the background (latency then measures only until the move): {len(bg)}')
    sc = [r for r in runs if r['scratch']]
    P(f"Runs in a scratch directory (the command cds into /tmp or the scratchpad: experiments outside the book): {len(sc)}, of which failed {sum(r['failed'] for r in sc)}")
    multi = sum(1 for r in runs if len(r['classes']) > 1)
    P(f'Shell calls that run more than one class of check: {multi} of {len(runs)}')
    P(f"Runs with nonzero exit but no check error in the output (counted as passing; exit code from a later command): {sum(1 for r in runs if r['status'] == 'pass?')}")
    flag_only = sum(1 for r in runs if r['failed'] and r['exit_flag'])
    text_only = sum(1 for r in runs if r['failed'] and not r['exit_flag'])
    P(f'Failed runs with nonzero exit flag: {flag_only}; detected from output text only (exit code masked by a pipe or a later command): {text_only}')

    fails = [r for r in runs if r['failed']]
    P(f'\n### {label}: failed runs by first cause\n')
    P('| first cause | all | % | main | sub | of which via MDX |')
    P('|---|---|---|---|---|---|')
    cc = collections.Counter(r['cause'] for r in fails)
    for k, v in sorted(cc.items(), key=lambda x: -x[1]):
        m = sum(1 for r in fails if r['cause'] == k and r['agent'] == 'main')
        vm = sum(1 for r in fails if r['cause'] == k and r.get('via_mdx'))
        P(f'| {k} | {v} | {100*v/len(fails):.0f} | {m} | {v-m} | {vm} |')
    P(f'| total | {len(fails)} | 100 | {sum(1 for r in fails if r["agent"]=="main")} | {sum(1 for r in fails if r["agent"]!="main")} | |')
    # top classes
    top = collections.Counter(rules.top_class(r['cause']) for r in fails)
    P('\nGrouped: ' + ', '.join(f'{k} {v} ({100*v/len(fails):.0f}%)' for k, v in top.most_common()))
    det = collections.Counter((r['cause'], r['cause_detail']) for r in fails if r['cause'] in ('compile:warning-as-error', 'compile:unbound', 'compile:other-type', 'build/env', 'mdx-mismatch', 'unclassified', 'book-structure', 'shell/env'))
    P('\nDetails: ' + '; '.join(f'{k[0]} [{k[1]}] {v}' for k, v in sorted(det.items())))
    P('\nFirst cause by command class:')
    for k in classes:
        c2 = collections.Counter(r['cause'] for r in fails if r['cls'] == k)
        if c2:
            P(f'- {k}: ' + ', '.join(f'{a} {b}' for a, b in c2.most_common()))
    occ = collections.Counter()
    for r in fails:
        for k, v in r['occurrences'].items():
            occ[k] += v
    P('\nAll error occurrences in failed runs (a run can print many): ' +
      ', '.join(f'{k} {v}' for k, v in occ.most_common()))

    P(f'\n### {label}: edits to the next passing run\n')
    for mode, desc in (('target', 'same class and same targets'), ('class', 'same class, any target')):
        P(f'\nNext passing run of {desc}:\n')
        P('| first cause | failed runs | reached green | edits median | p90 | max | elapsed median s | p90 s |')
        P('|---|---|---|---|---|---|---|---|')
        groups = collections.defaultdict(list)
        for r in fails:
            groups[rules.top_class(r['cause'])].append(r)
        groups['ALL'] = fails
        for k, rs in sorted(groups.items(), key=lambda x: (x[0] == 'ALL', -len(x[1]))):
            g = [r['green_' + mode] for r in rs if r.get('green_' + mode)]
            e = [x['edits'] for x in g]
            el = [x['elapsed'] for x in g if x['elapsed'] is not None]
            P(f'| {k} | {len(rs)} | {len(g)} | {fmt(pct(e,.5),"n")} | {fmt(pct(e,.9),"n")} | {max(e) if e else "-"} | '
              f'{fmt(pct(el,.5))} | {fmt(pct(el,.9))} |')
        ep = [r for r in fails if r.get('episode_start')]
        g = [r['green_' + mode] for r in ep if r.get('green_' + mode)]
        e = [x['edits'] for x in g]
        el = [x['elapsed'] for x in g if x['elapsed'] is not None]
        P(f'\nCounting only the first failure of each streak (episodes): {len(ep)} episodes, {len(g)} reach green; '
          f'edits median {fmt(pct(e,.5),"n")}, p90 {fmt(pct(e,.9),"n")}; elapsed median {fmt(pct(el,.5))} s, p90 {fmt(pct(el,.9))} s; '
          f'zero-edit recoveries {sum(1 for x in e if x == 0)}')
        dist = collections.Counter(min(x['edits'], 6) for x in [r['green_' + mode] for r in fails if r.get('green_' + mode)])
        P('Distribution of edits per failed run (6 = 6 or more): ' + ', '.join(f'{k}: {v}' for k, v in sorted(dist.items())))


if __name__ == '__main__':
    main(sys.argv[1], *(sys.argv[2:3]))
