; NFDATEN: copies its payload to the REU (see API.md)
.setcpu "6502"
.include "seg.inc"
p=$fb
.segment "HDR"
 .word $0801
.segment "CODE"
 .word bend
 .word 2026
 .byte $9e,"2061",0
bend: .word 0
start: sei
 lda #0
 sta $d031
 sta $d020
 sta $d021
 ldx #0
 jsr pr
 sei             ; CHROUT does CLI
 lda #$35
 sta 1
 ldx #0
s1: ldy #0         ; next entry: C64 address, REU address, length
: lda seg,x
 sta $df02,y
 inx
 iny
 cpy #7
 bne :-
 lda #0
 sta $df09
 sta $df0a
 lda $df00         ; clears the flags
 lda #$b0          ; store with autoload, then verify the same block
 sta $df01
 lda $df00
 lda #$b3
 sta $df01
 lda $df00
 and #$60
 cmp #$40          ; end of block, no difference
 bne bad
 cpx #NSEG*14
 bne s1
 lda #$37
 sta 1
 ldx #tok-txt
 .byte $2c
bad: ldx #tno-txt
 lda #$37
 sta 1
 jsr pr
 cli
: jmp :-
pr: lda txt,x
 beq :+
 jsr $ffd2
 inx
 bne pr
: rts
txt: .byte $93,$8e,$08,$0d,$0d,$9e,"  N A C H T F A L T E R",$0d,$0d,$9a,"  DATEN"
.if NPRG>1
 .byte " TEIL ",'0'+IPRG," VON ",'0'+NPRG
.endif
 .byte $0d,$0d,0
tok: .byte $99,"  LIEGEN JETZT IM SPEICHER (REU).",$0d,$0d,$05
.if NPRG>1
 .byte "  NACH ALLEN ",'0'+NPRG," TEILEN DAS HAUPT-",$0d,"  PROGRAMM STARTEN: NACHTFALTER",0
.else
 .byte "  JETZT DAS HAUPTPROGRAMM STARTEN:",$0d,"  NACHTFALTER",0
.endif
tno: .byte $96,"  KEINE 16 MB REU GEFUNDEN!",$0d,"  F2: RAM EXPANSION UNIT EINSCHALTEN",0
 .assert *-txt < 256, error, "text too long"
seg: SEGTAB
 .incbin "pay.bin"
payload=*-PAYL
 .assert * <= $d000, error, "payload too long"
