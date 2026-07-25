#!/usr/bin/env python3
"""Generate an OBJ budget probe with an explicit list of filler objects.

Each filler is transparent (tile 0 is blank), so all it does is consume the
per-scanline object cycle budget. A row of 8x8 opaque markers after them shows
how much budget was left, which pins the cost of the exact filler combination.

usage: genobjrand.py <mark_y> <a0,a1[,a2]> <a0,a1> ...
       genobjrand.py <mark_y> --seed <seed> <count> [ymode]
  ymode: 'rand' (default) random y, 'fix' every filler at mark_y
"""
import random
import sys

argv = sys.argv[1:]
mark_y = int(argv[0], 0)
argv = argv[1:]

objs = []
if argv and argv[0] == '--seed':
    seed = int(argv[1])
    count = int(argv[2])
    ymode = argv[3] if len(argv) > 3 else 'rand'
    rnd = random.Random(seed)
    for _ in range(count):
        y = mark_y if ymode == 'fix' else rnd.randrange(256)
        a0 = y | (rnd.randrange(4) << 8) | (rnd.randrange(4) << 10) | (rnd.randrange(3) << 14)
        x = rnd.randrange(512)
        a1 = x | (rnd.randrange(32) << 9) | (rnd.randrange(4) << 14)
        objs.append((a0, a1))
else:
    for a in argv:
        p = [int(v, 0) for v in a.split(',')]
        objs.append((p[0], p[1]))

NMARK = 30

TMPL = r'''
.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC
main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    mov     r12, #0x04000000
    @ obj palette entry 1 = white
    mov     r0, #0x05000000
    orr     r0, r0, #0x200
    mov     r1, #0
    strh    r1, [r0]
    mov     r1, #0x7F00
    orr     r1, r1, #0xFF
    strh    r1, [r0, #2]
    @ clear obj vram, then fill the marker tile (index 256) with colour 1
    mov     r0, #0x06000000
    orr     r0, r0, #0x10000
    mov     r1, #0
    mov     r2, #0
1:  strh    r1, [r0], #2
    add     r2, r2, #2
    mov     r3, #0x8000
    cmp     r2, r3
    blo     1b
    mov     r0, #0x06000000
    orr     r0, r0, #0x10000
    orr     r0, r0, #0x2000        @ tile 256 (4bpp, 32 bytes each)
    mov     r1, #0x1100
    orr     r1, r1, #0x11
    mov     r2, #0
2:  strh    r1, [r0], #2
    add     r2, r2, #2
    cmp     r2, #32
    blo     2b
    @ affine params: identity in every slot
    mov     r0, #0x07000000
    mov     r1, #0x100
    mov     r2, #0
3:  add     r3, r0, r2, lsl #5
    strh    r1, [r3, #6]
    strh    r1, [r3, #30]
    mov     r4, #0
    strh    r4, [r3, #14]
    strh    r4, [r3, #22]
    add     r2, r2, #1
    cmp     r2, #32
    blo     3b
    @ hide every object first
    mov     r2, #0
7:  add     r3, r0, r2, lsl #3
    mov     r4, #0x200
    strh    r4, [r3]
    mov     r4, #0
    strh    r4, [r3, #2]
    strh    r4, [r3, #4]
    add     r2, r2, #1
    cmp     r2, #128
    blo     7b
%(fillers)s
    @ marker sprites: 8x8 opaque, x = 8*k
    mov     r2, #0
6:  add     r5, r2, #%(nfill)d
    add     r3, r0, r5, lsl #3
    mov     r4, #%(marky)d
    strh    r4, [r3]
    mov     r4, r2, lsl #3
    strh    r4, [r3, #2]
    mov     r4, #0x100             @ tile 256
    strh    r4, [r3, #4]
    add     r2, r2, #1
    cmp     r2, #%(nmark)d
    blo     6b
    mov     r1, #0x1000
    orr     r1, r1, #0x40          @ 1D mapping
    strh    r1, [r12]
    mov     r1, #0
    strh    r1, [r12, #0x4C]
99: b       99b
'''


def setobj(i, a0, a1):
    out = ['    add     r3, r0, #%d' % (i * 8)]
    for off, val in ((0, a0), (2, a1)):
        out.append('    mov     r4, #%d' % (val & 0xFF))
        if val & 0xFF00:
            out.append('    orr     r4, r4, #%d' % (val & 0xFF00))
        out.append('    strh    r4, [r3, #%d]' % off)
    return out


fill = []
for i, (a0, a1) in enumerate(objs):
    fill += setobj(i, a0, a1)

src = TMPL % dict(fillers='\n'.join(fill), nfill=len(objs), marky=mark_y & 0xFF, nmark=NMARK)
open('/task/probe/objrand_cfg.s', 'w').write(src)
