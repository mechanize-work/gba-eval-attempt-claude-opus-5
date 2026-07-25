#!/usr/bin/env python3
"""Compare two WAV files (oracle vs ours)."""
import array
import sys
import wave


def load(p):
    w = wave.open(p)
    n = w.getnframes()
    d = w.readframes(n)
    a = array.array('h')
    a.frombytes(d)
    return a, w.getframerate(), w.getnchannels()


def main():
    a, ra, ca = load(sys.argv[1])
    b, rb, cb = load(sys.argv[2])
    print('oracle: %d pairs @%d  mine: %d pairs @%d' % (len(a) // 2, ra, len(b) // 2, rb))
    n = min(len(a), len(b))
    if n == 0:
        return
    import numpy as np
    A = np.array(a[:n], dtype=np.float64)
    B = np.array(b[:n], dtype=np.float64)
    diff = A - B
    exact = int(np.sum(A == B))
    print('exact matching samples: %d / %d (%.2f%%)' % (exact, n, 100.0 * exact / n))
    print('rms(oracle)=%.1f rms(mine)=%.1f rms(diff)=%.1f' %
          (np.sqrt(np.mean(A * A)), np.sqrt(np.mean(B * B)), np.sqrt(np.mean(diff * diff))))
    print('max|oracle|=%d max|mine|=%d max|diff|=%d' %
          (np.max(np.abs(A)), np.max(np.abs(B)), np.max(np.abs(diff))))
    # correlation at various lags
    if np.std(A) > 0 and np.std(B) > 0:
        best = None
        for lag in range(-8, 9):
            if lag >= 0:
                x, y = A[lag:], B[:n - lag] if lag else B
            else:
                x, y = A[:n + lag], B[-lag:]
            m = min(len(x), len(y))
            if m < 100:
                continue
            c = np.corrcoef(x[:m], y[:m])[0, 1]
            if best is None or c > best[1]:
                best = (lag, c)
        print('best correlation %.4f at lag %d' % (best[1], best[0]))
    # first divergence
    idx = np.nonzero(A != B)[0]
    if len(idx):
        i = idx[0]
        print('first difference at sample %d (pair %d): oracle=%d mine=%d' % (i, i // 2, A[i], B[i]))
        j = idx[0]
        print('  context oracle:', [int(v) for v in A[j:j + 12]])
        print('  context mine  :', [int(v) for v in B[j:j + 12]])
    else:
        print('IDENTICAL')


main()
