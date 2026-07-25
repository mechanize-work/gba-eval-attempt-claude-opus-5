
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
    orr     r4, r4, #16640
    strh    r4, [r3, #0]
    mov     r4, #120
    orr     r4, r4, #65024
    strh    r4, [r3, #2]
    add     r3, r0, #8
    mov     r4, #40
    orr     r4, r4, #3840
    strh    r4, [r3, #0]
    mov     r4, #96
    orr     r4, r4, #15872
    strh    r4, [r3, #2]
    add     r3, r0, #16
    mov     r4, #40
    orr     r4, r4, #36608
    strh    r4, [r3, #0]
    mov     r4, #2
    orr     r4, r4, #47104
    strh    r4, [r3, #2]
    add     r3, r0, #24
    mov     r4, #40
    orr     r4, r4, #16640
    strh    r4, [r3, #0]
    mov     r4, #31
    orr     r4, r4, #512
    strh    r4, [r3, #2]
    add     r3, r0, #32
    mov     r4, #40
    orr     r4, r4, #35840
    strh    r4, [r3, #0]
    mov     r4, #221
    orr     r4, r4, #13824
    strh    r4, [r3, #2]
    add     r3, r0, #40
    mov     r4, #40
    orr     r4, r4, #19712
    strh    r4, [r3, #0]
    mov     r4, #238
    orr     r4, r4, #27648
    strh    r4, [r3, #2]
    add     r3, r0, #48
    mov     r4, #40
    orr     r4, r4, #19712
    strh    r4, [r3, #0]
    mov     r4, #22
    orr     r4, r4, #13312
    strh    r4, [r3, #2]
    add     r3, r0, #56
    mov     r4, #40
    orr     r4, r4, #2304
    strh    r4, [r3, #0]
    mov     r4, #84
    orr     r4, r4, #30464
    strh    r4, [r3, #2]
    add     r3, r0, #64
    mov     r4, #40
    orr     r4, r4, #35328
    strh    r4, [r3, #0]
    mov     r4, #255
    orr     r4, r4, #13056
    strh    r4, [r3, #2]
    add     r3, r0, #72
    mov     r4, #40
    orr     r4, r4, #34560
    strh    r4, [r3, #0]
    mov     r4, #157
    orr     r4, r4, #29952
    strh    r4, [r3, #2]
    add     r3, r0, #80
    mov     r4, #40
    orr     r4, r4, #2560
    strh    r4, [r3, #0]
    mov     r4, #193
    orr     r4, r4, #19712
    strh    r4, [r3, #2]
    add     r3, r0, #88
    mov     r4, #40
    orr     r4, r4, #19200
    strh    r4, [r3, #0]
    mov     r4, #30
    orr     r4, r4, #15360
    strh    r4, [r3, #2]
    add     r3, r0, #96
    mov     r4, #40
    orr     r4, r4, #36352
    strh    r4, [r3, #0]
    mov     r4, #174
    orr     r4, r4, #21504
    strh    r4, [r3, #2]
    add     r3, r0, #104
    mov     r4, #40
    orr     r4, r4, #33792
    strh    r4, [r3, #0]
    mov     r4, #237
    orr     r4, r4, #45568
    strh    r4, [r3, #2]
    add     r3, r0, #112
    mov     r4, #40
    orr     r4, r4, #19968
    strh    r4, [r3, #0]
    mov     r4, #5
    orr     r4, r4, #28672
    strh    r4, [r3, #2]
    add     r3, r0, #120
    mov     r4, #40
    orr     r4, r4, #3328
    strh    r4, [r3, #0]
    mov     r4, #236
    orr     r4, r4, #28416
    strh    r4, [r3, #2]
    add     r3, r0, #128
    mov     r4, #40
    orr     r4, r4, #20224
    strh    r4, [r3, #0]
    mov     r4, #168
    orr     r4, r4, #11520
    strh    r4, [r3, #2]
    add     r3, r0, #136
    mov     r4, #40
    orr     r4, r4, #36352
    strh    r4, [r3, #0]
    mov     r4, #28
    orr     r4, r4, #23552
    strh    r4, [r3, #2]
    add     r3, r0, #144
    mov     r4, #40
    orr     r4, r4, #33024
    strh    r4, [r3, #0]
    mov     r4, #5
    orr     r4, r4, #1280
    strh    r4, [r3, #2]
    add     r3, r0, #152
    mov     r4, #40
    orr     r4, r4, #16384
    strh    r4, [r3, #0]
    mov     r4, #14
    orr     r4, r4, #25088
    strh    r4, [r3, #2]
    add     r3, r0, #160
    mov     r4, #40
    orr     r4, r4, #33280
    strh    r4, [r3, #0]
    mov     r4, #189
    orr     r4, r4, #44032
    strh    r4, [r3, #2]
    add     r3, r0, #168
    mov     r4, #40
    orr     r4, r4, #1024
    strh    r4, [r3, #0]
    mov     r4, #5
    orr     r4, r4, #38144
    strh    r4, [r3, #2]
    add     r3, r0, #176
    mov     r4, #40
    orr     r4, r4, #36352
    strh    r4, [r3, #0]
    mov     r4, #73
    orr     r4, r4, #65280
    strh    r4, [r3, #2]
    add     r3, r0, #184
    mov     r4, #40
    orr     r4, r4, #16384
    strh    r4, [r3, #0]
    mov     r4, #139
    orr     r4, r4, #60160
    strh    r4, [r3, #2]
    add     r3, r0, #192
    mov     r4, #40
    orr     r4, r4, #2304
    strh    r4, [r3, #0]
    mov     r4, #3
    orr     r4, r4, #56064
    strh    r4, [r3, #2]
    add     r3, r0, #200
    mov     r4, #40
    orr     r4, r4, #1024
    strh    r4, [r3, #0]
    mov     r4, #150
    orr     r4, r4, #4864
    strh    r4, [r3, #2]
    add     r3, r0, #208
    mov     r4, #40
    orr     r4, r4, #36096
    strh    r4, [r3, #0]
    mov     r4, #180
    orr     r4, r4, #56576
    strh    r4, [r3, #2]
    add     r3, r0, #216
    mov     r4, #40
    orr     r4, r4, #16640
    strh    r4, [r3, #0]
    mov     r4, #72
    orr     r4, r4, #14080
    strh    r4, [r3, #2]
    add     r3, r0, #224
    mov     r4, #40
    orr     r4, r4, #1536
    strh    r4, [r3, #0]
    mov     r4, #48
    orr     r4, r4, #9728
    strh    r4, [r3, #2]
    add     r3, r0, #232
    mov     r4, #40
    orr     r4, r4, #18432
    strh    r4, [r3, #0]
    mov     r4, #162
    orr     r4, r4, #46080
    strh    r4, [r3, #2]
    add     r3, r0, #240
    mov     r4, #40
    orr     r4, r4, #33024
    strh    r4, [r3, #0]
    mov     r4, #38
    orr     r4, r4, #55808
    strh    r4, [r3, #2]
    add     r3, r0, #248
    mov     r4, #40
    orr     r4, r4, #16640
    strh    r4, [r3, #0]
    mov     r4, #205
    orr     r4, r4, #11264
    strh    r4, [r3, #2]
    add     r3, r0, #256
    mov     r4, #40
    orr     r4, r4, #36096
    strh    r4, [r3, #0]
    mov     r4, #198
    orr     r4, r4, #15872
    strh    r4, [r3, #2]
    add     r3, r0, #264
    mov     r4, #40
    orr     r4, r4, #35584
    strh    r4, [r3, #0]
    mov     r4, #255
    orr     r4, r4, #33536
    strh    r4, [r3, #2]
    add     r3, r0, #272
    mov     r4, #40
    orr     r4, r4, #2816
    strh    r4, [r3, #0]
    mov     r4, #160
    orr     r4, r4, #38912
    strh    r4, [r3, #2]
    add     r3, r0, #280
    mov     r4, #40
    orr     r4, r4, #18688
    strh    r4, [r3, #0]
    mov     r4, #218
    orr     r4, r4, #8704
    strh    r4, [r3, #2]
    add     r3, r0, #288
    mov     r4, #40
    orr     r4, r4, #35584
    strh    r4, [r3, #0]
    mov     r4, #240
    orr     r4, r4, #7936
    strh    r4, [r3, #2]
    add     r3, r0, #296
    mov     r4, #40
    strh    r4, [r3, #0]
    mov     r4, #173
    orr     r4, r4, #21504
    strh    r4, [r3, #2]
    add     r3, r0, #304
    mov     r4, #40
    orr     r4, r4, #35328
    strh    r4, [r3, #0]
    mov     r4, #5
    orr     r4, r4, #44800
    strh    r4, [r3, #2]
    add     r3, r0, #312
    mov     r4, #40
    orr     r4, r4, #16896
    strh    r4, [r3, #0]
    mov     r4, #240
    orr     r4, r4, #32256
    strh    r4, [r3, #2]
    add     r3, r0, #320
    mov     r4, #40
    orr     r4, r4, #2048
    strh    r4, [r3, #0]
    mov     r4, #160
    orr     r4, r4, #51456
    strh    r4, [r3, #2]
    add     r3, r0, #328
    mov     r4, #40
    orr     r4, r4, #17664
    strh    r4, [r3, #0]
    mov     r4, #117
    orr     r4, r4, #12288
    strh    r4, [r3, #2]
    add     r3, r0, #336
    mov     r4, #40
    orr     r4, r4, #16640
    strh    r4, [r3, #0]
    mov     r4, #117
    orr     r4, r4, #9472
    strh    r4, [r3, #2]
    add     r3, r0, #344
    mov     r4, #40
    orr     r4, r4, #2816
    strh    r4, [r3, #0]
    mov     r4, #46
    orr     r4, r4, #9216
    strh    r4, [r3, #2]
    add     r3, r0, #352
    mov     r4, #40
    orr     r4, r4, #16384
    strh    r4, [r3, #0]
    mov     r4, #117
    orr     r4, r4, #17408
    strh    r4, [r3, #2]
    add     r3, r0, #360
    mov     r4, #40
    orr     r4, r4, #3328
    strh    r4, [r3, #0]
    mov     r4, #118
    orr     r4, r4, #30720
    strh    r4, [r3, #2]
    add     r3, r0, #368
    mov     r4, #40
    orr     r4, r4, #34048
    strh    r4, [r3, #0]
    mov     r4, #105
    orr     r4, r4, #62976
    strh    r4, [r3, #2]
    add     r3, r0, #376
    mov     r4, #40
    orr     r4, r4, #35328
    strh    r4, [r3, #0]
    mov     r4, #232
    orr     r4, r4, #10496
    strh    r4, [r3, #2]
    add     r3, r0, #384
    mov     r4, #40
    orr     r4, r4, #2304
    strh    r4, [r3, #0]
    mov     r4, #27
    orr     r4, r4, #32768
    strh    r4, [r3, #2]
    add     r3, r0, #392
    mov     r4, #40
    orr     r4, r4, #19968
    strh    r4, [r3, #0]
    mov     r4, #64
    orr     r4, r4, #13056
    strh    r4, [r3, #2]
    add     r3, r0, #400
    mov     r4, #40
    orr     r4, r4, #34816
    strh    r4, [r3, #0]
    mov     r4, #210
    orr     r4, r4, #36608
    strh    r4, [r3, #2]
    add     r3, r0, #408
    mov     r4, #40
    orr     r4, r4, #36096
    strh    r4, [r3, #0]
    mov     r4, #108
    orr     r4, r4, #24832
    strh    r4, [r3, #2]
    @ marker sprites: 8x8 opaque, x = 8*k
    mov     r2, #0
6:  add     r5, r2, #52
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
