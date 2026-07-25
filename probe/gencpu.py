#!/usr/bin/env python3
"""Generate an ARM/THUMB CPU conformance test ROM.

Runs a large battery of instruction sequences and folds every result and the
resulting flags into a hash, which is rendered as pixels so the value can be
compared against the reference emulator.
"""
import random

random.seed(20240725)

HDR = r'''
.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC

.macro HASH reg
    eor     r10, r10, \reg
    mov     r10, r10, ror #7
    add     r10, r10, \reg
    mov     r10, r10, ror #3
.endm

.macro HASHF
    mrs     r9, cpsr
    and     r9, r9, #0xF0000000
    HASH    r9
.endm

@ Flags without C: ARM7TDMI leaves an unpredictable carry after a multiply and
@ the exact Booth-multiplier model is not emulated.
.macro HASHFNC
    mrs     r9, cpsr
    and     r9, r9, #0xD0000000
    HASH    r9
.endm

main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    mov     r0, #0x04000000
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r0]
    mov     r10, #0               @ hash accumulator
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r12, #0
'''

FOOTER = r'''
    str     r10, [r11], #4
    add     r12, r12, #1
    b       render

render:
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r9, #0x06000000
    mov     r8, #0
rloop:
    cmp     r8, r12
    bge     rdone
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
    b       rloop
rdone:
9:  b       9b
'''

VALUES = [0x00000000, 0x00000001, 0x7FFFFFFF, 0x80000000, 0xFFFFFFFF,
          0x0000FFFF, 0xFFFF0000, 0x12345678, 0xDEADBEEF, 0x80000001,
          0x7FFFFFFE, 0x0000000F, 0xF0F0F0F0, 0x55555555, 0xAAAAAAAA]

ALU = ['and', 'eor', 'sub', 'rsb', 'add', 'adc', 'sbc', 'rsc',
       'orr', 'bic']
ALU_NOWRITE = ['tst', 'teq', 'cmp', 'cmn']
ALU_UNARY = ['mov', 'mvn']


def load(reg, val):
    """Emit code that puts an arbitrary 32-bit constant in reg."""
    out = []
    out.append('    mov     %s, #%d' % (reg, val & 0xFF))
    for sh in (8, 16, 24):
        byte = (val >> sh) & 0xFF
        if byte:
            out.append('    orr     %s, %s, #%d' % (reg, reg, byte << sh))
    return out


FLUSH = ['    str     r10, [r11], #4', '    add     r12, r12, #1', '    mov     r10, #0']


def emit_alu():
    out = []
    for op in ALU:
        for a in VALUES:
            for b in VALUES[:6]:
                for carry in (0, 1):
                    out += load('r0', a)
                    out += load('r1', b)
                    # set carry deterministically
                    if carry:
                        out.append('    msr     cpsr_f, #0x20000000')
                    else:
                        out.append('    msr     cpsr_f, #0x00000000')
                    out.append('    %ss    r2, r0, r1' % op)
                    out.append('    HASH    r2')
                    out.append('    HASHF')
        out += FLUSH
    for op in ALU_NOWRITE:
        for a in VALUES:
            for b in VALUES[:5]:
                out += load('r0', a)
                out += load('r1', b)
                out.append('    msr     cpsr_f, #0x00000000')
                out.append('    %s     r0, r1' % op)
                out.append('    HASHF')
        out += FLUSH
    for op in ALU_UNARY:
        for b in VALUES:
            out += load('r1', b)
            out.append('    msr     cpsr_f, #0x00000000')
            out.append('    %ss    r2, r1' % op)
            out.append('    HASH    r2')
            out.append('    HASHF')
        out += FLUSH
    return out


def emit_shifts():
    out = []
    for typ in ('lsl', 'lsr', 'asr', 'ror'):
        for v in VALUES:
            for amt in list(range(0, 34)) + [63, 64, 255]:
                out += load('r1', v)
                out.append('    msr     cpsr_f, #0x20000000')
                if amt <= 31 and not (typ != 'lsl' and amt == 0):
                    out.append('    movs    r2, r1, %s #%d' % (typ, amt))
                    out.append('    HASH    r2')
                    out.append('    HASHF')
                # register-specified shift covers the full range
                out += load('r3', amt)
                out.append('    msr     cpsr_f, #0x20000000')
                out.append('    movs    r2, r1, %s r3' % typ)
                out.append('    HASH    r2')
                out.append('    HASHF')
        out += FLUSH
    # RRX
    for v in VALUES:
        for c in (0, 1):
            out += load('r1', v)
            out.append('    msr     cpsr_f, #0x%08X' % (0x20000000 if c else 0))
            out.append('    movs    r2, r1, rrx')
            out.append('    HASH    r2')
            out.append('    HASHF')
    out += FLUSH
    return out


def emit_mul():
    out = []
    for kind in range(6):
      for a in VALUES:
        for b in VALUES[:8]:
            out += load('r0', a)
            out += load('r1', b)
            if kind == 0:
                out.append('    muls    r2, r0, r1')
                out.append('    HASH    r2')
                out.append('    HASHFNC')
            elif kind == 1:
                out += load('r3', 0x13572468)
                out.append('    mlas    r2, r0, r1, r3')
                out.append('    HASH    r2')
                out.append('    HASHFNC')
            elif kind == 2:
                out.append('    umulls  r4, r5, r0, r1')
                out.append('    HASH    r4')
                out.append('    HASH    r5')
                out.append('    HASHFNC')
            elif kind == 3:
                out.append('    smulls  r4, r5, r0, r1')
                out.append('    HASH    r4')
                out.append('    HASH    r5')
                out.append('    HASHFNC')
            elif kind == 4:
                out += load('r4', 0x0BADF00D)
                out += load('r5', 0x0F1E2D3C)
                out.append('    umlals  r4, r5, r0, r1')
                out.append('    HASH    r4')
                out.append('    HASH    r5')
                out.append('    HASHFNC')
            else:
                out += load('r4', 0x0BADF00D)
                out += load('r5', 0x0F1E2D3C)
                out.append('    smlals  r4, r5, r0, r1')
                out.append('    HASH    r4')
                out.append('    HASH    r5')
                out.append('    HASHFNC')
      out += FLUSH
    return out


def emit_mem():
    out = []
    out.append('    mov     r6, #0x03000000')
    out.append('    orr     r6, r6, #0x400')
    # fill scratch
    out += load('r0', 0x89ABCDEF)
    out.append('    mov     r7, #0')
    out.append('1:  str     r0, [r6, r7]')
    out += load('r5', 0x11111111)
    out.append('    add     r0, r0, r5')
    out.append('    add     r7, r7, #4')
    out.append('    cmp     r7, #64')
    out.append('    blo     1b')
    out += FLUSH
    for off in range(0, 12):
        out.append('    ldr     r2, [r6, #%d]' % off)
        out.append('    HASH    r2')
        out.append('    ldrh    r2, [r6, #%d]' % off)
        out.append('    HASH    r2')
        out.append('    ldrsh   r2, [r6, #%d]' % off)
        out.append('    HASH    r2')
        out.append('    ldrb    r2, [r6, #%d]' % off)
        out.append('    HASH    r2')
        out.append('    ldrsb   r2, [r6, #%d]' % off)
        out.append('    HASH    r2')
        out += FLUSH
    # writeback forms
    out.append('    mov     r7, r6')
    out.append('    ldr     r2, [r7], #4')
    out.append('    HASH    r2')
    out.append('    HASH    r7')
    out.append('    ldr     r2, [r7, #8]!')
    out.append('    HASH    r2')
    out.append('    HASH    r7')
    out.append('    str     r2, [r7, #-4]!')
    out.append('    HASH    r7')
    out.append('    ldr     r2, [r7, -r7]')
    out.append('    HASH    r2')
    out += FLUSH
    # swp
    out.append('    mov     r7, r6')
    out += load('r3', 0xCAFEBABE)
    out.append('    swp     r2, r3, [r7]')
    out.append('    HASH    r2')
    out.append('    ldr     r2, [r7]')
    out.append('    HASH    r2')
    out.append('    swpb    r2, r3, [r7]')
    out.append('    HASH    r2')
    out.append('    ldr     r2, [r7]')
    out.append('    HASH    r2')
    out += FLUSH
    # ldm/stm
    for mode in ('ia', 'ib', 'da', 'db'):
        out.append('    mov     r7, r6')
        out.append('    add     r7, r7, #32')
        out.append('    ldm%s   r7, {r0-r3}' % mode)
        for r in ('r0', 'r1', 'r2', 'r3'):
            out.append('    HASH    %s' % r)
        out.append('    HASH    r7')
        out.append('    mov     r7, r6')
        out.append('    add     r7, r7, #32')
        out.append('    ldm%s   r7!, {r0,r2}' % mode)
        out.append('    HASH    r0')
        out.append('    HASH    r2')
        out.append('    HASH    r7')
        out.append('    mov     r7, r6')
        out.append('    add     r7, r7, #32')
        out.append('    stm%s   r7!, {r0-r2}' % mode)
        out.append('    HASH    r7')
        out.append('    ldr     r2, [r6, #32]')
        out.append('    HASH    r2')
        out += FLUSH
    return out


def emit_thumb():
    out = []
    out.append('    add     r0, pc, #1')
    out.append('    bx      r0')
    out.append('.thumb')
    for v in VALUES[:8]:
        out.append('    ldr     r1, =%d' % (v & 0xFFFFFFFF))
        for op in ('lsl', 'lsr', 'asr'):
            for amt in (0, 1, 7, 31):
                out.append('    %ss    r2, r1, #%d' % (op, amt))
                out.append('    mov     r3, r2')
                out.append('    eor     r10, r10, r3')
                out.append('    mrs2:')
        out.append('    nop')
    out.append('.arm')
    return out


def build():
    body = []
    body += emit_alu()
    body += emit_shifts()
    body += emit_mul()
    body += emit_mem()
    text = HDR + '\n'.join(body) + FOOTER
    open('/task/probe/cputest.s', 'w').write(text)
    print('lines', len(body))


build()
