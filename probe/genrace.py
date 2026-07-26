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
    mov     r2, #0xB7
    mov     r2, r2, lsl #8         @ enable, repeat, 32-bit, special, fixed src
    strh    r2, [r0, #10]
    @ timer 0 drives the FIFO
    mov     r0, #0x04000000
    orr     r0, r0, #0x100
    mov     r2, #%(rlo)d
    orr     r2, r2, #%(rhi)d
    strh    r2, [r0]
    mov     r2, #0x80
    strh    r2, [r0, #2]
    @ spin writing a counter over the whole buffer
    mov     r3, #0
1:  and     r2, r3, #0xFF
    orr     r2, r2, r2, lsl #8
    orr     r2, r2, r2, lsl #16
    str     r2, [r1]
    str     r2, [r1, #4]
    str     r2, [r1, #8]
    str     r2, [r1, #12]
    add     r3, r3, #1
    b       1b
'''

open('/task/probe/race_cfg.s', 'w').write(
    TMPL % dict(rlo=reload_val & 0xFF, rhi=reload_val & 0xFF00))
