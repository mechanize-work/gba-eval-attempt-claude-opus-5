#!/usr/bin/env python3
"""Compare PPM frame dumps between oracle output and our emulator."""
import sys, os, glob

def read_ppm(p):
    with open(p,'rb') as f:
        data = f.read()
    # header: P6\n240 160\n255\n
    idx = 0
    fields = []
    while len(fields) < 4:
        # skip whitespace/comments
        while data[idx:idx+1].isspace(): idx += 1
        if data[idx:idx+1] == b'#':
            while data[idx:idx+1] != b'\n': idx += 1
            continue
        start = idx
        while not data[idx:idx+1].isspace(): idx += 1
        fields.append(data[start:idx])
    idx += 1
    return data[idx:]

def main():
    a_dir, b_dir = sys.argv[1], sys.argv[2]
    afs = sorted(glob.glob(os.path.join(a_dir, '*.ppm')))
    total_bad = 0
    n = 0
    worst = []
    for af in afs:
        base = os.path.basename(af)
        # oracle names may differ; match by number
        num = ''.join(c for c in base if c.isdigit())
        cands = glob.glob(os.path.join(b_dir, '*%s*.ppm' % num))
        cands = [c for c in cands if ''.join(ch for ch in os.path.basename(c) if ch.isdigit()) == num]
        if not cands: continue
        bf = cands[0]
        A = read_ppm(af); B = read_ppm(bf)
        if len(A) != len(B):
            print(base, 'size mismatch', len(A), len(B)); continue
        bad = sum(1 for i in range(0, len(A), 3) if A[i:i+3] != B[i:i+3])
        n += 1
        total_bad += bad
        worst.append((bad, base))
    worst.sort(reverse=True)
    print('frames compared:', n)
    print('total mismatched pixels:', total_bad, 'avg per frame: %.1f' % (total_bad/max(n,1)))
    for bad, name in worst[:12]:
        print('  %8d  %s  (%.2f%%)' % (bad, name, 100.0*bad/38400))

if __name__ == "__main__":
    main()
