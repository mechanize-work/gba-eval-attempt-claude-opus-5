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

    mov     r0, #56
    orr     r0, r0, #46080
    orr     r0, r0, #15073280
    orr     r0, r0, #1375731712
    mov     r1, #228
    orr     r1, r1, #19712
    orr     r1, r1, #10944512
    orr     r1, r1, #4060086272
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #55
    orr     r0, r0, #3328
    orr     r0, r0, #10354688
    orr     r0, r0, #637534208
    mov     r1, #14
    orr     r1, r1, #9984
    orr     r1, r1, #1245184
    orr     r1, r1, #1694498816
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #80
    orr     r0, r0, #41984
    orr     r0, r0, #10682368
    orr     r0, r0, #2785017856
    mov     r1, #208
    orr     r1, r1, #32512
    orr     r1, r1, #6029312
    orr     r1, r1, #201326592
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #51
    orr     r0, r0, #12032
    orr     r0, r0, #9109504
    orr     r0, r0, #301989888
    mov     r1, #36
    orr     r1, r1, #2048
    orr     r1, r1, #4128768
    orr     r1, r1, #3523215360
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #43
    orr     r0, r0, #36864
    orr     r0, r0, #3080192
    orr     r0, r0, #2298478592
    mov     r1, #17
    orr     r1, r1, #59392
    orr     r1, r1, #1572864
    orr     r1, r1, #402653184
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
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #117
    orr     r0, r0, #1024
    orr     r0, r0, #14221312
    orr     r0, r0, #234881024
    mov     r1, #148
    orr     r1, r1, #23808
    orr     r1, r1, #14811136
    orr     r1, r1, #3892314112
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #245
    orr     r0, r0, #19968
    orr     r0, r0, #15138816
    orr     r0, r0, #2164260864
    mov     r1, #204
    orr     r1, r1, #29952
    orr     r1, r1, #16121856
    orr     r1, r1, #905969664
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #216
    orr     r0, r0, #20480
    orr     r0, r0, #10027008
    orr     r0, r0, #150994944
    mov     r1, #90
    orr     r1, r1, #41728
    orr     r1, r1, #369098752
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #90
    orr     r0, r0, #26368
    orr     r0, r0, #196608
    orr     r0, r0, #1862270976
    mov     r1, #155
    orr     r1, r1, #21504
    orr     r1, r1, #851968
    orr     r1, r1, #1795162112
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #143
    orr     r0, r0, #2816
    orr     r0, r0, #14811136
    orr     r0, r0, #285212672
    mov     r1, #36
    orr     r1, r1, #5888
    orr     r1, r1, #10223616
    orr     r1, r1, #1023410176
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #217
    orr     r0, r0, #63232
    orr     r0, r0, #3670016
    orr     r0, r0, #385875968
    mov     r1, #206
    orr     r1, r1, #28160
    orr     r1, r1, #1114112
    orr     r1, r1, #2365587456
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #38
    orr     r0, r0, #18944
    orr     r0, r0, #11337728
    orr     r0, r0, #1811939328
    mov     r1, #182
    orr     r1, r1, #56576
    orr     r1, r1, #2162688
    orr     r1, r1, #251658240
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #175
    orr     r0, r0, #37888
    orr     r0, r0, #11272192
    orr     r0, r0, #3539992576
    mov     r1, #207
    orr     r1, r1, #37376
    orr     r1, r1, #12648448
    orr     r1, r1, #2415919104
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #35
    orr     r0, r0, #31744
    orr     r0, r0, #11599872
    orr     r0, r0, #520093696
    mov     r1, #93
    orr     r1, r1, #4096
    orr     r1, r1, #9175040
    orr     r1, r1, #4060086272
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #89
    orr     r0, r0, #12288
    orr     r0, r0, #2490368
    orr     r0, r0, #956301312
    mov     r1, #56
    orr     r1, r1, #45824
    orr     r1, r1, #7340032
    orr     r1, r1, #2701131776
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #2
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #2
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    orr     r1, r1, #2147483648
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #2147483648
    mov     r1, #0
    orr     r1, r1, #2147483648
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #170
    orr     r0, r0, #43520
    orr     r0, r0, #11141120
    orr     r0, r0, #2852126720
    mov     r1, #170
    orr     r1, r1, #43520
    orr     r1, r1, #11141120
    orr     r1, r1, #2852126720
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #85
    orr     r0, r0, #21760
    orr     r0, r0, #5570560
    orr     r0, r0, #1426063360
    mov     r1, #85
    orr     r1, r1, #21760
    orr     r1, r1, #5570560
    orr     r1, r1, #1426063360
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #3221225472
    mov     r1, #0
    orr     r1, r1, #3221225472
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    umulls  r4, r5, r0, r1
    RECF
    mov     r0, #56
    orr     r0, r0, #46080
    orr     r0, r0, #15073280
    orr     r0, r0, #1375731712
    mov     r1, #228
    orr     r1, r1, #19712
    orr     r1, r1, #10944512
    orr     r1, r1, #4060086272
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #55
    orr     r0, r0, #3328
    orr     r0, r0, #10354688
    orr     r0, r0, #637534208
    mov     r1, #14
    orr     r1, r1, #9984
    orr     r1, r1, #1245184
    orr     r1, r1, #1694498816
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #80
    orr     r0, r0, #41984
    orr     r0, r0, #10682368
    orr     r0, r0, #2785017856
    mov     r1, #208
    orr     r1, r1, #32512
    orr     r1, r1, #6029312
    orr     r1, r1, #201326592
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #51
    orr     r0, r0, #12032
    orr     r0, r0, #9109504
    orr     r0, r0, #301989888
    mov     r1, #36
    orr     r1, r1, #2048
    orr     r1, r1, #4128768
    orr     r1, r1, #3523215360
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #43
    orr     r0, r0, #36864
    orr     r0, r0, #3080192
    orr     r0, r0, #2298478592
    mov     r1, #17
    orr     r1, r1, #59392
    orr     r1, r1, #1572864
    orr     r1, r1, #402653184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #117
    orr     r0, r0, #1024
    orr     r0, r0, #14221312
    orr     r0, r0, #234881024
    mov     r1, #148
    orr     r1, r1, #23808
    orr     r1, r1, #14811136
    orr     r1, r1, #3892314112
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #245
    orr     r0, r0, #19968
    orr     r0, r0, #15138816
    orr     r0, r0, #2164260864
    mov     r1, #204
    orr     r1, r1, #29952
    orr     r1, r1, #16121856
    orr     r1, r1, #905969664
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #216
    orr     r0, r0, #20480
    orr     r0, r0, #10027008
    orr     r0, r0, #150994944
    mov     r1, #90
    orr     r1, r1, #41728
    orr     r1, r1, #369098752
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #90
    orr     r0, r0, #26368
    orr     r0, r0, #196608
    orr     r0, r0, #1862270976
    mov     r1, #155
    orr     r1, r1, #21504
    orr     r1, r1, #851968
    orr     r1, r1, #1795162112
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #143
    orr     r0, r0, #2816
    orr     r0, r0, #14811136
    orr     r0, r0, #285212672
    mov     r1, #36
    orr     r1, r1, #5888
    orr     r1, r1, #10223616
    orr     r1, r1, #1023410176
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #217
    orr     r0, r0, #63232
    orr     r0, r0, #3670016
    orr     r0, r0, #385875968
    mov     r1, #206
    orr     r1, r1, #28160
    orr     r1, r1, #1114112
    orr     r1, r1, #2365587456
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #38
    orr     r0, r0, #18944
    orr     r0, r0, #11337728
    orr     r0, r0, #1811939328
    mov     r1, #182
    orr     r1, r1, #56576
    orr     r1, r1, #2162688
    orr     r1, r1, #251658240
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #175
    orr     r0, r0, #37888
    orr     r0, r0, #11272192
    orr     r0, r0, #3539992576
    mov     r1, #207
    orr     r1, r1, #37376
    orr     r1, r1, #12648448
    orr     r1, r1, #2415919104
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #35
    orr     r0, r0, #31744
    orr     r0, r0, #11599872
    orr     r0, r0, #520093696
    mov     r1, #93
    orr     r1, r1, #4096
    orr     r1, r1, #9175040
    orr     r1, r1, #4060086272
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #89
    orr     r0, r0, #12288
    orr     r0, r0, #2490368
    orr     r0, r0, #956301312
    mov     r1, #56
    orr     r1, r1, #45824
    orr     r1, r1, #7340032
    orr     r1, r1, #2701131776
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #2
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #2
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    orr     r1, r1, #2147483648
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #2147483648
    mov     r1, #0
    orr     r1, r1, #2147483648
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #170
    orr     r0, r0, #43520
    orr     r0, r0, #11141120
    orr     r0, r0, #2852126720
    mov     r1, #170
    orr     r1, r1, #43520
    orr     r1, r1, #11141120
    orr     r1, r1, #2852126720
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #85
    orr     r0, r0, #21760
    orr     r0, r0, #5570560
    orr     r0, r0, #1426063360
    mov     r1, #85
    orr     r1, r1, #21760
    orr     r1, r1, #5570560
    orr     r1, r1, #1426063360
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #3221225472
    mov     r1, #0
    orr     r1, r1, #3221225472
    mov     r4, #0
    mov     r5, #0
    msr     cpsr_f, #0x00000000
    smulls  r4, r5, r0, r1
    RECF
    mov     r0, #56
    orr     r0, r0, #46080
    orr     r0, r0, #15073280
    orr     r0, r0, #1375731712
    mov     r1, #228
    orr     r1, r1, #19712
    orr     r1, r1, #10944512
    orr     r1, r1, #4060086272
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #55
    orr     r0, r0, #3328
    orr     r0, r0, #10354688
    orr     r0, r0, #637534208
    mov     r1, #14
    orr     r1, r1, #9984
    orr     r1, r1, #1245184
    orr     r1, r1, #1694498816
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #80
    orr     r0, r0, #41984
    orr     r0, r0, #10682368
    orr     r0, r0, #2785017856
    mov     r1, #208
    orr     r1, r1, #32512
    orr     r1, r1, #6029312
    orr     r1, r1, #201326592
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #51
    orr     r0, r0, #12032
    orr     r0, r0, #9109504
    orr     r0, r0, #301989888
    mov     r1, #36
    orr     r1, r1, #2048
    orr     r1, r1, #4128768
    orr     r1, r1, #3523215360
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #43
    orr     r0, r0, #36864
    orr     r0, r0, #3080192
    orr     r0, r0, #2298478592
    mov     r1, #17
    orr     r1, r1, #59392
    orr     r1, r1, #1572864
    orr     r1, r1, #402653184
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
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
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #117
    orr     r0, r0, #1024
    orr     r0, r0, #14221312
    orr     r0, r0, #234881024
    mov     r1, #148
    orr     r1, r1, #23808
    orr     r1, r1, #14811136
    orr     r1, r1, #3892314112
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #245
    orr     r0, r0, #19968
    orr     r0, r0, #15138816
    orr     r0, r0, #2164260864
    mov     r1, #204
    orr     r1, r1, #29952
    orr     r1, r1, #16121856
    orr     r1, r1, #905969664
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #216
    orr     r0, r0, #20480
    orr     r0, r0, #10027008
    orr     r0, r0, #150994944
    mov     r1, #90
    orr     r1, r1, #41728
    orr     r1, r1, #369098752
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #90
    orr     r0, r0, #26368
    orr     r0, r0, #196608
    orr     r0, r0, #1862270976
    mov     r1, #155
    orr     r1, r1, #21504
    orr     r1, r1, #851968
    orr     r1, r1, #1795162112
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #143
    orr     r0, r0, #2816
    orr     r0, r0, #14811136
    orr     r0, r0, #285212672
    mov     r1, #36
    orr     r1, r1, #5888
    orr     r1, r1, #10223616
    orr     r1, r1, #1023410176
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #217
    orr     r0, r0, #63232
    orr     r0, r0, #3670016
    orr     r0, r0, #385875968
    mov     r1, #206
    orr     r1, r1, #28160
    orr     r1, r1, #1114112
    orr     r1, r1, #2365587456
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #38
    orr     r0, r0, #18944
    orr     r0, r0, #11337728
    orr     r0, r0, #1811939328
    mov     r1, #182
    orr     r1, r1, #56576
    orr     r1, r1, #2162688
    orr     r1, r1, #251658240
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #175
    orr     r0, r0, #37888
    orr     r0, r0, #11272192
    orr     r0, r0, #3539992576
    mov     r1, #207
    orr     r1, r1, #37376
    orr     r1, r1, #12648448
    orr     r1, r1, #2415919104
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #35
    orr     r0, r0, #31744
    orr     r0, r0, #11599872
    orr     r0, r0, #520093696
    mov     r1, #93
    orr     r1, r1, #4096
    orr     r1, r1, #9175040
    orr     r1, r1, #4060086272
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #89
    orr     r0, r0, #12288
    orr     r0, r0, #2490368
    orr     r0, r0, #956301312
    mov     r1, #56
    orr     r1, r1, #45824
    orr     r1, r1, #7340032
    orr     r1, r1, #2701131776
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #2
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #2
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    orr     r1, r1, #2147483648
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #2147483648
    mov     r1, #0
    orr     r1, r1, #2147483648
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #170
    orr     r0, r0, #43520
    orr     r0, r0, #11141120
    orr     r0, r0, #2852126720
    mov     r1, #170
    orr     r1, r1, #43520
    orr     r1, r1, #11141120
    orr     r1, r1, #2852126720
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #85
    orr     r0, r0, #21760
    orr     r0, r0, #5570560
    orr     r0, r0, #1426063360
    mov     r1, #85
    orr     r1, r1, #21760
    orr     r1, r1, #5570560
    orr     r1, r1, #1426063360
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #3221225472
    mov     r1, #0
    orr     r1, r1, #3221225472
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    umlals  r4, r5, r0, r1
    RECF
    mov     r0, #56
    orr     r0, r0, #46080
    orr     r0, r0, #15073280
    orr     r0, r0, #1375731712
    mov     r1, #228
    orr     r1, r1, #19712
    orr     r1, r1, #10944512
    orr     r1, r1, #4060086272
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #55
    orr     r0, r0, #3328
    orr     r0, r0, #10354688
    orr     r0, r0, #637534208
    mov     r1, #14
    orr     r1, r1, #9984
    orr     r1, r1, #1245184
    orr     r1, r1, #1694498816
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #80
    orr     r0, r0, #41984
    orr     r0, r0, #10682368
    orr     r0, r0, #2785017856
    mov     r1, #208
    orr     r1, r1, #32512
    orr     r1, r1, #6029312
    orr     r1, r1, #201326592
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #51
    orr     r0, r0, #12032
    orr     r0, r0, #9109504
    orr     r0, r0, #301989888
    mov     r1, #36
    orr     r1, r1, #2048
    orr     r1, r1, #4128768
    orr     r1, r1, #3523215360
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #43
    orr     r0, r0, #36864
    orr     r0, r0, #3080192
    orr     r0, r0, #2298478592
    mov     r1, #17
    orr     r1, r1, #59392
    orr     r1, r1, #1572864
    orr     r1, r1, #402653184
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #248
    orr     r0, r0, #51456
    orr     r0, r0, #10289152
    orr     r0, r0, #1560281088
    mov     r1, #93
    orr     r1, r1, #38912
    orr     r1, r1, #3211264
    orr     r1, r1, #2499805184
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #117
    orr     r0, r0, #1024
    orr     r0, r0, #14221312
    orr     r0, r0, #234881024
    mov     r1, #148
    orr     r1, r1, #23808
    orr     r1, r1, #14811136
    orr     r1, r1, #3892314112
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #245
    orr     r0, r0, #19968
    orr     r0, r0, #15138816
    orr     r0, r0, #2164260864
    mov     r1, #204
    orr     r1, r1, #29952
    orr     r1, r1, #16121856
    orr     r1, r1, #905969664
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #216
    orr     r0, r0, #20480
    orr     r0, r0, #10027008
    orr     r0, r0, #150994944
    mov     r1, #90
    orr     r1, r1, #41728
    orr     r1, r1, #369098752
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #90
    orr     r0, r0, #26368
    orr     r0, r0, #196608
    orr     r0, r0, #1862270976
    mov     r1, #155
    orr     r1, r1, #21504
    orr     r1, r1, #851968
    orr     r1, r1, #1795162112
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #143
    orr     r0, r0, #2816
    orr     r0, r0, #14811136
    orr     r0, r0, #285212672
    mov     r1, #36
    orr     r1, r1, #5888
    orr     r1, r1, #10223616
    orr     r1, r1, #1023410176
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #217
    orr     r0, r0, #63232
    orr     r0, r0, #3670016
    orr     r0, r0, #385875968
    mov     r1, #206
    orr     r1, r1, #28160
    orr     r1, r1, #1114112
    orr     r1, r1, #2365587456
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #38
    orr     r0, r0, #18944
    orr     r0, r0, #11337728
    orr     r0, r0, #1811939328
    mov     r1, #182
    orr     r1, r1, #56576
    orr     r1, r1, #2162688
    orr     r1, r1, #251658240
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #175
    orr     r0, r0, #37888
    orr     r0, r0, #11272192
    orr     r0, r0, #3539992576
    mov     r1, #207
    orr     r1, r1, #37376
    orr     r1, r1, #12648448
    orr     r1, r1, #2415919104
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #35
    orr     r0, r0, #31744
    orr     r0, r0, #11599872
    orr     r0, r0, #520093696
    mov     r1, #93
    orr     r1, r1, #4096
    orr     r1, r1, #9175040
    orr     r1, r1, #4060086272
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #89
    orr     r0, r0, #12288
    orr     r0, r0, #2490368
    orr     r0, r0, #956301312
    mov     r1, #56
    orr     r1, r1, #45824
    orr     r1, r1, #7340032
    orr     r1, r1, #2701131776
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #2
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #2
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    orr     r1, r1, #2147483648
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #2147483648
    mov     r1, #0
    orr     r1, r1, #2147483648
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #170
    orr     r0, r0, #43520
    orr     r0, r0, #11141120
    orr     r0, r0, #2852126720
    mov     r1, #170
    orr     r1, r1, #43520
    orr     r1, r1, #11141120
    orr     r1, r1, #2852126720
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #85
    orr     r0, r0, #21760
    orr     r0, r0, #5570560
    orr     r0, r0, #1426063360
    mov     r1, #85
    orr     r1, r1, #21760
    orr     r1, r1, #5570560
    orr     r1, r1, #1426063360
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #3221225472
    mov     r1, #0
    orr     r1, r1, #3221225472
    mov     r4, #13
    orr     r4, r4, #61440
    orr     r4, r4, #11337728
    orr     r4, r4, #184549376
    mov     r5, #60
    orr     r5, r5, #11520
    orr     r5, r5, #1966080
    orr     r5, r5, #251658240
    msr     cpsr_f, #0x00000000
    smlals  r4, r5, r0, r1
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
