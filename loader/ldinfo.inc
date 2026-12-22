LD_N=2
LD_VER=$1F1B
LD_STEP=146
.macro LDTABLES
tl0: .byte 0,255,0,0
tl1: .byte 128,94,0,0
ts0: .byte 142,103,78,78
ts1: .byte 181,225,70,70
ta0: .byte 0,0,0,0
ta1: .byte 0,128,0,0
ta2: .byte 243,243,0,0
tp: .byte 0,146,254,254
.endmacro
