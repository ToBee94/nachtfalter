.setcpu "6502"
.segment "ZEROPAGE"
.segment "CODE"
 jmp ld_boot
 jmp nodata
 jmp noreu
 jmp probe
.include "loader.s"
nodata: lda #<ndt
 ldy #>ndt
 bne nr1
noreu: lda #<nrt
 ldy #>nrt
nr1: sta nr2+1
 sty nr2+2
 lda #$1b
 sta $d011
 lda #0
 sta $d031
 ldx #0
nr2: lda nrt,x
 beq :+
 jsr $ffd2
 inx
 bne nr2
: cli
: jmp :-
ndt: .byte $93,$0d,"NACHTFALTER ULTIMATE",$0d,$0d
 .byte "SPIELDATEN FEHLEN / GAME DATA MISSING",$0d,$0d
 .byte "DISKETTE IN LAUFWERK 8 ODER NFDATEN1+2",$0d
 .byte "STARTEN, DANN DIESES PROGRAMM NOCHMAL.",$0d,$0d
 .byte "INSERT DISK IN DRIVE 8 OR RUN NFDATEN1",$0d
 .byte "AND 2, THEN RUN THIS PROGRAM AGAIN.",$0d,0
nrt: .byte $93,$0d,"NACHTFALTER ULTIMATE",$0d,$0d
 .byte "BRAUCHT / NEEDS ULTIMATE 64 + 16 MB REU",$0d,$0d
 .byte "MENU (F2): C64 AND CARTRIDGE SETTINGS",$0d
 .byte " RAM EXPANSION UNIT = ENABLED",$0d
 .byte " REU SIZE = 16 MB",$0d,$0d
 .byte "U64 SPECIFIC SETTINGS",$0d
 .byte " TURBO CONTROL = U64 TURBO REGISTERS",$0d,0
; ---- Ultimate pruefen: REU + Turbo
probe: lda #$8f
 sta $d031         ; 48 MHz, Badline-Bremse aus
 lda #1
 sta $d030
 ; REU: zwei Bytes an verschiedenen Baenken schreiben und lesen
 ldx #$ef
 jsr rtw
 ldx #$10
 jsr rtw
 ldx #$ef
 jsr rtr
 cmp #$ef
 beq *+5
 jmp noreu
 ldx #$10
 jsr rtr
 cmp #$10
 beq *+5
 jmp noreu
 rts
rtset: stx $df06
 lda #<rtb
 sta $df02
 lda #>rtb
 sta $df03
 lda #0
 sta $df04
 sta $df05
 sta $df08
 sta $df09
 sta $df0a
 lda #1
 sta $df07
 rts
rtw: stx rtb
 jsr rtset
 lda #$90
 sta $df01
 rts
rtr: lda #0
 sta rtb
 jsr rtset
 lda #$91
 sta $df01
 lda rtb
 rts
rtb: .byte 0,0
