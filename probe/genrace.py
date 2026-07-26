#!/usr/bin/env python3
"""Generate a probe that shows when a sound DMA reads its buffer.

The CPU spins writing an incrementing counter over the whole 16-byte buffer a
sound DMA refills from, so every sample the reference plays says which turn of
that loop was current when the DMA read it. Comparing the audio sample for
sample therefore compares the DMA's read timing against the CPU's writes.

usage: genrace.py [period]
"""
import sys

period = int(sys.argv[1], 0) if len(sys.argv) > 1 else 512
mode = sys.argv[2] if len(sys.argv) > 2 else 'spin'
static = mode == 'static'
restart = mode == 'restart'
reload_val = (0x10000 - period) & 0xFFFF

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
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r12]              @ mode 3, so the frame is a flat colour
%(fill)s
    @ sound on, DirectSound A both sides off timer 0, FIFO A reset
    mov     r0, #0x04000000
    orr     r0, r0, #0x80
    mov     r1, #0x80
    strh    r1, [r0, #4]           @ SOUNDCNT_X
    mov     r1, #0x0B
    mov     r1, r1, lsl #8
    orr     r1, r1, #4
    strh    r1, [r0, #2]           @ SOUNDCNT_H
    @ DMA1: buffer -> FIFO A, repeat, 32-bit, special
    mov     r1, #0x03000000        @ buffer in IWRAM
    orr     r1, r1, #0x100
    mov     r0, #0x04000000
    orr     r0, r0, #0xBC
    str     r1, [r0]
    mov     r2, #0x04000000
    orr     r2, r2, #0xA0
    str     r2, [r0, #4]
    mov     r2, #4
    strh    r2, [r0, #8]
    mov     r2, #%(dmactl)d
    mov     r2, r2, lsl #8         @ enable, repeat, 32-bit, special
    strh    r2, [r0, #10]
    @ timer 0 drives the FIFO
    mov     r0, #0x04000000
    orr     r0, r0, #0x100
    mov     r2, #%(rlo)d
    orr     r2, r2, #%(rhi)d
    strh    r2, [r0]
    mov     r2, #0x80
    strh    r2, [r0, #2]
%(loop)s
'''

SPIN = '''    @ spin writing a counter over the whole buffer
    mov     r3, #0
1:  and     r2, r3, #0xFF
    orr     r2, r2, r2, lsl #8
    orr     r2, r2, r2, lsl #16
    str     r2, [r1]
    str     r2, [r1, #4]
    str     r2, [r1, #8]
    str     r2, [r1, #12]
    add     r3, r3, #1
    b       1b'''

# the buffer holds 0..15 and nothing writes it again, so the output says which
# byte of it is playing when
STATIC = '''1:  b       1b'''

# a 1K ramp, so which byte is playing says where in the stream the DMA is
RFILL = '''    @ buffer = 0,1,2,... over 1K, written before the sound is set up
    mov     r1, #0x03000000
    orr     r1, r1, #0x100
    mov     r2, #0
2:  strb    r2, [r1, r2]
    add     r2, r2, #1
    mov     r3, #0x400
    cmp     r2, r3
    blo     2b'''

# play for a frame and a bit, then stop the DMA, reset the FIFO and start it
# again from the top of the buffer, which is what a game changing tune does
RESTART = '''    mov     r5, #0x04000000
    orr     r5, r5, #6
3:  ldrh    r0, [r5]
    cmp     r0, #100
    bne     3b
4:  ldrh    r0, [r5]
    cmp     r0, #100
    beq     4b
5:  ldrh    r0, [r5]
    cmp     r0, #100
    bne     5b
    mov     r0, #0x04000000
    orr     r0, r0, #0xBC
    mov     r2, #0
    strh    r2, [r0, #10]          @ DMA1 off
    mov     r3, #0x04000000
    orr     r3, r3, #0x80
    mov     r2, #0x0B
    mov     r2, r2, lsl #8
    orr     r2, r2, #4
    strh    r2, [r3, #2]           @ SOUNDCNT_H again, FIFO A reset
    str     r1, [r0]               @ source back to the top of the buffer
    mov     r2, #0x04000000
    orr     r2, r2, #0xA0
    str     r2, [r0, #4]
    mov     r2, #4
    strh    r2, [r0, #8]
    mov     r2, #0xB6
    mov     r2, r2, lsl #8
    strh    r2, [r0, #10]
9:  b       9b'''

FILL = '''    @ buffer = 0,1,2,...,15, written before the sound is set up
    mov     r1, #0x03000000
    orr     r1, r1, #0x100
    mov     r2, #0
2:  strb    r2, [r1, r2]
    add     r2, r2, #1
    cmp     r2, #16
    blo     2b'''

if restart:
    fill, loop, dmactl = RFILL, RESTART, 0xB6
elif static:
    fill, loop, dmactl = FILL, STATIC, 0xB7
else:
    fill, loop, dmactl = '', SPIN, 0xB7
src = TMPL % dict(rlo=reload_val & 0xFF, rhi=reload_val & 0xFF00,
                  fill=fill, loop=loop, dmactl=dmactl)
open('/task/probe/race_cfg.s', 'w').write(src)
