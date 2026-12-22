; Startprogramm auf der Diskette: Ladebild zeigen, alles mit dem Schnelllader ins REU holen, Hauptprogramm starten
.setcpu "6502"
.include "mlen.inc"
sp=$fb
dp=$fd
.segment "HDR"
 .word $0801
.segment "CODE"
 .word bend
 .word 2026
 .byte $9e,"2061",0
bend: .word 0
start: sei
 ldx #$ff
 txs
 lda #0
 sta $d020
 sta $d021
 lda #$0b
 sta $d011
 ldx #0            ; Lader nach $C000
 ldy #16
b1: lda ldimg,x
b2: sta $c000,x
 inx
 bne b1
 inc b1+2
 inc b2+2
 dey
 bne b1
 jsr $c009         ; REU vorhanden? sonst Meldung
 lda #<pic         ; Bild nach $4000 entpacken
 sta sp
 lda #>pic
 sta sp+1
 lda #0
 sta dp
 lda #$40
 sta dp+1
u1: jsr gb
 beq u9
 bmi u4
 tax
u2: jsr gb
 jsr pb
 dex
 bne u2
 beq u1
u4: and #$7f
 clc
 adc #3
 tax
 jsr gb
 sta t0
 jsr gb
 sta t1
u5: lda dp
 sec
 sbc t0
 sta u6+1
 lda dp+1
 sbc t1
 sta u6+2
u6: lda $ffff
 jsr pb
 dex
 bne u5
 beq u1
u9: ldx #0            ; Bild ins REU $F0:97F0, wo auch das Hauptprogramm es ablegt
 ldy #$90
 jsr dma
 jsr $c000
 bcc b5
 jmp $c003
b5: sei
 ldx #tre-tr-1       ; von $0334 aus das Hauptprogramm holen
b6: lda tr,x
 sta $0334,x
 dex
 bpl b6
 jmp $0334
tr: ldx #6
b7: lda $0334+tm-tr,x
 sta $df02,x
 dex
 bpl b7
 lda #0
 sta $df09
 sta $df0a
 lda #$91
 sta $df01
 jmp $080d
tm: .word $0801,0
 .byte $f5
 .word MLEN
tre:
dma: ldx #6
b8: lda pd,x
 sta $df02,x
 dex
 bpl b8
 lda #0
 sta $df09
 sta $df0a
 lda #$90
 sta $df01
 rts
pd: .word $4000,$97f0
 .byte $f0
 .word 10256
gb: ldy #0
 lda (sp),y
 php
 inc sp
 bne g1
 inc sp+1
g1: plp
 rts
pb: ldy #0
 sta (dp),y
 inc dp
 bne g2
 inc dp+1
g2: rts
t0: .byte 0
t1: .byte 0
ldimg: .incbin "ldrb.bin"
 .res 64,0
pic: .incbin "pic.pk"
