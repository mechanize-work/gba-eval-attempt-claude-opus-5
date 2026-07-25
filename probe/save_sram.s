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
    @ write a pattern
    mov     r1, #0
1:  mov     r2, r1
    eor     r2, r2, r1, lsr #3
    add     r2, r2, #0x5A
    strb    r2, [r4, r1]
    add     r1, r1, #1
    cmp     r1, #256
    blo     1b
    @ read back and accumulate a checksum
    mov     r3, #0
    mov     r1, #0
2:  ldrb    r2, [r4, r1]
    add     r3, r3, r2
    eor     r3, r3, r3, lsl #3
    add     r1, r1, #1
    cmp     r1, #256
    blo     2b
    str     r3, [r11], #4
    add     r12, r12, #1
    @ read a few individual bytes
    ldrb    r3, [r4]
    str     r3, [r11], #4
    add     r12, r12, #1
    ldrb    r3, [r4, #1]
    str     r3, [r11], #4
    add     r12, r12, #1
    @ 16-bit and 32-bit reads of SRAM (should mirror the byte)
    ldrh    r3, [r4]
    str     r3, [r11], #4
    add     r12, r12, #1
    ldr     r3, [r4]
    str     r3, [r11], #4
    add     r12, r12, #1
    @ mirror at 0x0E008000
    mov     r5, #0x0E000000
    orr     r5, r5, #0x8000
    ldrb    r3, [r5]
    str     r3, [r11], #4
    add     r12, r12, #1
    @ write via 16-bit store then read back
    mov     r2, #0xAB
    strh    r2, [r4, #16]
    ldrb    r3, [r4, #16]
    str     r3, [r11], #4
    add     r12, r12, #1
    ldrb    r3, [r4, #17]
    str     r3, [r11], #4
    add     r12, r12, #1
    b       render

    .align 2
    .ascii  "SRAM_V113"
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
