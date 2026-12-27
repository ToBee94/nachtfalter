; ============================================================ code.s - alter 12-Zeichen-Code (nur einlesen): 47 Bit Sterne (Basis 5), 1 Bit Finale, 12 Bit Pruefsumme
; Alphabet: ABCDEFGHJKLMNPQRSTUVWXYZ23456789 (Bilder in wfont)
cdN: .res 8,0
cdT: .res 6,0
cdS: .res 24,0        ; Zeichennummern 0-31
cdshl: asl cdN
 rol cdN+1
 rol cdN+2
 rol cdN+3
 rol cdN+4
 rol cdN+5
 rts
; Pruefsumme von cdN+0..5 -> k0,k1
cdcrc: lda #$4e
 sta k0
 sta k1
 ldy #0
: lda cdN,y
 eor k0
 sta k0
 jsr cdlf
 iny
 cpy #6
 bne :-
 rts
cdlf: ldx #8
: lsr k1
 ror k0
 bcc :+
 lda k1
 eor #$a0
 sta k1
 lda k0
 eor #$01
 sta k0
: dex
 bne :--
 rts
; Nutzdaten mit einem Strom aus der Pruefsumme verwuerfeln (gleich hin und zurueck)
cdxor: lda cdN+6
 eor #$a7
 sta k0
 lda cdN+7
 ora #$50
 sta k1
 jsr cdlf
 ldy #0
: jsr cdlf
 lda k0
 eor cdN,y
 sta cdN,y
 iny
 cpy #6
 bne :-
 rts
; cdS -> svF (nur Verbesserungen). C=1 gueltig
cd_dec: ldx #7
 lda #0
: sta cdN,x
 dex
 bpl :-
 ldy #11
cc1: ldx #5
: asl cdN
 rol cdN+1
 rol cdN+2
 rol cdN+3
 rol cdN+4
 rol cdN+5
 rol cdN+6
 rol cdN+7
 dex
 bne :-
 lda cdS,y
 ora cdN
 sta cdN
 dey
 bpl cc1
 jsr cdxor
 jsr cdcrc
 lda k0
 cmp cdN+6
 bne ccno
 lda k1
 and #15
 cmp cdN+7
 bne ccno
 lda cdN+5
 and #$80
 sta cdF
 eor cdN+5
 sta cdN+5
 ldy #0
cc2: lda #0           ; N / 5, Rest
 ldx #48
: jsr cdshl
 rol
 cmp #5
 bcc :+
 sbc #5
 inc cdN
: dex
 bne :--
 sta cdD,y
 iny
 cpy #20
 bne cc2
 ldx #5
 lda #0
: ora cdN,x
 dex
 bpl :-
 tax
 bne ccno
 ldy #19           ; das alte Finale zaehlt nicht mehr
cc3: lda cdD,y
 beq cc4
 clc
 adc #$7f           ; 1-4 -> $80-$83
cc5: cmp svF,y
 bcc cc4
 sta svF,y
cc4: dey
 bpl cc3
 sec
 rts
ccno: clc
 rts
cdF: .byte 0
cdD: .res 41,0
