#!/usr/bin/env python3
"""Generate a VRAM-contention probe.

The PPU reads VRAM while it draws, and a CPU access that collides with one of
those reads is held for a cycle. A free-running timer is started at the top of a
scanline and 32 accesses are made one after another, each one nop further along
than the last; every measurement records the timer value it started at and how
long the access took, so the pattern of the PPU's reads can be read off directly.
The code runs from IWRAM so that a nop really is one cycle.

usage: genvram.py <mode> <op> [dispcnt_extra] [line] [offset] [pad]
  pad: nops inserted before every measurement (default cycles through 0..3 so
       the step is coprime with neither 4 nor 32; pass 0 for a step of 19)
  op: str | strh | strb | ldr | ldrh | ldrb, optionally suffixed with the
      region: _vr (BG VRAM, default), _ov (OBJ VRAM), _pr, _oam, _ew, _iw
"""
import sys

mode = int(sys.argv[1], 0)
op = sys.argv[2] if len(sys.argv) > 2 else 'str'
extra = int(sys.argv[3], 0) if len(sys.argv) > 3 else 0
line = int(sys.argv[4], 0) if len(sys.argv) > 4 else 60
offset = int(sys.argv[5], 0) if len(sys.argv) > 5 else 0
pad = int(sys.argv[6], 0) if len(sys.argv) > 6 else None

region = 'vr'
if '_' in op:
    op, region = op.split('_')
BASES = {'vr': 0x06000000, 'pr': 0x05000000, 'oam': 0x07000000,
         'iw': 0x03004000, 'ew': 0x02000000, 'ov': 0x06010000,
         'vr2': 0x06008000, 'vr3': 0x06014000}
b = BASES[region]

N = int(sys.argv[7]) if len(sys.argv) > 7 else 32
bgcnt = int(sys.argv[8], 0) if len(sys.argv) > 8 else 0
nobj = int(sys.argv[9], 0) if len(sys.argv) > 9 else 0

HDR = r'''
.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC
main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    @ copy the test routine into IWRAM
    ldr     r0, =test_start
    ldr     r1, =test_end
    mov     r2, #0x03000000
1:  ldr     r3, [r0], #4
    str     r3, [r2], #4
    cmp     r0, r1
    blo     1b
    mov     r0, #0x03000000
    bx      r0
    .pool

test_start:
    mov     r12, #0x04000000
    mov     r1, #%(dispcnt)d
    orr     r1, r1, #%(dispcnt_hi)d
    strh    r1, [r12]
%(objs)s
    mov     r1, #%(bgcnt_lo)d
    orr     r1, r1, #%(bgcnt_hi)d
    strh    r1, [r12, #8]         @ BG0CNT
    strh    r1, [r12, #10]        @ BG1CNT
    strh    r1, [r12, #12]        @ BG2CNT
    strh    r1, [r12, #14]        @ BG3CNT
    mov     r4, #0x04000000
    orr     r4, r4, #0x100        @ timer 0
    mov     r10, #%(base_hi)d
    orr     r10, r10, #%(base_lo)d
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000     @ results
    @ sync to the top of the scanline, then start a free-running timer
    mov     r5, #0x04000000
    orr     r5, r5, #6
2:  ldrh    r1, [r5]
    cmp     r1, #%(line)d
    bne     2b
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
'''

BLOCK = r'''
%(nops)s
    ldrh    r5, [r4]
    %(op)s
    ldrh    r6, [r4]
    sub     r6, r6, r5
    orr     r5, r5, r6, lsl #16
    str     r5, [r11], #4
%(tail)s
'''

FOOTER = r'''
    @ render: 32 rows of 32 bits, white = 1
    mov     r1, #0x0400
    orr     r1, r1, #3
    strh    r1, [r12]
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r9, #0x06000000
    mov     r8, #0
rloop:
    ldr     r5, [r11], #4
    mov     r7, #0
    mov     r2, #240
    mul     r3, r2, r8
    add     r3, r9, r3, lsl #1
bloop:
    mov     r0, r5, lsr r7
    tst     r0, #1
    mov     r1, #0
    movne   r1, #0x7F00
    orrne   r1, r1, #0xFF
    strh    r1, [r3], #2
    add     r7, r7, #1
    cmp     r7, #32
    blt     bloop
    add     r8, r8, #1
    cmp     r8, #%(n)d
    blt     rloop
9:  b       9b
    .space  %(padbytes)d          @ keeps the copied code a constant size
test_end:
'''

OPS = {
    'str2': '    str     r0, [r10]\n    str     r0, [r10]',
    'str3': '    str     r0, [r10]\n    str     r0, [r10]\n    str     r0, [r10]',
    'strh2': '    strh    r0, [r10]\n    strh    r0, [r10]',
    'ldr2': '    ldr     r0, [r10]\n    ldr     r0, [r10]',
    'strhg1': '    strh    r0, [r10]\n    mov     r0, r0\n    strh    r0, [r10]',
    'strhg2': '    strh    r0, [r10]\n    mov     r0, r0\n    mov     r0, r0\n    strh    r0, [r10]',
    'strhg3': '    strh    r0, [r10]\n    mov     r0, r0\n    mov     r0, r0\n    mov     r0, r0\n    strh    r0, [r10]',
    'strhg4': '    strh    r0, [r10]\n    mov     r0, r0\n    mov     r0, r0\n    mov     r0, r0\n    mov     r0, r0\n    strh    r0, [r10]',
    'strhg5': '    strh    r0, [r10]\n    mov     r0, r0\n    mov     r0, r0\n    mov     r0, r0\n    mov     r0, r0\n    mov     r0, r0\n    strh    r0, [r10]',
    'strh3': '    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]',
    'strh4': '    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]',
    'ldrh2': '    ldrh    r1, [r10]\n    ldrh    r1, [r10]',
    'strh_iw': '    strh    r0, [r10]\n    strh    r0, [sp]\n    strh    r0, [r10]',
    'ldrh_strh': '    ldrh    r1, [r10]\n    strh    r0, [r10]',
    'strh5': '    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]',
    'strh6': '    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]',
    'strh8': '    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]\n    strh    r0, [r10]',
    'strh2d': '    strh    r0, [r10]\n    strh    r0, [r10, #2]',
    'strh2f': '    strh    r0, [r10]\n    strh    r0, [r10, #64]',
    'ldrhstrh': '    ldrh    r1, [r10, #8]\n    strh    r0, [r10]',
    'strhldrh': '    strh    r0, [r10]\n    ldrh    r1, [r10, #8]',
    'stm2': '    stmia   r10, {r0-r1}',
    'stm4': '    stmia   r10, {r0-r3}',
    'stm8': '    stmia   r10, {r0-r7}',
    'ldm4': '    ldmia   r10, {r0-r3}',
    'str': '    str     r0, [r10]',
    'strh': '    strh    r0, [r10]',
    'strb': '    strb    r0, [r10]',
    'ldr': '    ldr     r0, [r10]',
    'ldrh': '    ldrh    r0, [r10]',
    'ldrb': '    ldrb    r0, [r10]',
}

# bit 15 set in the extra means "these are the only layer-enable bits", so a
# single text background can be measured on its own
if extra & 0x8000:
    dispcnt = mode | (extra & 0x7F00)
else:
    dispcnt = 0x0400 | mode | extra
OBJCODE = r'''    @ visible 64x64 objects across the measured line
    mov     r0, #0x07000000
    mov     r2, #0
    mov     r3, #0x200
5:  add     r1, r0, r2, lsl #3
    strh    r3, [r1]               @ hide everything first
    add     r2, r2, #1
    cmp     r2, #128
    blo     5b
    mov     r2, #0
6:  add     r1, r0, r2, lsl #3
    mov     r3, #%(oy)d
    strh    r3, [r1]
    mov     r3, #0xC0
    mov     r3, r3, lsl #8
    orr     r3, r3, r2, lsl #1
    strh    r3, [r1, #2]
    mov     r3, #0
    strh    r3, [r1, #4]
    add     r2, r2, #1
    cmp     r2, #%(nobj)d
    blo     6b
'''

NOP_BUDGET = 1200
total_nops = 0
objs = ('' if nobj == 0 else OBJCODE % dict(nobj=nobj, oy=max(0, line - 32)))
src = HDR % dict(dispcnt=dispcnt & 0xFF, dispcnt_hi=dispcnt & 0xFF00,
                 base_hi=b & 0xFF000000, base_lo=b & 0x00FFFFFF, line=line,
                 bgcnt_lo=bgcnt & 0xFF, bgcnt_hi=bgcnt & 0xFF00, objs=objs)
for k in range(N):
    if pad is None:
        d = k % 4
    elif pad < 0:
        d = k          # growing gaps: sweeps the phase within the tile period
    else:
        d = pad
    d += offset if k == 0 else 0
    total_nops += d
    # every op is padded to the same instruction count after the measurement,
    # so the ROM is the same size whatever is being timed and the scanline sync
    # lands in the same place
    tail = '\n'.join(['    mov     r0, r0'] * max(0, 12 - OPS[op].count('\n') - 1))
    src += BLOCK % dict(nops='\n'.join(['    mov     r0, r0'] * d),
                        op=OPS[op], tail=tail)
# every variant is padded to the same code size, so the copy into IWRAM and the
# scanline sync before it take the same time however the delays are arranged
src += FOOTER % dict(n=N, padbytes=4 * (NOP_BUDGET - total_nops))
open('/task/probe/vram_cfg.s', 'w').write(src)
