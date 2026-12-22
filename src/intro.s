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
 cpx #16
 bne in3
 TXT 17,14,tprae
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
studio: .byte "KAUZWERK STUDIOS"
tprae: .byte "PRAESENTIERT",$ff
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
s1: .byte "DER MOND IST ZERBROCHEN.",$ff
s2: .byte "VIER WAECHTER HUETEN DIE SCHERBEN",$ff
s3: .byte "UND ALLES LIEGT IM DUNKELN.",$ff
s4: .byte "NUR DEIN LICHT ZEIGT DIR DIE WELT.",$ff
s5: .byte "DOCH DU KANNST NOCH MEHR:",$ff
s6: .byte "DU FLIEGST DURCH DIE ZEIT ZURUECK",$ff
s7: .byte "UND KAEMPFST NEBEN DIR SELBST.",$ff
