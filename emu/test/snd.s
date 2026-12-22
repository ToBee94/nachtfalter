; SID1 440 Hz sawtooth, SID2 880 Hz pulse through a low-pass; badline cost measured with the CIA at $3000 (display off/on/on+8 sprites)
.include "h.inc"
 sei
 lda #$35
 sta 1
 lda #$7f
 sta $dc0d
 ldx #24
aa: lda s1,x
 sta $d400,x
 lda s2,x
 sta $d420,x
 dex
 bpl aa
 lda #$21
 sta $d404
 lda #$41
 sta $d424
 ldx #0
m: stx $02
 lda dm,x
 sta $d011
 lda ds,x
 sta $d015
w: lda $d012
 bne w
w1: lda $d012
 bpl w1
w2: lda $d012
 bne w2
 lda #$ff
 sta $dc04
 sta $dc05
 lda #$11
 sta $dc0e
 ldy #0
 ldx #40
l: dey
 bne l
 dex
 bne l
 lda #0
 sta $dc0e
 lda $02
 asl
 tax
 lda $dc04
 eor #$ff
 sta $3000,x
 lda $dc05
 eor #$ff
 sta $3001,x
 ldx $02
 inx
 cpx #3
 bne m
idle: jmp idle
dm: .byte $0b,$1b,$1b
ds: .byte 0,0,$ff
s1: .word 7493,0
 .byte 0,0,$f0, 0,0,0,0,0,0,0, 0,0,0,0,0,0,0, 0,0,0,15
s2: .word 14985,$800
 .byte 0,0,$f0, 0,0,0,0,0,0,0, 0,0,0,0,0,0,0, 0,$10,1,$1f
