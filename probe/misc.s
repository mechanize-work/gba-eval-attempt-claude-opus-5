@ Misc probe: reset phase, SWI cost, DMA cost.

.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC

main:
    @ FIRST: capture VCOUNT and start a timer immediately
    mov     r6, #0x04000000
    orr     r6, r6, #0x100
    mov     r1, #0
    strh    r1, [r6, #2]
    strh    r1, [r6]
    mov     r1, #0x80
    strh    r1, [r6, #2]          @ timer0 counting from reset+~10 instrs
    mov     r4, #0x04000000
    ldrh    r7, [r4, #6]          @ VCOUNT at entry
    @ wait for VCOUNT to change
1:  ldrh    r1, [r4, #6]
    cmp     r1, r7
    beq     1b
    ldrh    r8, [r6]              @ cycles until VCOUNT change
    mov     r1, #0
    strh    r1, [r6, #2]

    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r4]

    mov     r1, #0x06000000
    mov     r2, #0
    mov     r3, #0x4B00
2:  str     r2, [r1], #4
    subs    r3, r3, #1
    bne     2b

    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r12, #0

    str     r7, [r11], #4
    add     r12, r12, #1
    str     r8, [r11], #4
    add     r12, r12, #1

.macro TSTART
    mov     r1, #0
    strh    r1, [r6, #2]
    strh    r1, [r6]
    mov     r1, #0x80
    strh    r1, [r6, #2]
.endm
.macro TEND
    ldrh    r5, [r6]
    mov     r1, #0
    strh    r1, [r6, #2]
    str     r5, [r11], #4
    add     r12, r12, #1
.endm

    @ t2: overhead
    TSTART
    TEND

    @ t3: 16 x SWI 0 (SoftReset would reset; use SWI 0x0B CpuSet with 0 words?) use SWI 6 Div
    mov     r0, #0x1000
    mov     r1, #0x10
    TSTART
    .rept 16
    swi     #0x060000
    .endr
    TEND

    @ t4: 16 x SWI 0x04 ... skip. Use SWI 0x0B CpuSet copying 16 words IWRAM->IWRAM
    mov     r0, #0x03000000
    orr     r0, r0, #0x100
    mov     r1, #0x03000000
    orr     r1, r1, #0x200
    mov     r2, #0x10
    orr     r2, r2, #0x04000000   @ 32-bit copy, 16 words
    TSTART
    .rept 8
    swi     #0x0B0000
    .endr
    TEND

    @ t5: DMA3 copy 64 words IWRAM -> IWRAM
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r1, #0x03000000
    orr     r1, r1, #0x400
    mov     r2, #0x03000000
    orr     r2, r2, #0x800
    mov     r3, #0x40
    orr     r3, r3, #0x84000000   @ enable + 32bit
    TSTART
    str     r1, [r0]
    str     r2, [r0, #4]
    str     r3, [r0, #8]
    TEND

    @ t6: DMA3 copy 256 words ROM -> EWRAM
    mov     r1, #0x08000000
    mov     r2, #0x02000000
    orr     r2, r2, #0x400
    mov     r3, #0x100
    orr     r3, r3, #0x84000000
    TSTART
    str     r1, [r0]
    str     r2, [r0, #4]
    str     r3, [r0, #8]
    TEND

    @ t7: 64 nops after a DMA (to see if DMA leaves the bus non-seq)
    TSTART
    .rept 64
    mov     r0, r0
    .endr
    TEND

    @ t8: 64 STMIA of 8 regs to IWRAM
    mov     r6, #0x04000000
    orr     r6, r6, #0x100
    mov     r0, #0x03000000
    orr     r0, r0, #0x400
    TSTART
    .rept 16
    stmia   r0, {r1-r8}
    .endr
    TEND

    @ t9: 16 LDMIA of 8 regs from IWRAM
    TSTART
    .rept 16
    ldmia   r0, {r1-r3}
    .endr
    TEND

    @ t10: 64 halt-free strh to IO (DISPCNT read/modify)
    mov     r0, #0x04000000
    orr     r0, r0, #0x200
    TSTART
    .rept 64
    ldrh    r1, [r0]
    .endr
    TEND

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
