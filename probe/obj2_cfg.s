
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
    @ obj palette: entry i = (i & 31) | ((i >> 5) | 24) << 5 | (i >> 3) << 10
    mov     r0, #0x05000000
    orr     r0, r0, #0x200
    mov     r2, #0
1:  and     r4, r2, #31
    mov     r5, r2, lsr #5
    orr     r5, r5, #24
    orr     r4, r4, r5, lsl #5
    mov     r5, r2, lsr #3
    orr     r4, r4, r5, lsl #10
    strh    r4, [r0], #2
    add     r2, r2, #1
    cmp     r2, #256
    blo     1b
    @ bg palette entry 0 (backdrop)
    mov     r0, #0x05000000
    mov     r4, #0
    orr     r4, r4, #0
    strh    r4, [r0]
    @ obj vram: byte at offset k = (k mod 251) + 1, written as halfwords
    mov     r0, #0x06000000
    orr     r0, r0, #0x10000
    mov     r2, #0                 @ k
    mov     r3, #0                 @ k mod 251

2:  mov     r4, r3
    add     r4, r4, #1
    add     r5, r3, #1
    cmp     r5, #251
    movhs   r5, #0
    add     r6, r5, #1
    orr     r4, r4, r6, lsl #8
    strh    r4, [r0], #2
    add     r5, r5, #1
    cmp     r5, #251
    movhs   r5, #0
    mov     r3, r5
    add     r2, r2, #2
    mov     r6, #0x8000
    cmp     r2, r6
    blo     2b
    b       3f
20: mov     r4, r2
    and     r4, r4, #0xFF
    add     r5, r2, #1
    and     r5, r5, #0xFF
    orr     r4, r4, r5, lsl #8
    strh    r4, [r0], #2
    add     r2, r2, #2
    mov     r6, #0x8000
    cmp     r2, r6
    blo     20b
3:
    @ affine params: identity in every slot
    mov     r0, #0x07000000
    mov     r1, #0x100
    mov     r2, #0
3:  add     r3, r0, r2, lsl #5
    strh    r1, [r3, #6]
    strh    r1, [r3, #30]
    mov     r4, #0
    strh    r4, [r3, #14]
    strh    r4, [r3, #22]
    add     r2, r2, #1
    cmp     r2, #32
    blo     3b
    @ hide every object
    mov     r2, #0
7:  add     r3, r0, r2, lsl #3
    mov     r4, #0x200
    strh    r4, [r3]
    mov     r4, #0
    strh    r4, [r3, #2]
    strh    r4, [r3, #4]
    add     r2, r2, #1
    cmp     r2, #128
    blo     7b
    add     r3, r0, #0
    mov     r4, #0
    orr     r4, r4, #256
    strh    r4, [r3, #6]
    mov     r4, #0
    strh    r4, [r3, #14]
    mov     r4, #0
    strh    r4, [r3, #22]
    mov     r4, #0
    orr     r4, r4, #256
    strh    r4, [r3, #30]
    add     r3, r0, #0
    mov     r4, #128
    orr     r4, r4, #768
    strh    r4, [r3, #0]
    mov     r4, #0
    orr     r4, r4, #49152
    strh    r4, [r3, #2]
    mov     r4, #0
    strh    r4, [r3, #4]
    mov     r1, #0x1000
    orr     r1, r1, #64
    orr     r1, r1, #64
    orr     r1, r1, #0
    strh    r1, [r12]
    mov     r1, #0
    orr     r1, r1, #0
    strh    r1, [r12, #0x4C]       @ MOSAIC
    mov     r1, #0
    orr     r1, r1, #0
    strh    r1, [r12, #0x50]       @ BLDCNT
    mov     r1, #0
    orr     r1, r1, #0
    strh    r1, [r12, #0x52]       @ BLDALPHA
    mov     r1, #0
    strh    r1, [r12, #0x54]       @ BLDY
    mov     r1, #0
    orr     r1, r1, #0
    strh    r1, [r12, #0x48]       @ WININ
    mov     r1, #0
    orr     r1, r1, #0
    strh    r1, [r12, #0x4A]       @ WINOUT
    mov     r1, #0
    orr     r1, r1, #0
    strh    r1, [r12, #0x40]       @ WIN0H
    mov     r1, #0
    orr     r1, r1, #0
    strh    r1, [r12, #0x42]       @ WIN1H
    mov     r1, #0
    orr     r1, r1, #0
    strh    r1, [r12, #0x44]       @ WIN0V
    mov     r1, #0
    orr     r1, r1, #0
    strh    r1, [r12, #0x46]       @ WIN1V
99: b       99b
