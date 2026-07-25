#!/usr/bin/env python3
"""Shrink an OBJ mismatch down to a minimal set of objects.

Renders the pp_<feature> probe with only a subset of the 128 objects enabled and
uses delta debugging to find a minimal subset that still differs from the oracle.

usage: objddmin.py [feature] [frames]
"""
import os
import subprocess
import sys

sys.path.insert(0, '/task/probe')
sys.path.insert(0, '/task/tools')
import genppu                                            # noqa: E402
from cmp import read_ppm                                 # noqa: E402

FEATURE = sys.argv[1] if len(sys.argv) > 1 else 'objsafe'
FRAMES = int(sys.argv[2]) if len(sys.argv) > 2 else 4
TMP = '/task/.work/tmp/dd%d' % os.getpid()
cache = {}


def run(keep):
    key = tuple(sorted(keep))
    if key in cache:
        return cache[key]
    cfg = dict(genppu.FEATURES[FEATURE])
    cfg['nobj'] = 128
    cfg['setoam'] = [(i * 8, 0x200) for i in range(128) if i not in keep]
    genppu.gen('ddobj', cfg)
    for d in ('o', 'm'):
        subprocess.run(['rm', '-rf', '%s/%s' % (TMP, d)])
        os.makedirs('%s/%s' % (TMP, d), exist_ok=True)
    subprocess.run(['cp', '/task/probe/pp_ddobj.gba', TMP + '/r.gba'])
    subprocess.run(['oracle', 'run', TMP + '/r.gba', str(FRAMES), '--dump-frames', TMP + '/o'],
                   capture_output=True)
    subprocess.run(['/task/target/release/harness', TMP + '/r.gba', str(FRAMES),
                    '--dump-frames', TMP + '/m'], capture_output=True)
    bad = 0
    for f in range(FRAMES):
        a = read_ppm('%s/o/frame_%05d.ppm' % (TMP, f))
        b = read_ppm('%s/m/frame_%05d.ppm' % (TMP, f))
        bad += sum(1 for i in range(0, len(a), 3) if a[i:i + 3] != b[i:i + 3])
    cache[key] = bad
    return bad


def ddmin(keep):
    n = 2
    while len(keep) >= 2:
        chunks = [keep[i::n] for i in range(n)]
        shrunk = False
        for i in range(n):
            rest = [o for j, c in enumerate(chunks) if j != i for o in c]
            if rest and run(rest):
                keep = rest
                n = max(n - 1, 2)
                shrunk = True
                break
        if not shrunk:
            if n >= len(keep):
                break
            n = min(n * 2, len(keep))
    return keep


os.makedirs(TMP, exist_ok=True)
full = list(range(128))
base = run(full)
print('all 128 objects: %d mismatched pixels' % base)
if base:
    m = ddmin(full)
    print('minimal set: %s -> %d mismatched pixels' % (m, run(m)))
subprocess.run(['rm', '-rf', TMP])
