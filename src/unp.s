; ---- Entpacken aus dem REU: X = Nummer in ptab. Bereichskodierer mit lernenden Wahrscheinlichkeiten (Packer: pk2.c)
; liegt im REU bei $F0:4300 und wird von unpk (main.s) nach $0400 geholt; Wahrscheinlichkeiten: $0200-$03FF und $C900-$CAFF (Anfang von lit, danach geloescht)
; Tabelle im REU bei $F0:4000: je 8 Byte Quelle lo,hi,Bank, Ziel lo,hi
PAL_=$0200
PAH_=$0300
PBL_=$C900
PBH_=$CA00
uc=$70                 ; Code 24 Bit
ur=$73                 ; Bereich 24 Bit
ub=$76                 ; Grenze 24 Bit
uq=$79
um=$7a                 ; Baumknoten
un_=$7b
ut=$7c
uv=$7d                 ; Wert 16 Bit
ul=$7f
sp1=$86
sp2=$88
uSrc=$8a              ; 24 Bit
ux=$8d
ubb=$8e
ue=$80                 ; Ende
up_=$82                ; nach Treffer?
uo=$83                 ; letzter Abstand - 1
 .setcpu "6502"
.segment "CODE"
 txa                 ; Eintrag holen
 asl
 asl
 asl
 sta uSrc
 txa
 lsr
 lsr
 lsr
 lsr
 lsr
 ora #$40
 sta uSrc+1
 lda #$f0
 sta uSrc+2
 ldx #0
: jsr ugb
 sta ut,x            ; ut, uv, uv+1, ul, ue
 inx
 cpx #5
 bne :-
 lda ut
 sta uSrc
 lda uv
 sta uSrc+1
 lda uv+1
 sta uSrc+2
 lda ul
 sta sp1
 lda ue
 sta sp1+1
 ldx #0
up0: lda #$80
 sta PAH_,x
 sta PBH_,x
 asl
 sta PAL_,x
 sta PBL_,x
 inx
 bne up0
 stx up_
 jsr ugb
 clc
 adc sp1
 sta ue
 php
 jsr ugb
 plp
 adc sp1+1
 sta ue+1
 ldx #1
: jsr ugb
 sta uc,x
 lda #$ff
 sta ur,x
 dex
 bpl :-
 lda #$80
 sta ubb
up1: lda sp1
 cmp ue
 bne up0b
 lda sp1+1
 cmp ue+1
 bne up0b
 lda #0
 tax
: sta PBH_,x
 sta PBL_,x
 inx
 bne :-
 rts
up0b: ldx up_
 jsr ubB
 bcs up4
 lda #1             ; Literal
 sta um
: ldx um
 jsr ubA
 rol um
 bcc :-
 lda um
 ldy #0
 sty up_
 sta (sp1),y
 inc sp1
 bne up1
 inc sp1+1
 bne up1
up4: ldx #2
 jsr ubB
 lda #16
 bcc :+
 lda #32
: sta ut
 tax
 lda #4
 jsr utr
 and #15
 jsr usl
 bcc up6
: jsr udi             ; Laenge: restliche Bits
 rol uv
 dec un_
 bne :-
up6: lda uv
 sta ul
 lda ut
 cmp #32
 beq up8
 lda ul              ; neuer Abstand
 cmp #4
 bcc :+
 lda #3
: lsr
 ror
 ror
 ror
 ora #128
 tax
 lda #5
 jsr utr
 and #31
 pha
 jsr usl
 pla
 bcc up7
 cmp #10
 bcs :+
 tax
 lda uSB-4,x
 tax
 bne up5
: lda un_
 sec
 sbc #3
 sta un_
: jsr udi
 rol uv
 rol uv+1
 dec un_
 bne :-
 lda #3
 sta un_
 ldx #48
up5: stx ut
 lda #1
 sta um
: lda um
 clc
 adc ut
 tax
 jsr ubB
 rol um
 lda um
 lsr
 rol uv
 rol uv+1
 dec un_
 bne :-
up7: lda uv
 sta uo
 lda uv+1
 sta uo+1
up8: clc              ; Kopie: Quelle = Ziel - Abstand
 lda sp1
 sbc uo
 sta sp2
 lda sp1+1
 sbc uo+1
 sta sp2+1
 ldx ul
 inx
 inx
 ldy #0
: lda (sp2),y
 sta (sp1),y
 iny
 dex
 bne :-
 tya
 clc
 adc sp1
 sta sp1
 bcc :+
 inc sp1+1
: lda #1
 sta up_
 jmp up1
uSB: .byte 64,66,68,72,76,84
; Klasse A -> uv = Anfangswert, un_ = weitere Bits; C=1 wenn es welche gibt
usl: ldy #0
 sty uv+1
 sta uv
 cmp #4
 bcc :+
 lsr
 tay
 dey
 sty un_
 lda #1
 rol
 sta uv
 sec
: rts
; Baum: X = Anfang, A = Bits -> A
utr: sta un_
 stx utb
 lda #1
 sta um
: lda um
 clc
 adc utb
 tax
 jsr ubB
 rol um
 dec un_
 bne :-
 lda um
 rts
utb: .byte 0
.macro UBIT lo,hi
 .local one,fin
 lda hi,x
 ora #1
 jsr urc
 lda hi,x
 bcs one
 eor #$ff
 sta uq
 lda lo,x
 eor #$ff
 jsr us4
 lda lo,x
 adc ub
 sta lo,x
 lda hi,x
 adc uq
 sta hi,x
 clc
 rts
one: sta uq
 lda lo,x
 jsr us4
 sec
 lda lo,x
 sbc ub
 sta lo,x
 lda hi,x
 sbc uq
 sta hi,x
 sec
 rts
.endmacro
ubA: UBIT PAL_,PAH_
ubB: UBIT PBL_,PBH_
us4: ldy #4             ; uq:A / 16 -> uq:ub, C=0
: lsr uq
 ror
 dey
 bne :-
 sta ub
 clc
 rts
udi: lda #$80
; ein Bit mit Wahrscheinlichkeit A/256 fuer 0 -> C
urc: lsr
 sta ub
 lda #0
 .repeat 8
 bcc :+
 clc
 adc ur+1
: ror
 ror ub
 .endrepeat
 sta ub+1
 lda uc
 cmp ub
 lda uc+1
 sbc ub+1
 bcs ur2
 lda ub
 sta ur
 lda ub+1
 sta ur+1
 bpl ur4
 rts                 ; C=0
ur4: jsr urn
 clc
 rts
ur2: sta uc+1
 lda uc
 sbc ub
 sta uc
 lda ur
 sec
 sbc ub
 sta ur
 lda ur+1
 sbc ub+1
 sta ur+1
 bpl ur5
 sec
 rts
ur5: jsr urn
 sec
 rts
urn: asl ubb
 bne :+
 jsr ugb
 sec
 rol
 sta ubb
: rol uc
 rol uc+1
 asl ur
 rol ur+1
 bpl urn
 rts
ugb: lda #ux            ; naechstes Byte aus dem REU
 sta $df02
 lda uSrc
 sta $df04
 lda uSrc+1
 sta $df05
 lda uSrc+2
 sta $df06
 lda #0
 sta $df03
 sta $df08
 sta $df09
 sta $df0a
 lda #1
 sta $df07
 lda #$91
 sta $df01
 inc uSrc
 bne :+
 inc uSrc+1
 bne :+
 inc uSrc+2
: lda ux
 rts
.assert * <= $0800, error, "Entpacker zu lang"
