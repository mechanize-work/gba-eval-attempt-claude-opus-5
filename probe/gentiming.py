#!/usr/bin/env python3
"""Generate a cycle-timing conformance ROM.

Every instruction sequence is measured twice, with 8 and 40 repetitions, so the
per-instruction cost can be read off as (t40 - t8) / 32 independently of the
fixed overhead of starting and reading the timer.
"""

HDR = r'''
.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC

.macro TSTART
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
.endm

.macro TEND
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    add     r12, r12, #1
.endm

@ wait until VCOUNT == \v so every block starts at the same beam position
.macro SYNC v
    mov     r5, #0x04000000
    orr     r5, r5, #6
9998:
    ldrh    r1, [r5]
    cmp     r1, #\v
    bne     9998b
.endm

.macro WAIT val
    mov     r0, #0x04000000
    orr     r0, r0, #0x200
    orr     r0, r0, #4
    mov     r1, #(\val & 0xFF00)
    orr     r1, r1, #(\val & 0xFF)
    strh    r1, [r0]
.endm

main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    mov     r0, #0x04000000
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r0]
    mov     r1, #0x06000000
    mov     r2, #0
    mov     r3, #0x4B00
1:  str     r2, [r1], #4
    subs    r3, r3, #1
    bne     1b
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r12, #0
    mov     r4, #0x04000000
    orr     r4, r4, #0x100
    WAIT    0
'''

FOOTER = r'''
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
    mov     r0, r8, lsr #1         @ two measurements to a row
    mul     r3, r2, r0
    tst     r8, #1
    addne   r3, r3, #32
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

# r4 timer base, r11 results, r12 count, r1/r5 clobbered by SYNC/TEND.
# Pointers: r7 = IWRAM, r6 = EWRAM, r9 = ROM, r10 = VRAM.
PTRS = [
    '    mov     r7, #0x03000000',
    '    orr     r7, r7, #0x1000',
    '    mov     r6, #0x02000000',
    '    orr     r6, r6, #0x4000',
    '    mov     r9, #0x08000000',
    '    orr     r9, r9, #0x8000',
    '    mov     r10, #0x06000000',
]

tests = []


def arm(name, body, setup=(), sync=162, counts=(8, 40)):
    for n in counts:
        tests.append(('%s.%d' % (name, n), list(PTRS) + list(setup),
                      list(body) * n, sync))


def thumb(name, body, setup=(), sync=162, counts=(8, 40)):
    for n in counts:
        lines = ['    add     r0, pc, #1', '    bx      r0', '.thumb']
        lines += list(body) * n
        lines += ['    mov     r0, pc', '    bx      r0', '.arm']
        tests.append(('%s.%d' % (name, n), list(PTRS) + list(setup), lines, sync))


# ------------------------------------------------------------------ ARM, ROM code
arm('a_nop', ['    mov     r0, r0'])
arm('a_ldr_iw', ['    ldr     r0, [r7]'])
arm('a_ldrh_iw', ['    ldrh    r0, [r7]'])
arm('a_ldrb_iw', ['    ldrb    r0, [r7]'])
arm('a_str_iw', ['    str     r0, [r7]'])
arm('a_strh_iw', ['    strh    r0, [r7]'])
arm('a_ldr_ew', ['    ldr     r0, [r6]'])
arm('a_ldrh_ew', ['    ldrh    r0, [r6]'])
arm('a_str_ew', ['    str     r0, [r6]'])
arm('a_strh_ew', ['    strh    r0, [r6]'])
arm('a_ldr_rom', ['    ldr     r0, [r9]'])
arm('a_ldrh_rom', ['    ldrh    r0, [r9]'])
arm('a_ldr_vr', ['    ldr     r0, [r10]'])
arm('a_ldrh_vr', ['    ldrh    r0, [r10]'])
arm('a_str_vr', ['    str     r0, [r10]'])
arm('a_strh_vr', ['    strh    r0, [r10]'])
arm('a_mul', ['    mul     r2, r0, r3'], setup=['    mov     r3, #0xFF', '    mov     r0, #3'])
arm('a_mul4', ['    mul     r2, r0, r3'],
    setup=['    mvn     r3, #0', '    mov     r0, #3'])
arm('a_b', ['    b       1f', '1:'])
arm('a_ldm4_iw', ['    ldmia   r7, {r0-r3}'])
arm('a_stm4_iw', ['    stmia   r7, {r0-r3}'])
arm('a_ldm4_ew', ['    ldmia   r6, {r0-r3}'])
arm('a_ldm4_rom', ['    ldmia   r9, {r0-r3}'])
arm('a_ldrsh_iw', ['    ldrsh   r0, [r7]'])
arm('a_swp_iw', ['    swp     r0, r0, [r7]'])

# ------------------------------------------------------- ARM during hdraw (mode 3)
arm('v_ldr_vr', ['    ldr     r0, [r10]'], sync=60)
arm('v_ldrh_vr', ['    ldrh    r0, [r10]'], sync=60)
arm('v_str_vr', ['    str     r0, [r10]'], sync=60)
arm('v_strh_vr', ['    strh    r0, [r10]'], sync=60)
arm('v_nop', ['    mov     r0, r0'], sync=60)
arm('v_ldr_iw', ['    ldr     r0, [r7]'], sync=60)
arm('v_ldrh_pr', ['    ldrh    r0, [r3]'], setup=['    mov     r3, #0x05000000'], sync=60)
arm('v_ldrh_oam', ['    ldrh    r0, [r3]'], setup=['    mov     r3, #0x07000000'], sync=60)

# ---------------------------------------------------------------- THUMB, ROM code
thumb('t_nop', ['    mov     r0, r0'])
thumb('t_ldr_iw', ['    ldr     r1, [r7]'])
thumb('t_ldrh_iw', ['    ldrh    r1, [r7]'])
thumb('t_ldrb_iw', ['    ldrb    r1, [r7]'])
thumb('t_str_iw', ['    str     r1, [r7]'])
thumb('t_strh_iw', ['    strh    r1, [r7]'])
thumb('t_ldr_ew', ['    ldr     r1, [r6]'])
thumb('t_str_ew', ['    str     r1, [r6]'])
thumb('t_ldrh_vr', ['    ldrh    r1, [r3]'], setup=['    mov     r3, #0x06000000'])
thumb('t_b', ['    b       1f', '1:'])
thumb('t_mul1', ['    mul     r1, r2'], setup=['    mov     r1, #1', '    mov     r2, #1'])
thumb('t_muln', ['    mul     r1, r2'],
      setup=['    mvn     r1, #0', '    mov     r2, #1'])
thumb('t_mulr', ['    mul     r1, r2'],
      setup=['    mov     r1, #1', '    mvn     r2, #0'])
thumb('t_ldm', ['    ldmia   r7!, {r0,r2,r3}', '    sub     r7, #12'])
thumb('t_push', ['    push    {r0,r2,r3}', '    pop     {r0,r2,r3}'])


# ------------------------------------------- THUMB control flow out of ROM code
thumb('t_bl', ['    bl      1f', '    b       2f', '1:  bx      lr', '2:'])
thumb('t_bne_taken', ['    cmp     r1, r1', '    bne     1f', '    b       1f', '1:'],
      setup=['    mov     r1, #1'])
thumb('t_bne_skip', ['    cmp     r1, r1', '    beq     1f', '    mov     r0, r0', '1:'],
      setup=['    mov     r1, #1'])
thumb('t_ldrpc', ['    ldr     r0, [pc, #0]', '    b       1f', '    .short  0, 0', '1:'])
thumb('t_ldrsp', ['    ldr     r0, [sp, #4]'])
thumb('t_strsp', ['    str     r0, [sp, #4]'])
thumb('t_ldr_regoff', ['    ldr     r0, [r7, r5]'], setup=['    mov     r5, #4'])
thumb('t_str_regoff', ['    str     r0, [r7, r5]'], setup=['    mov     r5, #4'])
thumb('t_lsl_imm', ['    lsl     r0, r0, #3'])
thumb('t_ldrb_reg', ['    ldrb    r0, [r7, r5]'], setup=['    mov     r5, #4'])
thumb('t_pop_bx', ['    bl      1f', '    b       2f',
                   '1:  push    {r1}', '    push    {lr}', '    pop     {r0}',
                   '    pop     {r1}', '    bx      r0', '2:'])
thumb('t_str_ldr_rom', ['    ldr     r0, [r2]', '    str     r0, [r7]'],
      setup=['    mov     r2, #0x08000000', '    orr     r2, r2, #0x8000'])
thumb('t_addpc', ['    add     r0, pc, #4', '    mov     r0, r0'])

# ------------------------------------------------------- boundary diagnostics
arm('x_nop1', ['    mov     r0, r0'], counts=(1, 2))
arm('x_ldr1', ['    ldr     r0, [r7]'], counts=(1, 2))
arm('x_str1', ['    str     r0, [r7]'], counts=(1, 2))
arm('x_nop_ldr', ['    mov     r0, r0', '    ldr     r0, [r7]'], counts=(1, 2))
arm('x_ldr_nop', ['    ldr     r0, [r7]', '    mov     r0, r0'], counts=(1, 2))
arm('x_nop_ldr_nop', ['    mov     r0, r0', '    ldr     r0, [r7]', '    mov     r0, r0'],
    counts=(1, 2))
arm('x_b_ldr', ['    b       1f', '1:', '    ldr     r0, [r7]'], counts=(1, 2))
arm('x_mul1', ['    mul     r2, r0, r3'], setup=['    mov     r3, #0xFF'], counts=(1, 2))
arm('x_ldm1', ['    ldmia   r7, {r0-r3}'], counts=(1, 2))

# --------------------------------------------- hdraw VRAM store phase behaviour
arm('w_str_vr_n1', ['    str     r0, [r10]', '    mov     r0, r0'], sync=60)
arm('w_str_vr_n2', ['    str     r0, [r10]', '    mov     r0, r0', '    mov     r0, r0'],
    sync=60)
arm('w_strh_vr_n1', ['    strh    r0, [r10]', '    mov     r0, r0'], sync=60)
arm('w_strh_vr_n2', ['    strh    r0, [r10]', '    mov     r0, r0', '    mov     r0, r0'],
    sync=60)
arm('w_strb_vr', ['    strb    r0, [r10]'], sync=60)
arm('w_str_pr', ['    str     r0, [r3]'], setup=['    mov     r3, #0x05000000'], sync=60)
arm('w_strh_pr', ['    strh    r0, [r3]'], setup=['    mov     r3, #0x05000000'], sync=60)
arm('w_strh_oam', ['    strh    r0, [r3]'], setup=['    mov     r3, #0x07000000'], sync=60)
arm('w_str_oam', ['    str     r0, [r3]'], setup=['    mov     r3, #0x07000000'], sync=60)

# --------------------------------------------------- IO read after data access
arm('p_nop_io', ['    mov     r0, r0', '    ldrh    r2, [r4]'])
arm('p_ldr_io', ['    ldr     r0, [r7]', '    ldrh    r2, [r4]'])
arm('p_io_io', ['    ldrh    r2, [r4]', '    ldrh    r2, [r4]'])
arm('p_ldr_vc', ['    ldr     r0, [r7]', '    ldrh    r2, [r3]'],
    setup=['    mov     r3, #0x04000000', '    orr     r3, r3, #6'])
arm('p_nop_vc', ['    mov     r0, r0', '    ldrh    r2, [r3]'],
    setup=['    mov     r3, #0x04000000', '    orr     r3, r3, #6'])
arm('p_str_io', ['    str     r0, [r7]', '    ldrh    r2, [r4]'])

# ------------------------------------------------------------------------ DMA


def dma(name, src, dst, ctrl_extra, counts=(32, 160), sync=162):
    for n in counts:
        setup = list(PTRS) + [
            '    mov     r0, #0x04000000',
            '    orr     r0, r0, #0xD4',
            '    mov     r2, #0x80000000',
        ]
        for bit in ctrl_extra:
            setup.append('    orr     r2, r2, #%d' % bit)
        setup.append('    orr     r2, r2, #%d' % n)
        body = [
            '    str     %s, [r0]' % src,
            '    str     %s, [r0, #4]' % dst,
            '    str     r2, [r0, #8]',
            '    mov     r0, r0',
            '    mov     r0, r0',
        ]
        tests.append(('%s.%d' % (name, n), setup, body, sync))


dma('d32_ew_iw', 'r6', 'r7', [0x04000000])
dma('d16_ew_iw', 'r6', 'r7', [])
dma('d32_rom_iw', 'r9', 'r7', [0x04000000])
dma('d32_iw_ew', 'r7', 'r6', [0x04000000])
dma('d16_ew_vr', 'r6', 'r10', [])
dma('d16_ew_vr_vis', 'r6', 'r10', [], sync=60)
dma('d32_ew_vr_vis', 'r6', 'r10', [0x04000000], sync=60)
def build():
    out = [HDR]
    for name, setup, body, sync in tests:
        out.append('    @ ---- %s' % name)
        out += setup
        out.append('    SYNC    %d' % sync)
        out.append('    TSTART')
        out += body
        out.append('    TEND')
    out.append('    b       9995f')
    out.append('9995:')
    out.append(FOOTER)
    open('/task/probe/timing2.s', 'w').write('\n'.join(out))
    print('measurements', len(tests))
    for i, t in enumerate(tests):
        print(i, t[0])


build()
