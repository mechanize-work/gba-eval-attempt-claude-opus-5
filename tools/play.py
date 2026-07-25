#!/usr/bin/env python3
"""Drive an oracle session and our emulator with the same input script and
compare framebuffers at checkpoints.

Usage: play.py <rom> <script> [--checkpoints n,n,n] [--out dir]

Script lines: "<frame> <keys_hex>" (same as the oracle replay format).
Frame numbers are counts of run-frame calls, matching our emu_run_frame.
"""
import json
import os
import subprocess
import sys

ROOT = '/task'


def run(cmd, binary=False):
    r = subprocess.run(cmd, shell=True, capture_output=True)
    if r.returncode != 0:
        raise RuntimeError('cmd failed: %s\n%s' % (cmd, r.stderr.decode()[:400]))
    return r.stdout if binary else r.stdout.decode()


def parse_script(path):
    ev = []
    for line in open(path):
        line = line.split('#')[0].strip()
        if not line:
            continue
        f, k = line.split()
        ev.append((int(f), int(k, 16) if k.startswith('0x') else int(k)))
    ev.sort()
    return ev


def oracle_capture(rom, events, checkpoints, outdir):
    sid = json.loads(run('oracle session start %s' % rom))['id']
    try:
        cur = 0
        ei = 0
        targets = sorted(set(checkpoints))
        for cp in targets:
            while ei < len(events) and events[ei][0] <= cp:
                f, k = events[ei]
                if f > cur:
                    run('oracle session run-frame %s %d' % (sid, f - cur))
                    cur = f
                run('oracle session set-keys %s 0x%03X' % (sid, k))
                ei += 1
            if cp > cur:
                run('oracle session run-frame %s %d' % (sid, cp - cur))
                cur = cp
            fb = run('oracle session framebuffer %s' % sid, binary=True)
            open(os.path.join(outdir, 'o_%05d.raw' % cp), 'wb').write(fb)
    finally:
        run('oracle session end %s' % sid)


def main():
    rom = sys.argv[1]
    script = sys.argv[2]
    checkpoints = None
    outdir = '/tmp/play'
    i = 3
    while i < len(sys.argv):
        if sys.argv[i] == '--checkpoints':
            checkpoints = [int(x) for x in sys.argv[i + 1].split(',')]
            i += 2
        elif sys.argv[i] == '--out':
            outdir = sys.argv[i + 1]
            i += 2
        else:
            i += 1
    events = parse_script(script)
    if checkpoints is None:
        last = max([f for f, _ in events] + [0]) + 60
        checkpoints = list(range(30, last + 1, 30))
    import shutil
    shutil.rmtree(outdir, ignore_errors=True)
    os.makedirs(outdir, exist_ok=True)

    oracle_capture(rom, events, checkpoints, outdir)

    n = max(checkpoints)
    mine_dir = outdir + '/mine'
    os.makedirs(mine_dir, exist_ok=True)
    run('%s/target/release/harness %s %d --replay %s --dump-frames %s --frame-list %s'
        % (ROOT, rom, n + 1, script, mine_dir,
           ','.join(str(c - 1) for c in checkpoints)))

    total = 0
    for cp in checkpoints:
        o = open(os.path.join(outdir, 'o_%05d.raw' % cp), 'rb').read()
        p = os.path.join(mine_dir, 'frame_%05d.ppm' % (cp - 1))
        data = open(p, 'rb').read()
        idx = data.index(b'255\n') + 4
        m = data[idx:]
        bad = 0
        for j in range(240 * 160):
            if o[j * 4] != m[j * 3] or o[j * 4 + 1] != m[j * 3 + 1] or o[j * 4 + 2] != m[j * 3 + 2]:
                bad += 1
        total += bad
        print('  checkpoint %5d: %6d bad pixels (%.2f%%)' % (cp, bad, 100.0 * bad / 38400))
    print('TOTAL %d' % total)


main()
