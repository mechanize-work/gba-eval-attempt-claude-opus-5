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

.macro REC reg
    str     \reg, [r11], #4
    add     r12, r12, #1
.endm
.macro RECF
    mrs     r9, cpsr
    and     r9, r9, #0xF0000000
    REC     r9
.endm

    mov     r0, #12
    orr     r0, r0, #63488
    orr     r0, r0, #12779520
    orr     r0, r0, #3959422976
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #174
    orr     r0, r0, #40704
    orr     r0, r0, #8716288
    orr     r0, r0, #3338665984
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #15
    orr     r0, r0, #54272
    orr     r0, r0, #14090240
    orr     r0, r0, #4060086272
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #45
    orr     r0, r0, #64000
    orr     r0, r0, #3604480
    orr     r0, r0, #1241513984
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #230
    orr     r0, r0, #33280
    orr     r0, r0, #7733248
    orr     r0, r0, #3825205248
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #220
    orr     r0, r0, #29952
    orr     r0, r0, #6488064
    orr     r0, r0, #3556769792
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #216
    orr     r0, r0, #37632
    orr     r0, r0, #6488064
    orr     r0, r0, #352321536
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #218
    orr     r0, r0, #8448
    orr     r0, r0, #6225920
    orr     r0, r0, #67108864
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #167
    orr     r0, r0, #6144
    orr     r0, r0, #9371648
    orr     r0, r0, #2533359616
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #250
    orr     r0, r0, #50176
    orr     r0, r0, #8781824
    orr     r0, r0, #1308622848
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #201
    orr     r0, r0, #46336
    orr     r0, r0, #7995392
    orr     r0, r0, #1811939328
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #192
    orr     r0, r0, #17408
    orr     r0, r0, #1179648
    orr     r0, r0, #1627389952
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #14
    orr     r0, r0, #55552
    orr     r0, r0, #11730944
    orr     r0, r0, #2264924160
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #236
    orr     r0, r0, #7680
    orr     r0, r0, #11206656
    orr     r0, r0, #1526726656
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #146
    orr     r0, r0, #34816
    orr     r0, r0, #5963776
    orr     r0, r0, #553648128
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #158
    orr     r0, r0, #9216
    orr     r0, r0, #14155776
    orr     r0, r0, #3103784960
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #195
    orr     r0, r0, #47360
    orr     r0, r0, #2490368
    orr     r0, r0, #822083584
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #148
    orr     r0, r0, #9216
    orr     r0, r0, #7536640
    orr     r0, r0, #1140850688
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #227
    orr     r0, r0, #37376
    orr     r0, r0, #13565952
    orr     r0, r0, #1895825408
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #136
    orr     r0, r0, #31488
    orr     r0, r0, #10092544
    orr     r0, r0, #50331648
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #254
    orr     r0, r0, #1280
    orr     r0, r0, #9830400
    orr     r0, r0, #939524096
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #118
    orr     r0, r0, #55040
    orr     r0, r0, #12713984
    orr     r0, r0, #2650800128
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #43
    orr     r0, r0, #2560
    orr     r0, r0, #8192000
    orr     r0, r0, #1946157056
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #10
    orr     r0, r0, #3840
    orr     r0, r0, #13828096
    orr     r0, r0, #3858759680
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #206
    orr     r1, r1, #8192
    orr     r1, r1, #5701632
    orr     r1, r1, #100663296
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #39
    orr     r1, r1, #16128
    orr     r1, r1, #1835008
    orr     r1, r1, #452984832
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #92
    orr     r1, r1, #18944
    orr     r1, r1, #16056320
    orr     r1, r1, #352321536
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #197
    orr     r1, r1, #52224
    orr     r1, r1, #3407872
    orr     r1, r1, #4211081216
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #233
    orr     r1, r1, #6144
    orr     r1, r1, #12779520
    orr     r1, r1, #3036676096
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #209
    orr     r1, r1, #46592
    orr     r1, r1, #9175040
    orr     r1, r1, #2130706432
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #214
    orr     r1, r1, #60928
    orr     r1, r1, #14024704
    orr     r1, r1, #1795162112
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #126
    orr     r1, r1, #10752
    orr     r1, r1, #196608
    orr     r1, r1, #83886080
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #3
    orr     r1, r1, #64000
    orr     r1, r1, #3866624
    orr     r1, r1, #2197815296
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #229
    orr     r1, r1, #46080
    orr     r1, r1, #11403264
    orr     r1, r1, #2684354560
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #74
    orr     r1, r1, #8192
    orr     r1, r1, #16056320
    orr     r1, r1, #3137339392
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #211
    orr     r1, r1, #17408
    orr     r1, r1, #6881280
    orr     r1, r1, #1845493760
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #110
    orr     r1, r1, #12032
    orr     r1, r1, #15138816
    orr     r1, r1, #1526726656
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #213
    orr     r1, r1, #30208
    orr     r1, r1, #5308416
    orr     r1, r1, #3305111552
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #208
    orr     r1, r1, #58368
    orr     r1, r1, #12255232
    orr     r1, r1, #234881024
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #81
    orr     r1, r1, #62464
    orr     r1, r1, #10682368
    orr     r1, r1, #872415232
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #113
    orr     r1, r1, #25856
    orr     r1, r1, #7929856
    orr     r1, r1, #3355443200
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #1
    orr     r1, r1, #3584
    orr     r1, r1, #655360
    orr     r1, r1, #150994944
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #255
    orr     r1, r1, #51968
    orr     r1, r1, #13631488
    orr     r1, r1, #2516582400
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #48
    orr     r1, r1, #46336
    orr     r1, r1, #8192000
    orr     r1, r1, #1577058304
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #180
    orr     r1, r1, #63232
    orr     r1, r1, #7077888
    orr     r1, r1, #2818572288
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #19
    orr     r1, r1, #42240
    orr     r1, r1, #196608
    orr     r1, r1, #738197504
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #218
    orr     r1, r1, #19200
    orr     r1, r1, #16318464
    orr     r1, r1, #2650800128
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #90
    orr     r1, r1, #48640
    orr     r1, r1, #5111808
    orr     r1, r1, #922746880
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #150
    orr     r3, r3, #6656
    orr     r3, r3, #8519680
    orr     r3, r3, #4160749568
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #151
    orr     r3, r3, #49664
    orr     r3, r3, #3538944
    orr     r3, r3, #3154116608
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #109
    orr     r3, r3, #63488
    orr     r3, r3, #14614528
    orr     r3, r3, #1543503872
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #147
    orr     r3, r3, #36352
    orr     r3, r3, #12976128
    orr     r3, r3, #2415919104
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #23
    orr     r3, r3, #24576
    orr     r3, r3, #8454144
    orr     r3, r3, #3254779904
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #253
    orr     r3, r3, #24576
    orr     r3, r3, #3276800
    orr     r3, r3, #3690987520
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #233
    orr     r3, r3, #3840
    orr     r3, r3, #6422528
    orr     r3, r3, #1577058304
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #131
    orr     r3, r3, #42496
    orr     r3, r3, #15925248
    orr     r3, r3, #4143972352
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #111
    orr     r3, r3, #43008
    orr     r3, r3, #7405568
    orr     r3, r3, #2449473536
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #14
    orr     r3, r3, #37376
    orr     r3, r3, #65536
    orr     r3, r3, #1207959552
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #220
    orr     r3, r3, #41216
    orr     r3, r3, #1572864
    orr     r3, r3, #2835349504
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #18
    orr     r3, r3, #3584
    orr     r3, r3, #8454144
    orr     r3, r3, #4177526784
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #149
    orr     r3, r3, #61184
    orr     r3, r3, #8060928
    orr     r3, r3, #1342177280
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #3
    orr     r3, r3, #12032
    orr     r3, r3, #11468800
    orr     r3, r3, #2449473536
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #113
    orr     r3, r3, #52480
    orr     r3, r3, #15859712
    orr     r3, r3, #352321536
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #193
    orr     r3, r3, #23552
    orr     r3, r3, #7602176
    orr     r3, r3, #3489660928
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #211
    orr     r3, r3, #27136
    orr     r3, r3, #6029312
    orr     r3, r3, #2030043136
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #16
    orr     r3, r3, #17920
    orr     r3, r3, #7929856
    orr     r3, r3, #754974720
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #64
    orr     r3, r3, #13824
    orr     r3, r3, #13172736
    orr     r3, r3, #3070230528
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #188
    orr     r3, r3, #26368
    orr     r3, r3, #11206656
    orr     r3, r3, #2063597568
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #104
    orr     r3, r3, #12800
    orr     r3, r3, #3276800
    orr     r3, r3, #2533359616
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #30
    orr     r3, r3, #8448
    orr     r3, r3, #10420224
    orr     r3, r3, #3388997632
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #123
    orr     r3, r3, #12032
    orr     r3, r3, #9175040
    orr     r3, r3, #1912602624
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r3, #3
    orr     r3, r3, #17408
    orr     r3, r3, #16515072
    orr     r3, r3, #2885681152
    msr     cpsr_f, #0x00000000
    mlas    r2, r0, r1, r3
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #150
    orr     r4, r4, #6656
    orr     r4, r4, #8519680
    orr     r4, r4, #4160749568
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #151
    orr     r4, r4, #49664
    orr     r4, r4, #3538944
    orr     r4, r4, #3154116608
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #109
    orr     r4, r4, #63488
    orr     r4, r4, #14614528
    orr     r4, r4, #1543503872
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #147
    orr     r4, r4, #36352
    orr     r4, r4, #12976128
    orr     r4, r4, #2415919104
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #23
    orr     r4, r4, #24576
    orr     r4, r4, #8454144
    orr     r4, r4, #3254779904
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #253
    orr     r4, r4, #24576
    orr     r4, r4, #3276800
    orr     r4, r4, #3690987520
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #233
    orr     r4, r4, #3840
    orr     r4, r4, #6422528
    orr     r4, r4, #1577058304
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #131
    orr     r4, r4, #42496
    orr     r4, r4, #15925248
    orr     r4, r4, #4143972352
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #111
    orr     r4, r4, #43008
    orr     r4, r4, #7405568
    orr     r4, r4, #2449473536
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #14
    orr     r4, r4, #37376
    orr     r4, r4, #65536
    orr     r4, r4, #1207959552
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #220
    orr     r4, r4, #41216
    orr     r4, r4, #1572864
    orr     r4, r4, #2835349504
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #18
    orr     r4, r4, #3584
    orr     r4, r4, #8454144
    orr     r4, r4, #4177526784
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #149
    orr     r4, r4, #61184
    orr     r4, r4, #8060928
    orr     r4, r4, #1342177280
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #3
    orr     r4, r4, #12032
    orr     r4, r4, #11468800
    orr     r4, r4, #2449473536
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #113
    orr     r4, r4, #52480
    orr     r4, r4, #15859712
    orr     r4, r4, #352321536
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #193
    orr     r4, r4, #23552
    orr     r4, r4, #7602176
    orr     r4, r4, #3489660928
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #211
    orr     r4, r4, #27136
    orr     r4, r4, #6029312
    orr     r4, r4, #2030043136
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #16
    orr     r4, r4, #17920
    orr     r4, r4, #7929856
    orr     r4, r4, #754974720
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #64
    orr     r4, r4, #13824
    orr     r4, r4, #13172736
    orr     r4, r4, #3070230528
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #188
    orr     r4, r4, #26368
    orr     r4, r4, #11206656
    orr     r4, r4, #2063597568
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #104
    orr     r4, r4, #12800
    orr     r4, r4, #3276800
    orr     r4, r4, #2533359616
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #30
    orr     r4, r4, #8448
    orr     r4, r4, #10420224
    orr     r4, r4, #3388997632
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #123
    orr     r4, r4, #12032
    orr     r4, r4, #9175040
    orr     r4, r4, #1912602624
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #3
    orr     r4, r4, #17408
    orr     r4, r4, #16515072
    orr     r4, r4, #2885681152
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    b       render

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
