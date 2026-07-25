.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC
main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    mov     r0, #0x04000000
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r0]
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r12, #0

.macro REC reg
    str     \reg, [r11], #4
    add     r12, r12, #1
.endm
.macro RECF
    mrs     r9, cpsr
    and     r9, r9, #0xF0000000
    REC     r9
.endm

    @ 1: ands with carry set
    mov     r0, #0xFF
    mov     r1, #0x0F
    msr     cpsr_f, #0x20000000
    ands    r2, r0, r1
    REC     r2
    RECF
    @ 2: ands with carry clear
    msr     cpsr_f, #0x00000000
    ands    r2, r0, r1
    REC     r2
    RECF
    @ 3: ands with all flags set
    msr     cpsr_f, #0xF0000000
    ands    r2, r0, r1
    REC     r2
    RECF
    @ 4: ands producing zero
    mov     r1, #0
    msr     cpsr_f, #0x00000000
    ands    r2, r0, r1
    REC     r2
    RECF
    @ 5: adcs
    mov     r0, #1
    mvn     r1, #0
    msr     cpsr_f, #0x20000000
    adcs    r2, r0, r1
    REC     r2
    RECF
    @ 6: sbcs
    msr     cpsr_f, #0x00000000
    sbcs    r2, r0, r1
    REC     r2
    RECF
    @ 7: movs with lsl #0 keeps carry
    mov     r1, #0x80000000
    msr     cpsr_f, #0x20000000
    movs    r2, r1
    REC     r2
    RECF
    @ 8: movs r2, r1, lsr #32
    msr     cpsr_f, #0x00000000
    movs    r2, r1, lsr #32
    REC     r2
    RECF
    @ 9: movs r2, r1, asr #32
    msr     cpsr_f, #0x00000000
    movs    r2, r1, asr #32
    REC     r2
    RECF
    @ 10: register shift by 32
    mov     r3, #32
    msr     cpsr_f, #0x00000000
    movs    r2, r1, lsl r3
    REC     r2
    RECF
    @ 11: register shift by 0 (keeps carry)
    mov     r3, #0
    msr     cpsr_f, #0x20000000
    movs    r2, r1, lsl r3
    REC     r2
    RECF
    @ 12: muls
    mov     r0, #0x10000
    mov     r1, #0x10000
    msr     cpsr_f, #0xF0000000
    muls    r2, r0, r1
    REC     r2
    RECF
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
