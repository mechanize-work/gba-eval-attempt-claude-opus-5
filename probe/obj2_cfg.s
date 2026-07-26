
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
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #8
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #16
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #24
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #32
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #40
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #48
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #56
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #64
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #72
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #80
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #88
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #96
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #104
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #112
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #120
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #128
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #136
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #144
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #152
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #160
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #168
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #176
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #184
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #192
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #200
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #208
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #216
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #224
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #232
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #240
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #248
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #256
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #264
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #272
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #280
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #288
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #296
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #304
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #312
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #320
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #328
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #336
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #344
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #352
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #360
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #368
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #376
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #384
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #392
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #400
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #408
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #416
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #424
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #432
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #440
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #448
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #456
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #464
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #472
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #480
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #488
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #496
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #504
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #512
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #520
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #528
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #536
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #544
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #552
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #560
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #568
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #576
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #584
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #592
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #600
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #608
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #616
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #624
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #632
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #640
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #648
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #656
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #664
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #672
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #680
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #688
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #696
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #704
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #712
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #720
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #728
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #736
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #744
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #752
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #760
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #768
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #776
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #784
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #792
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #800
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #808
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #816
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #824
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #832
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #840
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #848
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #856
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #864
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #872
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #880
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #888
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #896
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #904
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #912
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #920
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #928
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #936
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #944
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #952
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #960
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #968
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #0
    strh    r4, [r3, #2]
    mov     r4, #0
    orr     r4, r4, #3072
    strh    r4, [r3, #4]
    add     r3, r0, #976
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #100
    orr     r4, r4, #49152
    strh    r4, [r3, #2]
    mov     r4, #0
    strh    r4, [r3, #4]
    mov     r1, #0x1000
    orr     r1, r1, #64
    orr     r1, r1, #0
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
