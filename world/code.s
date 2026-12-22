; ============================================================ code.s - 12-Zeichen-Code: 47 Bit Sterne (Basis 5), 1 Bit Finale, 12 Bit Pruefsumme
; Alphabet: ABCDEFGHJKLMNPQRSTUVWXYZ23456789 (Bilder in wfont)
cdN: .res 8,0
cdT: .res 6,0
cdS: .res 12,0        ; Zeichennummern 0-31
; svF -> cdS
cd_enc: ldx #7
 lda #0
: sta cdN,x
 dex
 bpl :-
 ldy #19
ce1: ldx #5            ; N = N*5 + Ziffer
: lda cdN,x
 sta cdT,x
 dex
 bpl :-
 jsr cdshl
 jsr cdshl
 lda svF,y
 bpl :+
 and #3
 clc
 adc #1
 bne :++
: lda #0
: clc
 ldx #0
 jsr cdadd
 clc
 php
 ldx #0
: plp
 lda cdN,x
 adc cdT,x
 sta cdN,x
 php
 inx
 cpx #6
 bne :-
 plp
 dey
 bpl ce1
 lda svF+20
 and #$80
 ora cdN+5
 sta cdN+5
 jsr cdcrc
 lda k0
 sta cdN+6
 lda k1
 and #15
 sta cdN+7
 jsr cdxor
 ldy #0             ; 12 x 5 Bit
: lda cdN
 and #31
 sta cdS,y
 ldx #5
 jsr cdshr
 iny
 cpy #12
 bne :-
 rts
cdadd: adc cdN
 sta cdN
 bcc :++
: inx
 inc cdN,x
 beq :-
: rts
cdshl: asl cdN
 rol cdN+1
 rol cdN+2
 rol cdN+3
 rol cdN+4
 rol cdN+5
 rts
cdshr: lsr cdN+7
 ror cdN+6
 ror cdN+5
 ror cdN+4
 ror cdN+3
 ror cdN+2
 ror cdN+1
 ror cdN
 dex
 bne cdshr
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
 ldy #20
 lda cdF
 beq cc4
 bne cc5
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
cdD: .res 21,0
