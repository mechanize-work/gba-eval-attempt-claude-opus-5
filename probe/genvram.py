#!/usr/bin/env python3
"""Generate a VRAM-contention probe.

The PPU reads VRAM while it draws, and a CPU access that collides with one of
those reads is held for a cycle. The probe measures the cost of a single access
at 32 consecutive positions in the scanline (one nop apart, running from IWRAM
so the step really is one cycle), which shows the pattern of the PPU's reads.

usage: genvram.py <mode> <op> [dispcnt_extra] [fixed_delay] [offset]
  op: str | strh | strb | ldr | ldrh | ldrb, optionally suffixed with the
      region: _vr (VRAM, default), _pr (palette), _oam
"""
import sys

mode = int(sys.argv[1], 0)
op = sys.argv[2] if len(sys.argv) > 2 else 'str'
extra = int(sys.argv[3], 0) if len(sys.argv) > 3 else 0
fixed = int(sys.argv[4], 0) if len(sys.argv) > 4 else None
if fixed is not None and fixed < 0:
    fixed = None
offset = int(sys.argv[5], 0) if len(sys.argv) > 5 else 0

region = 'vr'
if '_' in op:
    op, region = op.split('_')
base = {'vr': '#0x06000000', 'pr': '#0x05000000', 'oam': '#0x07000000',
        'iw': '#0x03004000', 'ew': '#0x02000000'}[region]

N = 32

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
    mov     r4, #0x04000000
    orr     r4, r4, #0x100        @ timer 0
    mov     r10, %(base)s
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000     @ results
'''

BLOCK = r'''
    @ ---- measurement %(k)d
    mov     r5, #0x04000000
    orr     r5, r5, #6
2%(k)d: ldrh    r1, [r5]
    cmp     r1, #%(line)d
    bne     2%(k)db
3%(k)d: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     3%(k)db
%(nops)s
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
    %(op)s
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6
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
test_end:
'''

OPS = {
    'str': '    str     r0, [r10]',
    'strh': '    strh    r0, [r10]',
    'strb': '    strb    r0, [r10]',
    'ldr': '    ldr     r0, [r10]',
    'ldrh': '    ldrh    r0, [r10]',
    'ldrb': '    ldrb    r0, [r10]',
}

dispcnt = 0x0400 | mode | extra
src = HDR % dict(dispcnt=dispcnt & 0xFF, dispcnt_hi=dispcnt & 0xFF00, base=base)
for k in range(N):
    d = offset + (k if fixed is None else fixed)
    src += BLOCK % dict(k=k, line=60 + k, nops='\n'.join(['    mov     r0, r0'] * d), op=OPS[op])
src += FOOTER % dict(n=N)
open('/task/probe/vram_cfg.s', 'w').write(src)
