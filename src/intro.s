.setcpu "6502"
.include "mainlab.inc"
.include "macros.inc"
.org $8000
 jmp ovin
ovin: lda #2
 sta ttl
 jsr clrobj
 lda #1
 sta nolit
 ldx #0
 txa
: sta L21,x
 inx
 bne :-
 lda #<black
 sta stgrad
 lda #>black
 sta stgrad+1
 jsr on
 jsr wahl
 lda #0
 jsr au_song
 lda #3
 sta oT+10
 sta oT+11
 lda #78
 sta oX+10
 lda #96
 sta oX+11
 lda #110
 sta oY+10
 sta oY+11
 lda #7
 sta oC+10
 sta oC+11
 ldx #0
in1: ldy eyS,x         ; Augen: Bild, Dauer
 bmi in2
 stx sfsx2
 tya
 clc
 adc #P_EYE
 sta oP+10
 sta oP+11
 lda eyS+1,x
 jsr wait
 bcs in9
 ldx sfsx2
 inx
 inx
 bne in1
in2: ldx #15
 lda #7
 jsr rowcol
 ldx #17
 lda #3
 jsr rowcol
 ldx #0
in3: stx sfsx2          ; Buchstabe fuer Buchstabe
 lda studio,x
 sta one
 lda #<one
 sta sp2
 lda #>one
 sta sp2+1
 lda sfsx2
 clc
 adc #12
 tay
 ldx #15
 jsr textat
 lda #7
 jsr sfx
 lda #6
 jsr wait
 bcs in9
 ldx sfsx2
 inx
 cpx #15
 bne in3
 TXT 17,12,tprae
 lda #70
 jsr wait
 bcs in9
 lda #P_EYE+3
 sta oP+10
 sta oP+11
 lda #5
 jsr wait
 lda #P_EYE
 sta oP+10
 sta oP+11
 lda #50
 jsr wait
in9: jmp story
sfsx2: .byte 0
one: .byte 0,$ff
eyS: .byte 3,40,2,5,1,5,0,45,2,4,3,5,0,20,255
black: .res 112,0
studio: .byte "KAUZBAU STUDIOS"
story: jsr off
 jsr cls
 jsr clrobj
 lda #1
 sta nolit
 lda #1
 jsr au_song
 jsr on
 lda #1
 sta oT
 lda #0
 sta oX
 lda #200
 sta oY
 ldx #0
st1: stx sfsx2
 lda srow,x
 tax
 lda #1
 jsr rowcol
 ldx sfsx2
 lda stL,x
 sta sp3
 lda stH,x
 sta sp3+1
 lda #0
 sta one+1-1
st2: ldy stc
 lda (sp3),y
 cmp #$ff
 beq st3
 sta one
 ldx sfsx2
 lda #<one
 sta sp2
 lda #>one
 sta sp2+1
 lda stc
 clc
 adc #4
 tay
 lda srow,x
 tax
 jsr textat
 inc stc
 jsr stmv
 lda #1
 jsr wait
 bcs st9
 jmp st2
st3: lda #0
 sta stc
 lda #24
 sta k1w
: jsr stmv
 lda #1
 jsr wait
 bcs st9
 dec k1w
 bne :-
 ldx sfsx2
 inx
 cpx #7
 bne st1
 lda #90
 sta k1w
: jsr stmv
 lda #1
 jsr wait
 bcs st9
 dec k1w
 bne :-
st9: lda #0
 sta stc
 rts
stc: .byte 0
stmv: lda oX
 cmp #150
 bcs :+
 lda oXl
 adc #$60
 sta oXl
 bcc :+
 inc oX
: jsr mothfr
 lda tick
 asl
 tay
 lda sinT,y
 jsr asr3
 clc
 adc #205
 sta oY
 rts
srow: .byte 5,7,9,11,14,17,19
stL: .byte <s1,<s2,<s3,<s4,<s5,<s6,<s7
stH: .byte >s1,>s2,>s3,>s4,>s5,>s6,>s7
; ============================================================ Sprachauswahl
; Der Falter fliegt zur gewaehlten Zeile. Danach: Leveldaten ($8800) und Sprachpaket ($A000) entpacken, ins REU $F7, Texte holen
wahl: TXT 3,9,wT1
 TXT 5,13,wT2
 TXT 22,9,wT3
 ldx #3
 lda #11
 jsr rowcol
 ldx #5
 lda #11
 jsr rowcol
 ldx #22
 lda #11
 jsr rowcol
 ldx #LANGN-1
wa1: stx sfsx2
 lda laL,x
 sta sp2
 lda laH,x
 sta sp2+1
 txa
 asl
 adc #9
 tax
 ldy #17
 jsr textat
 ldx sfsx2
 dex
 bpl wa1
 lda svOpt
 cmp #LANGN
 bcc :+
 lda #0
: sta wsel
 asl
 asl
 asl
 asl
 adc #116
 sta wy
 lda #1
 sta oT
 lda #0
 sta oX
 sta oXl
wa2: ldx #LANGN-1       ; Farben: Auswahl leuchtet
wa3: stx sfsx2
 lda #12
 cpx wsel
 bne :+
 lda tick
 lsr
 lsr
 and #7
 tay
 lda wcy,y
: pha
 txa
 asl
 adc #9
 tax
 pla
 jsr rowcol
 ldx sfsx2
 dex
 bpl wa3
 lda oX             ; Falter gleitet herein und zur Zeile
 cmp #63
 bcs :+
 adc #3
 sta oX
: lda wsel
 asl
 asl
 asl
 asl
 adc #116
 cmp wy
 beq wa5
 bcc wa4
 inc wy
 inc wy
 bne wa5
wa4: dec wy
 dec wy
wa5: lda tick
 asl
 asl
 tay
 lda sinT,y
 jsr asr3
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 adc wy
 sta oY
 lda #0
 sta tilt
 jsr mothfr
 lda #1
 jsr wait
 bcs wa9
 lda joyO
 eor #$ff
 and joy
 lsr
 bcc wa6
 lda wsel
 bne *+5
 jmp wa2
 dec wsel
 bcs wa7
wa6: lsr
 bcs :+
 jmp wa2
: lda wsel
 cmp #LANGN-1
 bcs wa8
 inc wsel
wa7: lda #7
 jsr sfx
wa8: jmp wa2
wa9: lda #5
 jsr sfx
 lda wsel
 cmp svOpt
 beq :+
 sta svOpt
 jsr sv_store
: lda #IT_LEVEL      ; Leveldaten in zwei Teilen, Farben, Sprache
 jsr loadst
 ldx #wdl-wdm
 jsr wdma
 lda #IT_LEVEL+1
 jsr loadst
 ldx #wdl2-wdm
 jsr wdma
 lda #IT_FARBEN
 jsr loadst
 ldx #wdf-wdm
 jsr wdma
 lda wsel
 clc
 adc #IT_LANG
 jsr loadst
 ldx #0
 jsr wdma
 lda #<lgmain
 ldy #>lgmain
 jsr langd
 lda #<lgintro
 ldy #>lgintro
 jsr langd
 lda #25
 jsr wait
 jsr clrobj
 jsr cls
 lda #1
 sta nolit
 rts
wdma: ldy #0
: lda wdm,x
 sta $df02,y
 inx
 iny
 cpy #7
 bne :-
 lda #0
 sta $df09
 sta $df0a
 lda #$90
 sta $df01
 rts
wdm: .word $8800,$4000
 .byte $f6
 .word LANGLEN
wdl: .word $8800,0
 .byte $f7
 .word $2c00
wdl2: .word $8800,$2c00
 .byte $f7
 .word LVLEN-$2c00
wdf: .word $8800,0
 .byte $f6
 .word 17*256
.assert * < $8800, error, "Intro ueberschreibt den Entpackplatz"
wsel: .byte 0
wy: .byte 0
wcy: .byte 7,7,1,1,1,7,7,10
wT1: .byte "SPRACHE  LANGUAGE  LANGUE",$ff
wT2: .byte "IDIOMA  LINGUA",$ff
wT3: .byte "JOYSTICK 2   /   W S + J ",$ff
.include "items.inc"
.include "lang.inc"
 LANGTAB
laL: .byte <lz0,<lz1,<lz2,<lz3,<lz4
laH: .byte >lz0,>lz1,>lz2,>lz3,>lz4
.include "txt_intro.inc"
