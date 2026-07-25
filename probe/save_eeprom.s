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

    @ build a 73-entry write stream at 0x02000000 (halfwords, bit0 significant)
    mov     r4, #0x02000000
    mov     r5, #0                @ index
    mov     r1, #1
    strh    r1, [r4]              @ bit 1
    mov     r1, #0
    strh    r1, [r4, #2]          @ bit 0  -> command "10" = write
    mov     r5, #4
    @ 6 address bits = 000011 (address 3)
    mov     r6, #0
    mov     r1, #0
    strh    r1, [r4, r5]
    add     r5, r5, #2
    strh    r1, [r4, r5]
    add     r5, r5, #2
    strh    r1, [r4, r5]
    add     r5, r5, #2
    strh    r1, [r4, r5]
    add     r5, r5, #2
    mov     r1, #1
    strh    r1, [r4, r5]
    add     r5, r5, #2
    strh    r1, [r4, r5]
    add     r5, r5, #2
    @ 64 data bits: pattern 0101...  with some 1s
    mov     r6, #0
1:  and     r1, r6, #3
    cmp     r1, #1
    moveq   r1, #1
    movne   r1, #0
    strh    r1, [r4, r5]
    add     r5, r5, #2
    add     r6, r6, #1
    cmp     r6, #64
    blo     1b
    mov     r1, #0
    strh    r1, [r4, r5]          @ terminating 0

    @ DMA3: src=0x02000000 dst=0x0D000000 count=73 16-bit
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r1, #0x02000000
    str     r1, [r0]
    mov     r2, #0x0D000000
    str     r2, [r0, #4]
    mov     r3, #73
    orr     r3, r3, #0x80000000
    str     r3, [r0, #8]
    @ wait a bit
    mov     r6, #0x2000
2:  subs    r6, r6, #1
    bne     2b

    @ read request: "11" + address + 0 = 9 bits
    mov     r5, #0
    mov     r1, #1
    strh    r1, [r4]
    strh    r1, [r4, #2]
    mov     r5, #4
    mov     r1, #0
    strh    r1, [r4, r5]
    add     r5, r5, #2
    strh    r1, [r4, r5]
    add     r5, r5, #2
    strh    r1, [r4, r5]
    add     r5, r5, #2
    strh    r1, [r4, r5]
    add     r5, r5, #2
    mov     r1, #1
    strh    r1, [r4, r5]
    add     r5, r5, #2
    strh    r1, [r4, r5]
    add     r5, r5, #2
    mov     r1, #0
    strh    r1, [r4, r5]
    mov     r1, #0x02000000
    str     r1, [r0]
    mov     r2, #0x0D000000
    str     r2, [r0, #4]
    mov     r3, #9
    orr     r3, r3, #0x80000000
    str     r3, [r0, #8]
    mov     r6, #0x800
3:  subs    r6, r6, #1
    bne     3b

    @ read 68 bits back into 0x02001000
    mov     r7, #0x02000000
    orr     r7, r7, #0x1000
    mov     r1, #0x0D000000
    str     r1, [r0]
    str     r7, [r0, #4]
    mov     r3, #68
    orr     r3, r3, #0x80000000
    str     r3, [r0, #8]
    mov     r6, #0x800
4:  subs    r6, r6, #1
    bne     4b

    @ pack the 68 bits into two words for display
    mov     r3, #0
    mov     r6, #4
5:  mov     r2, r6, lsl #1
    ldrh    r1, [r7, r2]
    and     r1, r1, #1
    mov     r3, r3, lsl #1
    orr     r3, r3, r1
    add     r6, r6, #1
    cmp     r6, #36
    blo     5b
    str     r3, [r11], #4
    add     r12, r12, #1
    mov     r3, #0
6:  mov     r2, r6, lsl #1
    ldrh    r1, [r7, r2]
    and     r1, r1, #1
    mov     r3, r3, lsl #1
    orr     r3, r3, r1
    add     r6, r6, #1
    cmp     r6, #68
    blo     6b
    str     r3, [r11], #4
    add     r12, r12, #1
    @ also the first 4 (dummy) bits
    mov     r3, #0
    mov     r6, #0
7:  mov     r2, r6, lsl #1
    ldrh    r1, [r7, r2]
    and     r1, r1, #1
    mov     r3, r3, lsl #1
    orr     r3, r3, r1
    add     r6, r6, #1
    cmp     r6, #4
    blo     7b
    str     r3, [r11], #4
    add     r12, r12, #1
    b       render

    .align 2
    .ascii  "EEPROM_V122"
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
