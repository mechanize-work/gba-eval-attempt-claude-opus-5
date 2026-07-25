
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
    mov     r0, #0x05000000
    mov     r2, #0
1:  strh    r2, [r0], #2
    add     r2, r2, #1
    cmp     r2, #256
    blo     1b

    @ 4bpp tiles: nibble(px) = px (halfword writes; VRAM ignores byte writes)
    mov     r0, #0x06000000
    mov     r3, #0
2:  mov     r4, #0
3:  mov     r6, #0x3200
    orr     r6, r6, #0x10
    strh    r6, [r0], #2
    mov     r6, #0x7600
    orr     r6, r6, #0x54
    strh    r6, [r0], #2
    add     r4, r4, #1
    cmp     r4, #8
    blo     3b
    add     r3, r3, #1
    cmp     r3, #32
    blo     2b


    mov     r0, #0x06000000
    orr     r0, r0, #0x4000
    mov     r4, #0
5:  mov     r5, #0
6:  add     r7, r5, r4, lsl #2
    and     r7, r7, #15
    mov     r7, r7, lsl #12
    orr     r7, r7, #0
    strh    r7, [r0], #2
    add     r5, r5, #1
    cmp     r5, #32
    blo     6b
    add     r4, r4, #1
    cmp     r4, #32
    blo     5b

    mov     r1, #0x40              @ mosaic
    orr     r1, r1, #0x0800        @ map base block 8

    strh    r1, [r12, #8]
    mov     r1, #256
    strh    r1, [r12]
    mov     r1, #199
    strh    r1, [r12, #0x4C]
    mov     r1, #1
    orr     r1, r1, #256
    strh    r1, [r12, #16]
9:  b       9b
