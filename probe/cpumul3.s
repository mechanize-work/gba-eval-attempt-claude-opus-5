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

    mov     r0, #109
    orr     r0, r0, #9472
    orr     r0, r0, #13565952
    orr     r0, r0, #1929379840
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #76
    orr     r0, r0, #18688
    orr     r0, r0, #10551296
    orr     r0, r0, #3707764736
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #39
    orr     r0, r0, #15872
    orr     r0, r0, #5046272
    orr     r0, r0, #2399141888
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #171
    orr     r0, r0, #24320
    orr     r0, r0, #5963776
    orr     r0, r0, #3674210304
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #141
    orr     r0, r0, #4096
    orr     r0, r0, #10027008
    orr     r0, r0, #3959422976
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #5
    orr     r0, r0, #59392
    orr     r0, r0, #16580608
    orr     r0, r0, #3338665984
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #193
    orr     r0, r0, #55040
    orr     r0, r0, #3407872
    orr     r0, r0, #1996488704
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #118
    orr     r0, r0, #18432
    orr     r0, r0, #11206656
    orr     r0, r0, #1929379840
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #189
    orr     r0, r0, #57856
    orr     r0, r0, #65536
    orr     r0, r0, #2181038080
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #80
    orr     r0, r0, #17664
    orr     r0, r0, #14942208
    orr     r0, r0, #3657433088
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #50
    orr     r0, r0, #55808
    orr     r0, r0, #6160384
    orr     r0, r0, #2516582400
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #121
    orr     r0, r0, #27392
    orr     r0, r0, #10289152
    orr     r0, r0, #805306368
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #58880
    orr     r0, r0, #4521984
    orr     r0, r0, #788529152
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #41
    orr     r0, r0, #26880
    orr     r0, r0, #13369344
    orr     r0, r0, #3439329280
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #194
    orr     r0, r0, #28928
    orr     r0, r0, #786432
    orr     r0, r0, #2197815296
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #134
    orr     r0, r0, #40448
    orr     r0, r0, #13303808
    orr     r0, r0, #2030043136
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #121
    orr     r0, r0, #65024
    orr     r0, r0, #4128768
    orr     r0, r0, #2701131776
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #237
    orr     r0, r0, #26368
    orr     r0, r0, #2883584
    orr     r0, r0, #2634022912
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #83
    orr     r0, r0, #34816
    orr     r0, r0, #3405774848
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #37
    orr     r0, r0, #5120
    orr     r0, r0, #11075584
    orr     r0, r0, #788529152
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #147
    orr     r0, r0, #30976
    orr     r0, r0, #1572864
    orr     r0, r0, #402653184
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #198
    orr     r0, r0, #60672
    orr     r0, r0, #5439488
    orr     r0, r0, #1912602624
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #129
    orr     r0, r0, #46080
    orr     r0, r0, #11206656
    orr     r0, r0, #1291845632
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #156
    orr     r0, r0, #44800
    orr     r0, r0, #4980736
    orr     r0, r0, #603979776
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #37
    orr     r0, r0, #12032
    orr     r0, r0, #3538944
    orr     r0, r0, #385875968
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #95
    orr     r0, r0, #53504
    orr     r0, r0, #15138816
    orr     r0, r0, #2298478592
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #63
    orr     r0, r0, #56576
    orr     r0, r0, #4456448
    orr     r0, r0, #3472883712
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #192
    orr     r0, r0, #63744
    orr     r0, r0, #15663104
    orr     r0, r0, #3808428032
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #39
    orr     r0, r0, #12032
    orr     r0, r0, #8716288
    orr     r0, r0, #2969567232
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #98
    orr     r0, r0, #32512
    orr     r0, r0, #7012352
    orr     r0, r0, #2717908992
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #103
    orr     r0, r0, #43776
    orr     r0, r0, #12058624
    orr     r0, r0, #167772160
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #203
    orr     r0, r0, #34304
    orr     r0, r0, #7208960
    orr     r0, r0, #2550136832
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #52
    orr     r1, r1, #1792
    orr     r1, r1, #7405568
    orr     r1, r1, #4211081216
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #114
    orr     r1, r1, #48384
    orr     r1, r1, #6946816
    orr     r1, r1, #1694498816
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #184
    orr     r1, r1, #23808
    orr     r1, r1, #16384000
    orr     r1, r1, #4127195136
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #170
    orr     r1, r1, #30720
    orr     r1, r1, #16187392
    orr     r1, r1, #1929379840
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #150
    orr     r1, r1, #30464
    orr     r1, r1, #6750208
    orr     r1, r1, #2801795072
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #83
    orr     r1, r1, #38656
    orr     r1, r1, #2686976
    orr     r1, r1, #3170893824
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #126
    orr     r1, r1, #33792
    orr     r1, r1, #9764864
    orr     r1, r1, #2634022912
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #56
    orr     r1, r1, #3328
    orr     r1, r1, #7012352
    orr     r1, r1, #2785017856
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #103
    orr     r1, r1, #34816
    orr     r1, r1, #5308416
    orr     r1, r1, #671088640
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #166
    orr     r1, r1, #22528
    orr     r1, r1, #8716288
    orr     r1, r1, #2667577344
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #132
    orr     r1, r1, #5632
    orr     r1, r1, #14090240
    orr     r1, r1, #50331648
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #208
    orr     r1, r1, #25856
    orr     r1, r1, #15335424
    orr     r1, r1, #3556769792
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #182
    orr     r1, r1, #65024
    orr     r1, r1, #4390912
    orr     r1, r1, #2264924160
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #139
    orr     r1, r1, #37632
    orr     r1, r1, #2818048
    orr     r1, r1, #268435456
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #211
    orr     r1, r1, #48384
    orr     r1, r1, #4063232
    orr     r1, r1, #251658240
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #101
    orr     r1, r1, #35328
    orr     r1, r1, #2097152
    orr     r1, r1, #150994944
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #11
    orr     r1, r1, #32000
    orr     r1, r1, #11599872
    orr     r1, r1, #805306368
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #143
    orr     r1, r1, #11008
    orr     r1, r1, #2818048
    orr     r1, r1, #3774873600
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #56
    orr     r1, r1, #64000
    orr     r1, r1, #15663104
    orr     r1, r1, #1023410176
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #37
    orr     r1, r1, #37376
    orr     r1, r1, #8388608
    orr     r1, r1, #2566914048
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #20
    orr     r1, r1, #32256
    orr     r1, r1, #11730944
    orr     r1, r1, #117440512
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #192
    orr     r1, r1, #7168
    orr     r1, r1, #3276800
    orr     r1, r1, #3338665984
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #174
    orr     r1, r1, #26624
    orr     r1, r1, #12845056
    orr     r1, r1, #1979711488
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #19
    orr     r1, r1, #62976
    orr     r1, r1, #8847360
    orr     r1, r1, #1392508928
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #184
    orr     r1, r1, #42240
    orr     r1, r1, #12976128
    orr     r1, r1, #1879048192
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #35
    orr     r1, r1, #7680
    orr     r1, r1, #4784128
    orr     r1, r1, #2533359616
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #237
    orr     r1, r1, #19712
    orr     r1, r1, #11075584
    orr     r1, r1, #3607101440
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #234
    orr     r1, r1, #37888
    orr     r1, r1, #838860800
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #96
    orr     r1, r1, #20736
    orr     r1, r1, #15007744
    orr     r1, r1, #2214592512
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #70
    orr     r1, r1, #13056
    orr     r1, r1, #13631488
    orr     r1, r1, #989855744
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #77
    orr     r1, r1, #10240
    orr     r1, r1, #15335424
    orr     r1, r1, #2734686208
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #116
    orr     r1, r1, #33792
    orr     r1, r1, #5046272
    orr     r1, r1, #1258291200
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #41
    orr     r0, r0, #8704
    orr     r0, r0, #15794176
    orr     r0, r0, #2130706432
    mov     r1, #166
    orr     r1, r1, #3584
    orr     r1, r1, #2949120
    orr     r1, r1, #16777216
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #239
    orr     r0, r0, #18944
    orr     r0, r0, #9830400
    orr     r0, r0, #2835349504
    mov     r1, #223
    orr     r1, r1, #53760
    orr     r1, r1, #12648448
    orr     r1, r1, #352321536
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #55
    orr     r0, r0, #37376
    orr     r0, r0, #1245184
    orr     r0, r0, #1962934272
    mov     r1, #144
    orr     r1, r1, #5120
    orr     r1, r1, #10551296
    orr     r1, r1, #2801795072
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #28
    orr     r0, r0, #44800
    orr     r0, r0, #3473408
    orr     r0, r0, #1191182336
    mov     r1, #178
    orr     r1, r1, #42496
    orr     r1, r1, #2228224
    orr     r1, r1, #1744830464
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #137
    orr     r0, r0, #25856
    orr     r0, r0, #6684672
    orr     r0, r0, #4278190080
    mov     r1, #218
    orr     r1, r1, #57600
    orr     r1, r1, #2031616
    orr     r1, r1, #2365587456
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #178
    orr     r0, r0, #42240
    orr     r0, r0, #15007744
    orr     r0, r0, #4261412864
    mov     r1, #63
    orr     r1, r1, #60416
    orr     r1, r1, #8519680
    orr     r1, r1, #3992977408
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #218
    orr     r0, r0, #23808
    orr     r0, r0, #1572864
    orr     r0, r0, #3607101440
    mov     r1, #170
    orr     r1, r1, #53760
    orr     r1, r1, #4980736
    orr     r1, r1, #352321536
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #252
    orr     r0, r0, #512
    orr     r0, r0, #3342336
    orr     r0, r0, #3036676096
    mov     r1, #167
    orr     r1, r1, #52224
    orr     r1, r1, #327680
    orr     r1, r1, #1090519040
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #252
    orr     r0, r0, #256
    orr     r0, r0, #11927552
    orr     r0, r0, #1342177280
    mov     r1, #194
    orr     r1, r1, #41472
    orr     r1, r1, #720896
    orr     r1, r1, #3254779904
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #102
    orr     r0, r0, #25088
    orr     r0, r0, #13303808
    orr     r0, r0, #973078528
    mov     r1, #122
    orr     r1, r1, #26624
    orr     r1, r1, #4980736
    orr     r1, r1, #2197815296
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #176
    orr     r0, r0, #34048
    orr     r0, r0, #16646144
    orr     r0, r0, #1224736768
    mov     r1, #90
    orr     r1, r1, #53760
    orr     r1, r1, #10289152
    orr     r1, r1, #117440512
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #192
    orr     r0, r0, #10752
    orr     r0, r0, #16384000
    orr     r0, r0, #285212672
    mov     r1, #79
    orr     r1, r1, #5888
    orr     r1, r1, #2752512
    orr     r1, r1, #2415919104
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #112
    orr     r0, r0, #28928
    orr     r0, r0, #2818048
    orr     r0, r0, #3288334336
    mov     r1, #46
    orr     r1, r1, #6400
    orr     r1, r1, #10551296
    orr     r1, r1, #452984832
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #17
    orr     r0, r0, #39424
    orr     r0, r0, #8388608
    orr     r0, r0, #1711276032
    mov     r1, #228
    orr     r1, r1, #64256
    orr     r1, r1, #9961472
    orr     r1, r1, #452984832
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #92
    orr     r0, r0, #46080
    orr     r0, r0, #12124160
    orr     r0, r0, #3623878656
    mov     r1, #179
    orr     r1, r1, #39936
    orr     r1, r1, #7864320
    orr     r1, r1, #1241513984
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #26
    orr     r0, r0, #36096
    orr     r0, r0, #15859712
    orr     r0, r0, #1644167168
    mov     r1, #170
    orr     r1, r1, #35328
    orr     r1, r1, #1769472
    orr     r1, r1, #285212672
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #29
    orr     r0, r0, #17408
    orr     r0, r0, #4325376
    orr     r0, r0, #4110417920
    mov     r1, #5
    orr     r1, r1, #61184
    orr     r1, r1, #5373952
    orr     r1, r1, #67108864
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #21
    orr     r0, r0, #19200
    orr     r0, r0, #15269888
    orr     r0, r0, #3623878656
    mov     r1, #238
    orr     r1, r1, #28672
    orr     r1, r1, #5570560
    orr     r1, r1, #2936012800
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #130
    orr     r0, r0, #46592
    orr     r0, r0, #2293760
    mov     r1, #223
    orr     r1, r1, #2816
    orr     r1, r1, #11010048
    orr     r1, r1, #905969664
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #84
    orr     r0, r0, #2560
    orr     r0, r0, #11534336
    orr     r0, r0, #889192448
    mov     r1, #65
    orr     r1, r1, #41472
    orr     r1, r1, #5373952
    orr     r1, r1, #3976200192
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #223
    orr     r0, r0, #37888
    orr     r0, r0, #458752
    orr     r0, r0, #3909091328
    mov     r1, #114
    orr     r1, r1, #768
    orr     r1, r1, #6619136
    orr     r1, r1, #218103808
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #8
    orr     r0, r0, #5632
    orr     r0, r0, #5308416
    orr     r0, r0, #2013265920
    mov     r1, #69
    orr     r1, r1, #23296
    orr     r1, r1, #1966080
    orr     r1, r1, #1610612736
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #169
    orr     r0, r0, #52480
    orr     r0, r0, #16252928
    orr     r0, r0, #4194304000
    mov     r1, #29
    orr     r1, r1, #27136
    orr     r1, r1, #7995392
    orr     r1, r1, #3036676096
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #203
    orr     r0, r0, #39424
    orr     r0, r0, #12386304
    orr     r0, r0, #1694498816
    mov     r1, #15
    orr     r1, r1, #29440
    orr     r1, r1, #7798784
    orr     r1, r1, #1795162112
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #20
    orr     r0, r0, #41984
    orr     r0, r0, #11665408
    orr     r0, r0, #301989888
    mov     r1, #14
    orr     r1, r1, #14336
    orr     r1, r1, #16056320
    orr     r1, r1, #2415919104
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    orr     r0, r0, #62720
    orr     r0, r0, #2293760
    orr     r0, r0, #2701131776
    mov     r1, #221
    orr     r1, r1, #16128
    orr     r1, r1, #13631488
    orr     r1, r1, #838860800
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #207
    orr     r0, r0, #31744
    orr     r0, r0, #4980736
    orr     r0, r0, #3338665984
    mov     r1, #242
    orr     r1, r1, #55296
    orr     r1, r1, #12976128
    orr     r1, r1, #2885681152
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #88
    orr     r0, r0, #768
    orr     r0, r0, #1048576
    orr     r0, r0, #1157627904
    mov     r1, #237
    orr     r1, r1, #39680
    orr     r1, r1, #4063232
    orr     r1, r1, #1442840576
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #19
    orr     r0, r0, #5376
    orr     r0, r0, #5177344
    orr     r0, r0, #369098752
    mov     r1, #62
    orr     r1, r1, #28416
    orr     r1, r1, #11206656
    orr     r1, r1, #1325400064
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #241
    orr     r0, r0, #21504
    orr     r0, r0, #2359296
    orr     r0, r0, #1426063360
    mov     r1, #129
    orr     r1, r1, #54784
    orr     r1, r1, #14680064
    orr     r1, r1, #50331648
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #45568
    orr     r0, r0, #13434880
    orr     r0, r0, #4127195136
    mov     r1, #216
    orr     r1, r1, #6144
    orr     r1, r1, #16318464
    orr     r1, r1, #1744830464
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
    RECF
    mov     r0, #100
    orr     r0, r0, #61696
    orr     r0, r0, #917504
    orr     r0, r0, #3254779904
    mov     r1, #77
    orr     r1, r1, #48896
    orr     r1, r1, #4128768
    orr     r1, r1, #3959422976
    msr     cpsr_f, #0x00000000
    muls    r2, r0, r1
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
