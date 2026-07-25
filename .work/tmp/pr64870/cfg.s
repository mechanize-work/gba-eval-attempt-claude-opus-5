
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
    @ obj palette entry 1 = white
    mov     r0, #0x05000000
    orr     r0, r0, #0x200
    mov     r1, #0
    strh    r1, [r0]
    mov     r1, #0x7F00
    orr     r1, r1, #0xFF
    strh    r1, [r0, #2]
    @ clear obj vram, then fill the marker tile (index 256) with colour 1
    mov     r0, #0x06000000
    orr     r0, r0, #0x10000
    mov     r1, #0
    mov     r2, #0
1:  strh    r1, [r0], #2
    add     r2, r2, #2
    mov     r3, #0x8000
    cmp     r2, r3
    blo     1b
    mov     r0, #0x06000000
    orr     r0, r0, #0x10000
    orr     r0, r0, #0x2000        @ tile 256 (4bpp, 32 bytes each)
    mov     r1, #0x1100
    orr     r1, r1, #0x11
    mov     r2, #0
2:  strh    r1, [r0], #2
    add     r2, r2, #2
    cmp     r2, #32
    blo     2b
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
    @ hide every object first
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
    orr     r4, r4, #2304
    strh    r4, [r3, #0]
    mov     r4, #149
    orr     r4, r4, #32000
    strh    r4, [r3, #2]
    add     r3, r0, #8
    mov     r4, #40
    strh    r4, [r3, #0]
    mov     r4, #155
    orr     r4, r4, #9472
    strh    r4, [r3, #2]
    add     r3, r0, #16
    mov     r4, #40
    orr     r4, r4, #18688
    strh    r4, [r3, #0]
    mov     r4, #176
    orr     r4, r4, #35840
    strh    r4, [r3, #2]
    add     r3, r0, #24
    mov     r4, #40
    orr     r4, r4, #33024
    strh    r4, [r3, #0]
    mov     r4, #10
    orr     r4, r4, #25344
    strh    r4, [r3, #2]
    add     r3, r0, #32
    mov     r4, #40
    orr     r4, r4, #18688
    strh    r4, [r3, #0]
    mov     r4, #125
    orr     r4, r4, #35584
    strh    r4, [r3, #2]
    add     r3, r0, #40
    mov     r4, #40
    orr     r4, r4, #1792
    strh    r4, [r3, #0]
    mov     r4, #253
    orr     r4, r4, #48128
    strh    r4, [r3, #2]
    add     r3, r0, #48
    mov     r4, #40
    orr     r4, r4, #2048
    strh    r4, [r3, #0]
    mov     r4, #42
    orr     r4, r4, #26368
    strh    r4, [r3, #2]
    add     r3, r0, #56
    mov     r4, #40
    orr     r4, r4, #36608
    strh    r4, [r3, #0]
    mov     r4, #39
    orr     r4, r4, #63232
    strh    r4, [r3, #2]
    add     r3, r0, #64
    mov     r4, #40
    orr     r4, r4, #17664
    strh    r4, [r3, #0]
    mov     r4, #9
    orr     r4, r4, #1280
    strh    r4, [r3, #2]
    add     r3, r0, #72
    mov     r4, #40
    orr     r4, r4, #35840
    strh    r4, [r3, #0]
    mov     r4, #31
    orr     r4, r4, #48384
    strh    r4, [r3, #2]
    add     r3, r0, #80
    mov     r4, #40
    orr     r4, r4, #1280
    strh    r4, [r3, #0]
    mov     r4, #166
    orr     r4, r4, #55552
    strh    r4, [r3, #2]
    add     r3, r0, #88
    mov     r4, #40
    orr     r4, r4, #17920
    strh    r4, [r3, #0]
    mov     r4, #190
    orr     r4, r4, #26880
    strh    r4, [r3, #2]
    add     r3, r0, #96
    mov     r4, #40
    orr     r4, r4, #512
    strh    r4, [r3, #0]
    mov     r4, #234
    orr     r4, r4, #25088
    strh    r4, [r3, #2]
    add     r3, r0, #104
    mov     r4, #40
    orr     r4, r4, #2048
    strh    r4, [r3, #0]
    mov     r4, #41
    orr     r4, r4, #15104
    strh    r4, [r3, #2]
    add     r3, r0, #112
    mov     r4, #40
    orr     r4, r4, #34816
    strh    r4, [r3, #0]
    mov     r4, #84
    orr     r4, r4, #41984
    strh    r4, [r3, #2]
    add     r3, r0, #120
    mov     r4, #40
    orr     r4, r4, #18432
    strh    r4, [r3, #0]
    mov     r4, #73
    orr     r4, r4, #54016
    strh    r4, [r3, #2]
    add     r3, r0, #128
    mov     r4, #40
    orr     r4, r4, #34816
    strh    r4, [r3, #0]
    mov     r4, #196
    orr     r4, r4, #47104
    strh    r4, [r3, #2]
    add     r3, r0, #136
    mov     r4, #40
    orr     r4, r4, #18688
    strh    r4, [r3, #0]
    mov     r4, #162
    orr     r4, r4, #10752
    strh    r4, [r3, #2]
    add     r3, r0, #144
    mov     r4, #40
    orr     r4, r4, #16896
    strh    r4, [r3, #0]
    mov     r4, #173
    orr     r4, r4, #44544
    strh    r4, [r3, #2]
    add     r3, r0, #152
    mov     r4, #40
    orr     r4, r4, #16896
    strh    r4, [r3, #0]
    mov     r4, #212
    orr     r4, r4, #30208
    strh    r4, [r3, #2]
    add     r3, r0, #160
    mov     r4, #40
    strh    r4, [r3, #0]
    mov     r4, #56
    orr     r4, r4, #21504
    strh    r4, [r3, #2]
    add     r3, r0, #168
    mov     r4, #40
    orr     r4, r4, #35840
    strh    r4, [r3, #0]
    mov     r4, #255
    orr     r4, r4, #10240
    strh    r4, [r3, #2]
    add     r3, r0, #176
    mov     r4, #40
    orr     r4, r4, #18432
    strh    r4, [r3, #0]
    mov     r4, #205
    orr     r4, r4, #31744
    strh    r4, [r3, #2]
    add     r3, r0, #184
    mov     r4, #40
    orr     r4, r4, #19712
    strh    r4, [r3, #0]
    mov     r4, #247
    orr     r4, r4, #17664
    strh    r4, [r3, #2]
    add     r3, r0, #192
    mov     r4, #40
    orr     r4, r4, #3840
    strh    r4, [r3, #0]
    mov     r4, #182
    orr     r4, r4, #56064
    strh    r4, [r3, #2]
    add     r3, r0, #200
    mov     r4, #40
    orr     r4, r4, #256
    strh    r4, [r3, #0]
    mov     r4, #4
    orr     r4, r4, #24832
    strh    r4, [r3, #2]
    add     r3, r0, #208
    mov     r4, #40
    orr     r4, r4, #17664
    strh    r4, [r3, #0]
    mov     r4, #11
    orr     r4, r4, #37632
    strh    r4, [r3, #2]
    add     r3, r0, #216
    mov     r4, #40
    orr     r4, r4, #34816
    strh    r4, [r3, #0]
    mov     r4, #119
    orr     r4, r4, #12800
    strh    r4, [r3, #2]
    add     r3, r0, #224
    mov     r4, #40
    orr     r4, r4, #3840
    strh    r4, [r3, #0]
    mov     r4, #184
    orr     r4, r4, #23296
    strh    r4, [r3, #2]
    add     r3, r0, #232
    mov     r4, #40
    orr     r4, r4, #35328
    strh    r4, [r3, #0]
    mov     r4, #226
    orr     r4, r4, #59648
    strh    r4, [r3, #2]
    add     r3, r0, #240
    mov     r4, #40
    orr     r4, r4, #18688
    strh    r4, [r3, #0]
    mov     r4, #145
    orr     r4, r4, #16128
    strh    r4, [r3, #2]
    add     r3, r0, #248
    mov     r4, #40
    orr     r4, r4, #1536
    strh    r4, [r3, #0]
    mov     r4, #148
    orr     r4, r4, #37120
    strh    r4, [r3, #2]
    add     r3, r0, #256
    mov     r4, #40
    orr     r4, r4, #33792
    strh    r4, [r3, #0]
    mov     r4, #219
    orr     r4, r4, #64768
    strh    r4, [r3, #2]
    add     r3, r0, #264
    mov     r4, #40
    orr     r4, r4, #1792
    strh    r4, [r3, #0]
    mov     r4, #216
    orr     r4, r4, #5120
    strh    r4, [r3, #2]
    add     r3, r0, #272
    mov     r4, #40
    orr     r4, r4, #16896
    strh    r4, [r3, #0]
    mov     r4, #134
    orr     r4, r4, #7424
    strh    r4, [r3, #2]
    add     r3, r0, #280
    mov     r4, #40
    orr     r4, r4, #34048
    strh    r4, [r3, #0]
    mov     r4, #82
    orr     r4, r4, #64768
    strh    r4, [r3, #2]
    add     r3, r0, #288
    mov     r4, #40
    strh    r4, [r3, #0]
    mov     r4, #115
    orr     r4, r4, #48640
    strh    r4, [r3, #2]
    add     r3, r0, #296
    mov     r4, #40
    orr     r4, r4, #16640
    strh    r4, [r3, #0]
    mov     r4, #81
    orr     r4, r4, #32768
    strh    r4, [r3, #2]
    add     r3, r0, #304
    mov     r4, #40
    orr     r4, r4, #512
    strh    r4, [r3, #0]
    mov     r4, #208
    orr     r4, r4, #28928
    strh    r4, [r3, #2]
    add     r3, r0, #312
    mov     r4, #40
    orr     r4, r4, #3584
    strh    r4, [r3, #0]
    mov     r4, #242
    orr     r4, r4, #13056
    strh    r4, [r3, #2]
    add     r3, r0, #320
    mov     r4, #40
    orr     r4, r4, #32768
    strh    r4, [r3, #0]
    mov     r4, #118
    orr     r4, r4, #63232
    strh    r4, [r3, #2]
    add     r3, r0, #328
    mov     r4, #40
    orr     r4, r4, #33536
    strh    r4, [r3, #0]
    mov     r4, #200
    orr     r4, r4, #58880
    strh    r4, [r3, #2]
    add     r3, r0, #336
    mov     r4, #40
    orr     r4, r4, #33536
    strh    r4, [r3, #0]
    mov     r4, #171
    orr     r4, r4, #28160
    strh    r4, [r3, #2]
    add     r3, r0, #344
    mov     r4, #40
    orr     r4, r4, #17664
    strh    r4, [r3, #0]
    mov     r4, #250
    orr     r4, r4, #43776
    strh    r4, [r3, #2]
    @ marker sprites: 8x8 opaque, x = 8*k
    mov     r2, #0
6:  add     r5, r2, #44
    add     r3, r0, r5, lsl #3
    mov     r4, #40
    strh    r4, [r3]
    mov     r4, r2, lsl #3
    strh    r4, [r3, #2]
    mov     r4, #0x100             @ tile 256
    strh    r4, [r3, #4]
    add     r2, r2, #1
    cmp     r2, #30
    blo     6b
    mov     r1, #0x1000
    orr     r1, r1, #0x40          @ 1D mapping
    strh    r1, [r12]
    mov     r1, #0
    strh    r1, [r12, #0x4C]
99: b       99b
