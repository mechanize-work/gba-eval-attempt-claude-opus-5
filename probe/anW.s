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
    mov     r5, #43
    mov     r6, #0x04000000
9:  ldrh    r1, [r6, #6]
    cmp     r1, #100
    bne     9b
8:  ldrh    r1, [r6, #6]
    cmp     r1, #100
    beq     8b
    subs    r5, r5, #1
    bne     9b

    mov     r4, #0x04000000
    orr     r4, r4, #0x60
    mov     r1, #0x80
    strh    r1, [r4, #0x24]
    mov     r1, #2
    strh    r1, [r4, #0x22]
    mov     r1, #0x88
    mov     r1, r1, lsl #8
    orr     r1, r1, #0x77
    strh    r1, [r4, #0x20]       @ ch4 L+R

    @ SOUND4CNT_L (0x78): envelope initial 15, no step
    mov     r1, #0xF0
    mov     r1, r1, lsl #8
    strh    r1, [r4, #0x18]
    @ SOUND4CNT_H (0x7C): divisor 0, shift 4, 15-bit, trigger
    mov     r1, #0x80
    mov     r1, r1, lsl #8
    orr     r1, r1, #0x40
    strh    r1, [r4, #0x1C]
1:  b       1b
