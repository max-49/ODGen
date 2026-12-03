#!/usr/bin/env python3
"""Summarise raw/secbench/seed*/<config>/<class>/<pkg>/<run>/meta.txt into derived/secbench_*.{csv,md}.
Only runs with a meta.txt count; interrupted runs (no meta.txt) are listed separately."""
import os, glob, csv, statistics as st, sys
HERE = os.path.dirname(os.path.abspath(__file__)); RAW = os.path.join(HERE, '..', 'raw', 'secbench'); OUT = os.path.join(HERE, '..', 'derived')
os.makedirs(OUT, exist_ok=True)
def meta(p):
    d = {}
    for l in open(p, errors='ignore'):
        if '=' in l: k, v = l.rstrip('\n').split('=', 1); d[k] = v
    return d
rows = []; interrupted = []
for seeddir in sorted(glob.glob(os.path.join(RAW, 'seed*'))):
    seed = os.path.basename(seeddir)
    for cfg in ('baseline', 'full'):
        for pk in sorted(glob.glob(os.path.join(seeddir, cfg, '*', '*'))):
            cls, pkg = pk.split(os.sep)[-2:]
            for run in sorted(glob.glob(os.path.join(pk, '*'))):
                m = os.path.join(run, 'meta.txt')
                if not os.path.exists(m): interrupted.append((seed, cfg, cls, pkg, os.path.basename(run))); continue
                d = meta(m); rows.append(dict(seed=seed, config=cfg, cls=cls, pkg=pkg, status=d.get('status'), verdict=d.get('verdict'),
                    wall_s=d.get('wall_s'), rss_kb=d.get('peak_rss_kb'), graph=d.get('graph_size'), dec=d.get('await_decisions','').strip(), run=os.path.basename(run)))
with open(os.path.join(OUT, 'secbench_runs.csv'), 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)
# per seed comparison
key = lambda r: (r['seed'], r['cls'], r['pkg'])
by = {}
for r in rows: by.setdefault(key(r), {})[r['config']] = r
lines = ['# SecBench.js: baseline (c5157ee) vs fix (badd818, mode full)', '',
         'One run per package per config per seed; same PYTHONHASHSEED for both configs; ODGen --timeout 60, wall cap 75 s; flags --nodejs -a -q.',
         'All SecBench.js entries are labelled vulnerable by the benchmark (each has an exploit); exploits were not re-executed here.', '']
for seed in sorted({k[0] for k in by}):
    for cls in sorted({k[1] for k in by if k[0] == seed}):
        ks = [k for k in by if k[0] == seed and k[1] == cls and 'baseline' in by[k] and 'full' in by[k]]
        ks = [k for k in ks if by[k]['baseline']['status'] != 'not_downloaded']
        n = len(ks)
        det = {c: sum(by[k][c]['verdict'] == 'DETECTED' for k in ks) for c in ('baseline', 'full')}
        to = {c: sum(by[k][c]['status'] in ('timeout', 'wall_timeout') for k in ks) for c in ('baseline', 'full')}
        er = {c: sum(by[k][c]['status'] not in ('ok', 'timeout', 'wall_timeout') for k in ks) for c in ('baseline', 'full')}
        vchg = [k for k in ks if by[k]['baseline']['verdict'] != by[k]['full']['verdict']]
        schg = [k for k in ks if by[k]['baseline']['status'] != by[k]['full']['status']]
        both_ok = [k for k in ks if by[k]['baseline']['status'] == 'ok' and by[k]['full']['status'] == 'ok']
        gchg = [k for k in both_ok if by[k]['baseline']['graph'] != by[k]['full']['graph']]
        wb = [float(by[k]['baseline']['wall_s']) for k in both_ok]; wf = [float(by[k]['full']['wall_s']) for k in both_ok]
        rb = [int(by[k]['baseline']['rss_kb'] or 0)/1024 for k in both_ok]; rf = [int(by[k]['full']['rss_kb'] or 0)/1024 for k in both_ok]
        dec = [k for k in ks if by[k]['full']['dec']]
        lines += [f'## {seed} · {cls}: {n} packages analysed', '',
                  '| | baseline | fix |', '|---|---|---|',
                  f'| detected (of {n}) | {det["baseline"]} | {det["full"]} |',
                  f'| timeouts (ODGen or wall cap) | {to["baseline"]} | {to["full"]} |',
                  f'| errors / exceptions | {er["baseline"]} | {er["full"]} |',
                  f'| mean wall s (both ok, n={len(both_ok)}) | {st.mean(wb):.2f} | {st.mean(wf):.2f} |' if both_ok else '| mean wall | - | - |',
                  f'| median wall s | {st.median(wb):.2f} | {st.median(wf):.2f} |' if both_ok else '',
                  f'| mean peak RSS MB | {st.mean(rb):.1f} | {st.mean(rf):.1f} |' if both_ok else '', '',
                  f'- verdict differs: {len(vchg)} ' + ', '.join(f'{k[2]} ({by[k]["baseline"]["verdict"]}->{by[k]["full"]["verdict"]})' for k in vchg),
                  f'- status differs: {len(schg)} ' + ', '.join(f'{k[2]} ({by[k]["baseline"]["status"]}->{by[k]["full"]["status"]})' for k in schg),
                  f'- graph size differs (both ok): {len(gchg)} ' + ', '.join(f'{k[2]} ({by[k]["baseline"]["graph"]}->{by[k]["full"]["graph"]})' for k in gchg),
                  f'- AWAIT-SYNC decisions logged (fix): {len(dec)} ' + ', '.join(f'{k[2]} [{by[k]["full"]["dec"]}]' for k in dec), '']
lines += [f'Interrupted runs kept (no meta.txt, redone): {len(interrupted)}', '']
open(os.path.join(OUT, 'secbench_summary.md'), 'w').write('\n'.join(l for l in lines if l is not None))
print('\n'.join(lines))
