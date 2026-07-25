#!/usr/bin/env python3
"""Generate an OBJ probe with fully-specified objects over patterned OBJ VRAM.

OBJ VRAM is filled with a pattern that never contains index 0, so every sprite
pixel is opaque and the colour that ends up on screen identifies both the object
and the texel it came from. The palette is a ramp, so index i has colour
(i & 31, (i >> 5) | 24, i >> 3) -- distinct for all 256 entries.

usage: genobj2.py <dispcnt_extra> <a0,a1,a2> <a0,a1,a2> ...
  dispcnt_extra is OR-ed into DISPCNT (0x1000 | 0x40 1D mapping is always set)
  aff=<idx>,<pa>,<pb>,<pc>,<pd> overrides one affine slot (default identity)
  mos=<value> sets MOSAIC (default 0)
  bld=<bldcnt>,<bldalpha>,<bldy> sets the blend registers (default 0)
  bd=<colour> sets the backdrop (default black)
  win=<winin>,<winout> sets the window control registers (default 0)
  winh=<win0h>,<win1h> and winv=<win0v>,<win1v> set the window edges
  pat=1 fills object VRAM with byte = offset & 0xFF instead, so every fourth
        256-colour tile starts with a transparent texel
"""
import sys

argv = sys.argv[1:]
disp_extra = int(argv[0], 0)
# a negative value selects 2D character mapping (DISPCNT bit 6 clear)
one_d = disp_extra >= 0
disp_extra = abs(disp_extra)
objs = []
affs = []
mosaic = 0
pattern = 0
bld = (0, 0, 0)
win = (0, 0)
winh = (0, 0)
winv = (0, 0)
backdrop = 0
for a in argv[1:]:
    if a.startswith('bld='):
        v = [int(x, 0) for x in a[4:].split(',')]
        bld = tuple(v + [0] * (3 - len(v)))
        continue
    if a.startswith('winh='):
        v = [int(x, 0) for x in a[5:].split(',')]
        winh = tuple(v + [0] * (2 - len(v)))
        continue
    if a.startswith('winv='):
        v = [int(x, 0) for x in a[5:].split(',')]
        winv = tuple(v + [0] * (2 - len(v)))
        continue
    if a.startswith('win='):
        v = [int(x, 0) for x in a[4:].split(',')]
        win = tuple(v + [0] * (2 - len(v)))
        continue
    if a.startswith('bd='):
        backdrop = int(a[3:], 0)
        continue
    if a.startswith('pat='):
        pattern = int(a[4:], 0)
        continue
    if a.startswith('mos='):
        mosaic = int(a[4:], 0)
        continue
    if a.startswith('aff='):
        affs.append([int(v, 0) for v in a[4:].split(',')])
    else:
        objs.append(tuple(int(v, 0) for v in a.split(',')))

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
    @ obj palette: entry i = (i & 31) | ((i >> 5) | 24) << 5 | (i >> 3) << 10
    mov     r0, #0x05000000
    orr     r0, r0, #0x200
    mov     r2, #0
1:  and     r4, r2, #31
    mov     r5, r2, lsr #5
    orr     r5, r5, #24
    orr     r4, r4, r5, lsl #5
    mov     r5, r2, lsr #3
    orr     r4, r4, r5, lsl #10
    strh    r4, [r0], #2
    add     r2, r2, #1
    cmp     r2, #256
    blo     1b
    @ bg palette entry 0 (backdrop)
    mov     r0, #0x05000000
    mov     r4, #%(bdlo)d
    orr     r4, r4, #%(bdhi)d
    strh    r4, [r0]
    @ obj vram: byte at offset k = (k mod 251) + 1, written as halfwords
    mov     r0, #0x06000000
    orr     r0, r0, #0x10000
    mov     r2, #0                 @ k
    mov     r3, #0                 @ k mod 251
%(patsel)s
2:  mov     r4, r3
    add     r4, r4, #1
    add     r5, r3, #1
    cmp     r5, #251
    movhs   r5, #0
    add     r6, r5, #1
    orr     r4, r4, r6, lsl #8
    strh    r4, [r0], #2
    add     r5, r5, #1
    cmp     r5, #251
    movhs   r5, #0
    mov     r3, r5
    add     r2, r2, #2
    mov     r6, #0x8000
    cmp     r2, r6
    blo     2b
    b       3f
20: mov     r4, r2
    and     r4, r4, #0xFF
    add     r5, r2, #1
    and     r5, r5, #0xFF
    orr     r4, r4, r5, lsl #8
    strh    r4, [r0], #2
    add     r2, r2, #2
    mov     r6, #0x8000
    cmp     r2, r6
    blo     20b
3:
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
    @ hide every object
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
%(affs)s
%(objs)s
    mov     r1, #0x1000
    orr     r1, r1, #%(mapping)d
    orr     r1, r1, #%(dlo)d
    orr     r1, r1, #%(dhi)d
    strh    r1, [r12]
    mov     r1, #%(moslo)d
    orr     r1, r1, #%(moshi)d
    strh    r1, [r12, #0x4C]       @ MOSAIC
    mov     r1, #%(bcl)d
    orr     r1, r1, #%(bch)d
    strh    r1, [r12, #0x50]       @ BLDCNT
    mov     r1, #%(bal)d
    orr     r1, r1, #%(bah)d
    strh    r1, [r12, #0x52]       @ BLDALPHA
    mov     r1, #%(bys)d
    strh    r1, [r12, #0x54]       @ BLDY
    mov     r1, #%(wil)d
    orr     r1, r1, #%(wih)d
    strh    r1, [r12, #0x48]       @ WININ
    mov     r1, #%(wol)d
    orr     r1, r1, #%(woh)d
    strh    r1, [r12, #0x4A]       @ WINOUT
    mov     r1, #%(w0hl)d
    orr     r1, r1, #%(w0hh)d
    strh    r1, [r12, #0x40]       @ WIN0H
    mov     r1, #%(w1hl)d
    orr     r1, r1, #%(w1hh)d
    strh    r1, [r12, #0x42]       @ WIN1H
    mov     r1, #%(w0vl)d
    orr     r1, r1, #%(w0vh)d
    strh    r1, [r12, #0x44]       @ WIN0V
    mov     r1, #%(w1vl)d
    orr     r1, r1, #%(w1vh)d
    strh    r1, [r12, #0x46]       @ WIN1V
99: b       99b
'''


def setobj(i, a0, a1, a2):
    out = ['    add     r3, r0, #%d' % (i * 8)]
    for off, val in ((0, a0), (2, a1), (4, a2)):
        out.append('    mov     r4, #%d' % (val & 0xFF))
        if val & 0xFF00:
            out.append('    orr     r4, r4, #%d' % (val & 0xFF00))
        out.append('    strh    r4, [r3, #%d]' % off)
    return out


acode = []
for idx, pa, pb, pc, pd in affs:
    acode.append('    add     r3, r0, #%d' % (idx * 32))
    for off, val in ((6, pa), (14, pb), (22, pc), (30, pd)):
        v = val & 0xFFFF
        acode.append('    mov     r4, #%d' % (v & 0xFF))
        if v & 0xFF00:
            acode.append('    orr     r4, r4, #%d' % (v & 0xFF00))
        acode.append('    strh    r4, [r3, #%d]' % off)

code = []
for i, o in enumerate(objs):
    a2 = o[2] if len(o) > 2 else 0
    code += setobj(i, o[0], o[1], a2)

src = TMPL % dict(w0hl=winh[0] & 0xFF, w0hh=winh[0] & 0xFF00, w1hl=winh[1] & 0xFF, w1hh=winh[1] & 0xFF00, w0vl=winv[0] & 0xFF, w0vh=winv[0] & 0xFF00, w1vl=winv[1] & 0xFF, w1vh=winv[1] & 0xFF00, wil=win[0] & 0xFF, wih=win[0] & 0xFF00, wol=win[1] & 0xFF, woh=win[1] & 0xFF00, bdlo=backdrop & 0xFF, bdhi=backdrop & 0xFF00, bcl=bld[0] & 0xFF, bch=bld[0] & 0xFF00, bal=bld[1] & 0xFF, bah=bld[1] & 0xFF00, bys=bld[2] & 0xFF, patsel='    b       20f' if pattern else '',moslo=mosaic & 0xFF, moshi=mosaic & 0xFF00, mapping=0x40 if one_d else 0,objs='\n'.join(code), affs='\n'.join(acode), dlo=disp_extra & 0xFF, dhi=disp_extra & 0xFF00)
open('/task/probe/obj2_cfg.s', 'w').write(src)
