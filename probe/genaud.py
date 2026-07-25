#!/usr/bin/env python3
"""Generate an audio probe with an arbitrary set of sound-register writes.

usage: genaud.py "off=val,off=val,..."
  off  offset from 0x04000060 (so 2 = SOUND1CNT_H, 0x24 = SOUNDCNT_X)
  val  16-bit value, decimal or 0x-prefixed
  "off@f=val" delays the write until frame f (counted from the settle point).

The probe settles for 40 frames, applies the frame-0 writes, then applies any
delayed writes on their frame, and idles. Audio is compared sample-exact.
"""
import sys

spec = sys.argv[1]
delay = int(sys.argv[2]) if len(sys.argv) > 2 else 0
writes = []
for part in spec.split(','):
    if not part:
        continue
    lhs, val = part.split('=')
    if lhs.startswith('nop'):
        fr = 0
        if '@' in lhs:
            fr = int(lhs.split('@')[1])
        writes.append(('nop', fr, int(val, 0)))
        continue
    frame = 0
    if '@' in lhs:
        lhs, f = lhs.split('@')
        frame = int(f)
    writes.append((int(lhs, 0), frame, int(val, 0)))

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
    mov     r12, #0x04000000
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r12]
    @ settle: wait 40 frames
    mov     r5, #0
1:  ldrh    r1, [r12, #6]
    cmp     r1, #161
    bne     1b
2:  ldrh    r1, [r12, #6]
    cmp     r1, #161
    beq     2b
    add     r5, r5, #1
    cmp     r5, #40
    blo     1b
    mov     r4, #0x04000000
    orr     r4, r4, #0x60
    @ optional fine delay: DELAY nop pairs
'''

FOOTER = r'''
99: b       99b
'''


def emit_write(off, val):
    out = []
    out.append('    mov     r1, #%d' % (val & 0xFF))
    if val & 0xFF00:
        out.append('    orr     r1, r1, #%d' % (val & 0xFF00))
    out.append('    strh    r1, [r4, #%d]' % off)
    return out


def wait_frames(n):
    return [
        '    mov     r5, #0',
        '3%d:  ldrh    r1, [r12, #6]' % n,
        '    cmp     r1, #161',
        '    bne     3%db' % n,
        '4%d:  ldrh    r1, [r12, #6]' % n,
        '    cmp     r1, #161',
        '    beq     4%db' % n,
        '    add     r5, r5, #1',
        '    cmp     r5, #%d' % n,
        '    blo     3%db' % n,
    ]


body = ['    mov     r0, r0'] * delay

frames = sorted(set(f for _, f, _ in writes))
prev = 0
for f in frames:
    if f > prev:
        body += wait_frames(f - prev)
        prev = f
    for off, wf, val in writes:
        if wf == f:
            if off == 'nop':
                body += ['    mov     r0, r0'] * val
            else:
                body += emit_write(off, val)

open('/task/probe/aud_cfg.s', 'w').write(HDR + '\n'.join(body) + FOOTER)
