#!/usr/bin/env python3
"""Generate a probe that timestamps sound-DMA refills.

A sound DMA raises an interrupt after each 4-word refill, and a refill is
requested by a FIFO pop, so timing the interrupts with a free-running timer
shows exactly where the reference thinks the pops are.

usage: genfifo.py <period> [count]
"""
import sys

period = int(sys.argv[1], 0)
count = int(sys.argv[2]) if len(sys.argv) > 2 else 32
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
    strh    r1, [r12]              @ DISPCNT: mode 3
    @ interrupt handler pointer
    ldr     r0, =handler
    mov     r1, #0x03000000
    orr     r1, r1, #0x7F00
    orr     r1, r1, #0xFC
    str     r0, [r1]
    @ results pointer and counter live in registers the handler owns
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r10, #0
    @ sample buffer at 0x02001000: 0
    mov     r0, #0x02000000
    orr     r0, r0, #0x1000
    mov     r1, #0
    mov     r2, #0
1:  str     r1, [r0], #4
    add     r2, r2, #4
    mov     r3, #0x1000
    cmp     r2, r3
    blo     1b
    @ sound on, DirectSound A on timer 0, full volume
    mov     r0, #0x04000000
    orr     r0, r0, #0x80
    mov     r1, #0x80
    strh    r1, [r0, #4]           @ SOUNDCNT_X
    mov     r1, #0x0B
    mov     r1, r1, lsl #8
    orr     r1, r1, #4
    strh    r1, [r0, #2]           @ SOUNDCNT_H: DS A both sides, timer 0
    @ DMA1: 0x02001000 -> FIFO A, repeat, 32-bit, special, IRQ
    mov     r0, #0x04000000
    orr     r0, r0, #0xBC
    mov     r1, #0x02000000
    orr     r1, r1, #0x1000
    str     r1, [r0]
    mov     r1, #0x04000000
    orr     r1, r1, #0xA0
    str     r1, [r0, #4]
    mov     r1, #4
    strh    r1, [r0, #8]
    mov     r1, #0xF6
    mov     r1, r1, lsl #8         @ enable, repeat, 32-bit, special, IRQ
    strh    r1, [r0, #10]
    @ interrupts: DMA1 only
    mov     r0, #0x04000000
    orr     r0, r0, #0x200
    mov     r1, #0x200             @ IE = DMA1
    strh    r1, [r0]
    mov     r1, #1
    strh    r1, [r0, #8]           @ IME = 1
    @ timer 1 free-running, prescaler 1, started first
    mov     r0, #0x04000000
    orr     r0, r0, #0x100
    mov     r1, #0
    strh    r1, [r0, #4]
    mov     r1, #0x80
    strh    r1, [r0, #6]           @ TM1 on
    @ timer 0 drives the FIFO
    mov     r1, #%(rlo)d
    orr     r1, r1, #%(rhi)d
    strh    r1, [r0]
    mov     r1, #0x80
    strh    r1, [r0, #2]           @ TM0 on
    msr     cpsr_c, #0x1F          @ IRQs enabled, system mode
2:  cmp     r10, #%(count)d
    blo     2b
    @ stop and render
    mov     r0, #0x04000000
    orr     r0, r0, #0x200
    mov     r1, #0
    strh    r1, [r0, #8]
    b       render

handler:
    mov     r0, #0x04000000
    orr     r0, r0, #0x100
    ldrh    r1, [r0, #4]           @ TM1 counter
    str     r1, [r11], #4
    add     r10, r10, #1
    mov     r0, #0x04000000
    orr     r0, r0, #0x200
    mov     r1, #0x200
    strh    r1, [r0, #2]           @ acknowledge IF
    mov     r1, #0x200
    mov     r2, #0x03000000
    orr     r2, r2, #0x7F00
    orr     r2, r2, #0xF8
    ldrh    r3, [r2]
    orr     r3, r3, r1
    strh    r3, [r2]               @ BIOS IRQ flags
    bx      lr                     @ back to the BIOS dispatcher

render:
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
    cmp     r8, #%(count)d
    blt     rloop
9:  b       9b
    .pool
'''

open('/task/probe/fifo_cfg.s', 'w').write(
    TMPL % dict(rlo=reload_val & 0xFF, rhi=reload_val & 0xFF00, count=count))
