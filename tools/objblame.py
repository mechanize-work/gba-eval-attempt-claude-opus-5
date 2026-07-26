#!/usr/bin/env python3
"""Rank objects by how much of a sweep's mismatch they account for.

Renders pp_<feature> once per object with that object hidden; the drop in
differing pixels is that object's share of the blame.

usage: objblame.py [feature] [frames]
"""
import os
import subprocess
import sys

sys.path.insert(0, '/task/probe')
sys.path.insert(0, '/task/tools')
import genppu                                            # noqa: E402
from cmp import read_ppm                                 # noqa: E402

FEATURE = sys.argv[1] if len(sys.argv) > 1 else 'objmos'
FRAMES = int(sys.argv[2]) if len(sys.argv) > 2 else 6
TMP = '/task/.work/tmp/blame%d' % os.getpid()


def run(hide):
    cfg = dict(genppu.FEATURES[FEATURE])
    cfg['nobj'] = 128
    cfg['setoam'] = [(i * 8, 0x200) for i in hide]
    genppu.gen('blameobj', cfg)
    for d in ('o', 'm'):
        subprocess.run(['rm', '-rf', '%s/%s' % (TMP, d)])
        os.makedirs('%s/%s' % (TMP, d), exist_ok=True)
    subprocess.run(['cp', '/task/probe/pp_blameobj.gba', TMP + '/r.gba'])
    subprocess.run(['oracle', 'run', TMP + '/r.gba', str(FRAMES), '--dump-frames', TMP + '/o'],
                   capture_output=True)
    subprocess.run(['/task/target/release/harness', TMP + '/r.gba', str(FRAMES),
                    '--dump-frames', TMP + '/m'], capture_output=True)
    bad = 0
    for f in range(FRAMES):
        a = read_ppm('%s/o/frame_%05d.ppm' % (TMP, f))
        b = read_ppm('%s/m/frame_%05d.ppm' % (TMP, f))
        bad += sum(1 for i in range(0, len(a), 3) if a[i:i + 3] != b[i:i + 3])
    return bad


os.makedirs(TMP, exist_ok=True)
base = run([])
print('all objects: %d differing pixels' % base)
scores = []
for i in range(128):
    n = run([i])
    if base - n != 0:
        scores.append((base - n, i))
        print('  hiding obj %3d: %6d (%+d)' % (i, n, n - base), flush=True)
scores.sort(reverse=True)
print('biggest contributors:', scores[:10])
subprocess.run(['rm', '-rf', TMP])
