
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
    @ obj palette: colour[i] = i (both banks identical so the palette bank does
    @ not disturb the decode for 4bpp)
    mov     r0, #0x05000000
    orr     r0, r0, #0x200
    mov     r2, #0
1:  and     r3, r2, #0xFF
    strh    r3, [r0], #2
    add     r2, r2, #1
    cmp     r2, #256
    blo     1b
    @ fill obj vram 0x06010000..0x06017FFF
    mov     r0, #0x06000000
    orr     r0, r0, #0x10000
    mov     r2, #0                 @ offset
2:  and     r4, r2, #0x1F
    add     r5, r4, #1
    and     r5, r5, #0x1F
    orr     r4, r4, r5, lsl #8
    strh    r4, [r0], #2
    add     r2, r2, #2
    mov     r3, #0x8000
    cmp     r2, r3
    blo     2b
    @ OAM
    mov     r0, #0x07000000
    mov     r1, #220
    orr     r1, r1, #8192
    strh    r1, [r0]
    mov     r1, #139
    orr     r1, r1, #0
    orr     r1, r1, #49152
    strh    r1, [r0, #2]
    mov     r1, #137
    orr     r1, r1, #256
    strh    r1, [r0, #4]
    mov     r2, #1
9:  add     r1, r0, r2, lsl #3
    mov     r5, #0x200
    strh    r5, [r1]
    mov     r5, #0
    strh    r5, [r1, #2]
    add     r2, r2, #1
    cmp     r2, #128
    blo     9b
    mov     r1, #0x1000
    orr     r1, r1, #64
    strh    r1, [r12]
    mov     r1, #0
    strh    r1, [r12, #0x4C]
99: b       99b
