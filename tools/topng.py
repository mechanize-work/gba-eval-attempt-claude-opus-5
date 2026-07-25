#!/usr/bin/env python3
"""Convert a PPM (or raw RGBA framebuffer) to PNG with no external deps."""
import struct
import sys
import zlib


def read_ppm(p):
    data = open(p, 'rb').read()
    idx = 0
    fields = []
    while len(fields) < 4:
        while data[idx:idx + 1].isspace():
            idx += 1
        if data[idx:idx + 1] == b'#':
            while data[idx:idx + 1] != b'\n':
                idx += 1
            continue
        start = idx
        while not data[idx:idx + 1].isspace():
            idx += 1
        fields.append(data[start:idx])
    idx += 1
    w, h = int(fields[1]), int(fields[2])
    return w, h, data[idx:]


def load(path):
    if path.endswith('.raw'):
        d = open(path, 'rb').read()
        w, h = 240, 160
        rgb = bytearray()
        for i in range(w * h):
            rgb += d[i * 4:i * 4 + 3]
        return w, h, bytes(rgb)
    return read_ppm(path)


def write_png(path, w, h, rgb, scale=2):
    if scale > 1:
        out = bytearray()
        for y in range(h):
            row = bytearray()
            for x in range(w):
                px = rgb[(y * w + x) * 3:(y * w + x) * 3 + 3]
                row += px * scale
            for _ in range(scale):
                out += row
        rgb = bytes(out)
        w *= scale
        h *= scale
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        raw += rgb[y * w * 3:(y + 1) * w * 3]
    comp = zlib.compress(bytes(raw), 6)

    def chunk(typ, data):
        c = struct.pack('>I', len(data)) + typ + data
        return c + struct.pack('>I', zlib.crc32(typ + data) & 0xFFFFFFFF)

    png = b'\x89PNG\r\n\x1a\n'
    png += chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0))
    png += chunk(b'IDAT', comp)
    png += chunk(b'IEND', b'')
    open(path, 'wb').write(png)


if __name__ == '__main__':
    ins = sys.argv[1:-1]
    outp = sys.argv[-1]
    if len(ins) == 1:
        w, h, rgb = load(ins[0])
        write_png(outp, w, h, rgb)
    else:
        # side by side
        imgs = [load(p) for p in ins]
        w, h = imgs[0][0], imgs[0][1]
        gap = 8
        tw = w * len(imgs) + gap * (len(imgs) - 1)
        out = bytearray(b'\x40' * (tw * h * 3))
        for i, (iw, ih, rgb) in enumerate(imgs):
            x0 = i * (w + gap)
            for y in range(h):
                s = y * iw * 3
                d = (y * tw + x0) * 3
                out[d:d + w * 3] = rgb[s:s + w * 3]
        write_png(outp, tw, h, bytes(out))
