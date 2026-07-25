@ PPU feature sweep: fills VRAM/PAL/OAM with deterministic pseudo-random data,
@ then walks a table of register configurations, one per frame.

.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC

@ r0 = state -> next state in r0 (LCG)
.macro RAND
    ldr     r1, =1664525
    mul     r0, r1, r0
    ldr     r1, =1013904223
    add     r0, r0, r1
.endm

main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00

    @ forced blank while we set up
    mov     r12, #0x04000000
    mov     r1, #0x80
    strh    r1, [r12]

    @ fill VRAM (96 KiB) with pseudo random data
    mov     r0, #1
    mov     r2, #0x06000000
    ldr     r3, =0x18000
1:  RAND
    mov     r4, r0, lsr #11
    str     r4, [r2], #4
    subs    r3, r3, #4
    bne     1b

    @ palette: 512 entries, gradient-ish pseudo random
    mov     r2, #0x05000000
    mov     r3, #0x400
2:  RAND
    mov     r4, r0, lsr #17
    strh    r4, [r2], #2
    subs    r3, r3, #2
    bne     2b

    @ OAM: 128 sprites
    mov     r2, #0x07000000
    mov     r5, #0
3:  RAND
    @ attr0: y = rand, mode/shape from rand
    and     r6, r0, #0xFF          @ y
    mov     r7, r0, lsr #8
    and     r7, r7, #2048
    and     r8, r0, #0x3300
    orr     r7, r7, r8
    orr     r6, r6, r7
    and     r7, r0, #16384        @ shape
    orr     r6, r6, r7
    strh    r6, [r2], #2
    RAND
    mov     r8, #0x100
    orr     r8, r8, #0xFF
    and     r6, r0, r8             @ x
    mov     r7, r0, lsr #4
    and     r7, r7, #0xFE00        @ affine index / flips / size
    orr     r6, r6, r7
    strh    r6, [r2], #2
    RAND
    mov     r6, r0, lsr #13
    strh    r6, [r2], #2
    RAND
    mov     r6, r0, lsr #19
    strh    r6, [r2], #2           @ affine parameter slot
    add     r5, r5, #1
    cmp     r5, #128
    blo     3b

    @ affine parameters: make them sane-ish (pa/pd around 0x100)
    mov     r2, #0x07000000
    mov     r5, #0
4:  RAND
    mov     r6, r0, lsr #24
    add     r6, r6, #0x80          @ 0x80..0x17F
    strh    r6, [r2, #6]
    RAND
    mov     r6, r0, lsr #28
    strh    r6, [r2, #14]
    RAND
    mov     r6, r0, lsr #28
    strh    r6, [r2, #22]
    RAND
    mov     r6, r0, lsr #24
    add     r6, r6, #0x80
    strh    r6, [r2, #30]
    add     r2, r2, #32
    add     r5, r5, #1
    cmp     r5, #32
    blo     4b

    mov     r2, #0x07000000
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #0
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #8
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #16
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #24
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #32
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #40
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #48
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #56
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #64
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #72
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #80
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #88
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #96
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #104
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #112
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #120
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #128
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #136
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #144
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #152
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #160
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #168
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #176
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #184
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #192
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #200
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #208
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #216
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #224
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #232
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #240
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #248
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #0
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #8
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #16
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #24
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #32
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #40
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #48
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #56
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #64
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #72
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #80
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #88
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #96
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #104
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #112
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #120
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #128
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #136
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #144
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #152
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #160
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #168
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #176
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #184
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #192
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #200
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #208
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #216
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #224
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #232
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #240
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #248
    orr     r7, r7, #256
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #0
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #8
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #16
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #24
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #32
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #40
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #48
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #56
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #64
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #72
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #80
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #88
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #96
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #112
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #120
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #128
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #136
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #144
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #152
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #160
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #168
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #176
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #184
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #192
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #200
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #208
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #216
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #224
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #232
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #240
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #248
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #0
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #8
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #16
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #24
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #32
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #40
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #48
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #56
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #64
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #72
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #80
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #88
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #96
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #104
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #112
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #120
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #128
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #136
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #144
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #152
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #160
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #168
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #176
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #184
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #192
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #200
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #208
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #216
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #224
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #232
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #240
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #0
    orr     r6, r6, #512
    mov     r7, #248
    orr     r7, r7, #768
    strh    r6, [r2, r7]
    mov     r6, #80
    orr     r6, r6, #4352
    mov     r7, #104
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #111
    orr     r6, r6, #60416
    mov     r7, #106
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r6, #22
    orr     r6, r6, #61184
    mov     r7, #108
    orr     r7, r7, #512
    strh    r6, [r2, r7]
    mov     r2, #0x07000000
    mov     r5, #128
h1: add     r3, r2, r5, lsl #3
    mov     r6, #0x200
    strh    r6, [r3]
    add     r5, r5, #1
    cmp     r5, #128
    blo     h1
    mov     r10, #0                @ frame counter
    mov     r9, #0x1200
    orr     r9, r9, #0x34          @ config rng state

loop:
    @ wait for vblank
5:  ldrh    r1, [r12, #6]
    cmp     r1, #161
    bne     5b

    mov     r0, r9
    RAND
    mov     r9, r0

    @ DISPCNT: mode 0-5 (weighted to 0/1/2), bgs, obj, windows
    and     r1, r9, #7
    cmp     r1, #6
    movhs   r1, #0
    mov     r2, r9, lsr #8
    and     r2, r2, #0xFF00
    orr     r1, r1, r2
    orr     r1, r1, #0x40          @ 1D obj mapping sometimes
    bic     r1, r1, #0x80
    mov     r2, #61440
    orr     r2, r2, #71
    and     r1, r1, r2
    strh    r1, [r12]

    @ BGxCNT
    mov     r0, r9
    RAND
    mov     r9, r0
    mov     r1, r9
    strh    r1, [r12, #8]
    mov     r0, r9
    RAND
    mov     r9, r0
    strh    r9, [r12, #10]
    mov     r0, r9
    RAND
    mov     r9, r0
    strh    r9, [r12, #12]
    mov     r0, r9
    RAND
    mov     r9, r0
    strh    r9, [r12, #14]

    @ scroll registers
    mov     r5, #0x10
6:  mov     r0, r9
    RAND
    mov     r9, r0
    mov     r1, r9, lsr #16
    strh    r1, [r12, r5]
    add     r5, r5, #2
    cmp     r5, #0x20
    blo     6b

    @ affine params for BG2/BG3
    mov     r0, r9
    RAND
    mov     r9, r0
    mov     r1, r9, lsr #24
    add     r1, r1, #0x80
    strh    r1, [r12, #0x20]      @ BG2PA
    strh    r1, [r12, #0x30]      @ BG3PA
    mov     r0, r9
    RAND
    mov     r9, r0
    mov     r1, r9, lsr #28
    strh    r1, [r12, #0x22]
    strh    r1, [r12, #0x32]
    mov     r0, r9
    RAND
    mov     r9, r0
    mov     r1, r9, lsr #28
    strh    r1, [r12, #0x24]
    strh    r1, [r12, #0x34]
    mov     r0, r9
    RAND
    mov     r9, r0
    mov     r1, r9, lsr #24
    add     r1, r1, #0x80
    strh    r1, [r12, #0x26]
    strh    r1, [r12, #0x36]
    @ reference points
    mov     r0, r9
    RAND
    mov     r9, r0
    mov     r1, r9, lsr #20
    str     r1, [r12, #0x28]
    str     r1, [r12, #0x38]
    mov     r0, r9
    RAND
    mov     r9, r0
    mov     r1, r9, lsr #20
    str     r1, [r12, #0x2C]
    str     r1, [r12, #0x3C]

    @ windows
    mov     r0, r9
    RAND
    mov     r9, r0
    strh    r9, [r12, #0x40]      @ WIN0H
    mov     r0, r9
    RAND
    mov     r9, r0
    strh    r9, [r12, #0x42]      @ WIN1H
    mov     r0, r9
    RAND
    mov     r9, r0
    strh    r9, [r12, #0x44]      @ WIN0V
    mov     r0, r9
    RAND
    mov     r9, r0
    strh    r9, [r12, #0x46]      @ WIN1V
    mov     r0, r9
    RAND
    mov     r9, r0
    strh    r9, [r12, #0x48]      @ WININ
    mov     r0, r9
    RAND
    mov     r9, r0
    strh    r9, [r12, #0x4A]      @ WINOUT

    @ mosaic / blending
    mov     r0, r9
    RAND
    mov     r9, r0
    mov     r1, #0
    strh    r1, [r12, #0x4C]      @ MOSAIC
    mov     r0, r9
    RAND
    mov     r9, r0
    strh    r9, [r12, #0x50]      @ BLDCNT
    mov     r0, r9
    RAND
    mov     r9, r0
    mov     r1, #0x1F00
    orr     r1, r1, #0x1F
    and     r1, r9, r1
    strh    r1, [r12, #0x52]      @ BLDALPHA
    mov     r0, r9
    RAND
    mov     r9, r0
    and     r1, r9, #0x1F
    strh    r1, [r12, #0x54]      @ BLDY

    @ wait for end of vblank
7:  ldrh    r1, [r12, #6]
    cmp     r1, #161
    beq     7b
    add     r10, r10, #1
    b       loop

    .ltorg
