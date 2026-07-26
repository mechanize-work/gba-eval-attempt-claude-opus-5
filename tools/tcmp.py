#!/usr/bin/env python3
"""Compare timing2 probe results (oracle vs ours) and report per-instruction slopes."""
import subprocess, sys

names = [l.split()[1] for l in open('/tmp/tnames.txt').read().strip().split('\n')[1:]]


def rd(p, n):
    o = subprocess.run(['python3', '/task/probe/read.py', p, str(n), 'pairs'],
                       capture_output=True, text=True).stdout.strip().split('\n')
    return [int(l.split()[2], 16) for l in o]


a = rd(sys.argv[1], len(names))
b = rd(sys.argv[2], len(names))
vals = {}
for i, n in enumerate(names):
    vals[n] = (a[i], b[i])
seen = set()
bad = 0
for n in names:
    if '.' not in n:
        o, m = vals[n]
        flag = '' if o == m else 'X'
        if o != m:
            bad += 1
        print('%-14s        oracle=%6d mine=%6d %s' % (n, o, m, flag))
        continue
    base, cnt = n.rsplit('.', 1)
    if base in seen:
        continue
    seen.add(base)
    cands = sorted(int(k.rsplit('.', 1)[1]) for k in vals if k.rsplit('.', 1)[0] == base)
    lo, hi = cands[0], cands[-1]
    o8, m8 = vals['%s.%d' % (base, lo)]
    o40, m40 = vals['%s.%d' % (base, hi)]
    so, sm = (o40 - o8) / float(hi - lo), (m40 - m8) / float(hi - lo)
    flag = ''
    if abs(so - sm) > 1e-9:
        flag += 'SLOPE'
        bad += 1
    if (o8 - m8) != 0 and not flag:
        flag += 'OFFSET'
        bad += 1
    print('%-14s slope oracle=%6.3f mine=%6.3f   base oracle=%5d mine=%5d  %s'
          % (base, so, sm, o8, m8, flag))
print('problems:', bad)
