; per-line $D021/$D016, sprites multiplexed every 21 lines, 48 MHz, no stalls
.include "h.inc"
 sei
 lda #$35
 sta 1
 lda #$7f
 sta $dc0d
 lda #$8f
 sta $d031
 lda #$1b
 sta $d011
 ldx #0
c: txa
 sta $0400,x
 sta $0500,x
 sta $0600,x
 sta $06e8,x
 lda #1
 sta $d800,x
 sta $d900,x
 sta $da00,x
 sta $dae8,x
 inx
 bne c
 ldx #62          ; sprite: box outline with full first/last row
s: lda #$ff
 cpx #3
 bcc s1
 cpx #60
 bcs s1
 lda pat,x
s1: sta $3000,x
 dex
 bpl s
 lda #$ff
 sta $d015
frm: lda #0
 sta $d010
 ldx #0
i1: txa
 asl
 tay
 lda xs,x
 sta $d000,y
 lda #50
 sta $d001,y
 lda #$c0
 sta $07f8,x
 txa
 clc
 adc #2
 sta $d027,x
 inx
 cpx #8
 bne i1
 lda #0
 sta $f0          ; row
 lda #71          ; line where next set begins
 sta $f1
 ldy #48
w: cpy $d012
 bne w
ln: tya
 lsr
 lsr
 and #7
 sta $d021
 tya
 and #7
 ora #8
 sta $d016
 tya
 sec
 sbc $f1
 clc
 adc #10
 bne n1           ; line = begin-10: set next Y
 lda $f1
 ldx #14
y1: sta $d001,x
 dex
 dex
 bpl y1
n1: tya
 sec
 sbc #1
 cmp $f1
 bne n2           ; line begin+1: move X
 inc $f0
 lda $f1
 clc
 adc #21
 sta $f1
 ldx #0
 lda $f0
 asl
 asl
 asl
 sta $f2
x1: txa
 asl
 tay
 lda xs,x
 clc
 adc $f2
 sta $d000,y
 inx
 cpx #8
 bne x1
 ldy $d012
 dey
n2:
w2: cpy $d012
 beq w2
 ldy $d012
 cpy #235
 bcc ln
idle: lda $d011
 bpl idle
 jmp frm
xs: .byte 30,50,70,90,110,130,150,170
pat: .repeat 21
 .byte $80,$18,$01
 .endrep
