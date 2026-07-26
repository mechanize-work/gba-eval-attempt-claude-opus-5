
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

    @ 8bpp tiles: tile t byte(px) = (t*8 + px) & 0xFF, written as halfwords
    mov     r0, #0x06000000
    mov     r3, #0
2:  mov     r4, #0
3:  mov     r5, #0
4:  mov     r6, r3, lsl #3
    add     r6, r6, r5
    add     r6, r6, r4, lsl #4
    and     r6, r6, #0xFF
    add     r7, r6, #1
    and     r7, r7, #0xFF
    orr     r6, r6, r7, lsl #8
    strh    r6, [r0], #2
    add     r5, r5, #2
    cmp     r5, #8
    blo     4b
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
6:  mov     r7, r5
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
    orr     r1, r1, #0x80
    strh    r1, [r12, #8]
    mov     r1, #256
    strh    r1, [r12]
    mov     r1, #0
    strh    r1, [r12, #0x4C]
    mov     r1, #0
    orr     r1, r1, #0
    strh    r1, [r12, #16]
    @ each frame: at VCOUNT==50 wait 40 cycles then set BG0HOFS = 64
loop:
    mov     r5, #0x04000000
    orr     r5, r5, #6
1:  ldrh    r1, [r5]
    cmp     r1, #50
    bne     1b
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r1, #65
    orr     r1, r1, #0
    strh    r1, [r12, #0x12]
    @ wait for vblank then restore
3:  ldrh    r1, [r5]
    cmp     r1, #161
    bne     3b
    mov     r1, #0
    strh    r1, [r12, #0x12]
4:  ldrh    r1, [r5]
    cmp     r1, #161
    beq     4b
    b       loop
