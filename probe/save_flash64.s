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
    @ WAITCNT: SRAM 8 waits? keep default
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r12, #0

    mov     r4, #0x0E000000
    mov     r5, #0x0E000000
    orr     r5, r5, #0x5000
    orr     r5, r5, #0x500
    orr     r5, r5, #0x55           @ 0x0E005555
    mov     r6, #0x0E000000
    orr     r6, r6, #0x2000
    orr     r6, r6, #0xA00
    orr     r6, r6, #0xAA           @ 0x0E002AAA

    @ enter ID mode
    mov     r1, #0xAA
    strb    r1, [r5]
    mov     r1, #0x55
    strb    r1, [r6]
    mov     r1, #0x90
    strb    r1, [r5]
    ldrb    r3, [r4]
    str     r3, [r11], #4
    add     r12, r12, #1
    ldrb    r3, [r4, #1]
    str     r3, [r11], #4
    add     r12, r12, #1
    @ exit ID mode
    mov     r1, #0xAA
    strb    r1, [r5]
    mov     r1, #0x55
    strb    r1, [r6]
    mov     r1, #0xF0
    strb    r1, [r5]
    ldrb    r3, [r4]
    str     r3, [r11], #4
    add     r12, r12, #1

    @ erase chip
    mov     r1, #0xAA
    strb    r1, [r5]
    mov     r1, #0x55
    strb    r1, [r6]
    mov     r1, #0x80
    strb    r1, [r5]
    mov     r1, #0xAA
    strb    r1, [r5]
    mov     r1, #0x55
    strb    r1, [r6]
    mov     r1, #0x10
    strb    r1, [r5]
    ldrb    r3, [r4]
    str     r3, [r11], #4
    add     r12, r12, #1

    @ write bytes 0..7
    mov     r7, #0
2:  mov     r1, #0xAA
    strb    r1, [r5]
    mov     r1, #0x55
    strb    r1, [r6]
    mov     r1, #0xA0
    strb    r1, [r5]
    add     r1, r7, #0x30
    strb    r1, [r4, r7]
    add     r7, r7, #1
    cmp     r7, #8
    blo     2b
    mov     r3, #0
    mov     r7, #0
3:  ldrb    r1, [r4, r7]
    add     r3, r3, r1
    mov     r3, r3, ror #29
    add     r7, r7, #1
    cmp     r7, #8
    blo     3b
    str     r3, [r11], #4
    add     r12, r12, #1

    @ bank switch to 1 and read
    mov     r1, #0xAA
    strb    r1, [r5]
    mov     r1, #0x55
    strb    r1, [r6]
    mov     r1, #0xB0
    strb    r1, [r5]
    mov     r1, #1
    strb    r1, [r4]
    ldrb    r3, [r4]
    str     r3, [r11], #4
    add     r12, r12, #1
    @ write a byte in bank 1
    mov     r1, #0xAA
    strb    r1, [r5]
    mov     r1, #0x55
    strb    r1, [r6]
    mov     r1, #0xA0
    strb    r1, [r5]
    mov     r1, #0x77
    strb    r1, [r4, #4]
    ldrb    r3, [r4, #4]
    str     r3, [r11], #4
    add     r12, r12, #1
    @ back to bank 0
    mov     r1, #0xAA
    strb    r1, [r5]
    mov     r1, #0x55
    strb    r1, [r6]
    mov     r1, #0xB0
    strb    r1, [r5]
    mov     r1, #0
    strb    r1, [r4]
    ldrb    r3, [r4, #4]
    str     r3, [r11], #4
    add     r12, r12, #1
    @ erase sector 0x1000 then read
    mov     r1, #0xAA
    strb    r1, [r5]
    mov     r1, #0x55
    strb    r1, [r6]
    mov     r1, #0x80
    strb    r1, [r5]
    mov     r1, #0xAA
    strb    r1, [r5]
    mov     r1, #0x55
    strb    r1, [r6]
    mov     r1, #0x30
    strb    r1, [r4]
    ldrb    r3, [r4, #2]
    str     r3, [r11], #4
    add     r12, r12, #1
    b       render

    .align 2
    .ascii  "FLASH512_V13"
    .align 2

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
