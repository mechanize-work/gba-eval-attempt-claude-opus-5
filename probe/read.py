#!/usr/bin/env python3
"""Decode probe results from a PPM frame dump (32 bits per row, white=1)."""
import sys

def read_ppm(p):
    data = open(p, 'rb').read()
    idx = 0
    fields = []
    while len(fields) < 4:
        while data[idx:idx+1].isspace(): idx += 1
        if data[idx:idx+1] == b'#':
            while data[idx:idx+1] != b'\n': idx += 1
            continue
        start = idx
        while not data[idx:idx+1].isspace(): idx += 1
        fields.append(data[start:idx])
    idx += 1
    return data[idx:]

def decode(path, rows=32):
    px = read_ppm(path)
    out = []
    for y in range(rows):
        v = 0
        for b in range(32):
            k = (y*240+b)*3
            if px[k] > 128:
                v |= 1 << b
        out.append(v)
    return out

if __name__ == '__main__':
    vals = decode(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 24)
    for i, v in enumerate(vals):
        print('t%-3d %10d  0x%08X' % (i, v, v))
