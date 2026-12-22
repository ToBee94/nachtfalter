.setcpu "6502"
.include "gfx.inc"
SCRN=$4000
NOBJ=36
.segment "HDR"
 .word $0801
.segment "ZEROPAGE"
t0: .res 1
t1: .res 1
t2: .res 1
t3: .res 1
t4: .res 1
t5: .res 1
sp0: .res 2
sp1: .res 2
frm: .res 1
frmH: .res 1
seen: .res 1
ready: .res 1
bufW: .res 1     ; Offset Schreibpuffer
bufR: .res 1
cntW: .res 1
mEnd: .res 1
mI: .res 1
sI: .res 1
mNext: .res 1
i0: .res 1
mp: .res 2
mt: .res 1
mx: .res 1
rnd: .res 1
rnd2: .res 1
joy: .res 1      ; bit0 hoch 1 runter 2 links 3 rechts 4 feuer 5 nova (1=an)
joyO: .res 1
order: .res NOBJ
dY: .res NOBJ
.segment "BSS"
oT: .res NOBJ
oXl: .res NOBJ
oX: .res NOBJ
oYl: .res NOBJ
oY: .res NOBJ
oUl: .res NOBJ
oU: .res NOBJ
oVl: .res NOBJ
oV: .res NOBJ
oH: .res NOBJ
oA: .res NOBJ
oP: .res NOBJ
oC: .res NOBJ
oF: .res NOBJ
oB: .res NOBJ
mXx: .res 80
mYy: .res 80
mPp: .res 80
mCc: .res 80
mMm: .res 80
mLl: .res 80
; Musik
mPl: .res 3
mPh: .res 3
mOl: .res 3
mOh: .res 3
mOi: .res 3
mPi: .res 3
mRs: .res 3
mNt: .res 3
mIn: .res 3
mWv: .res 3
mAg: .res 3
mPw: .res 3
mPwl: .res 3
mOn: .res 3
mSpd: .res 1
mCnt: .res 1
mPlay: .res 1
mSong: .res 1
fxT: .res 1
fxF: .res 1
fxD: .res 1
fxW: .res 1
flt: .res 1
; Baender
bLo: .res 3
bPx: .res 3
bCol: .res 3
bSl: .res 3
bSh: .res 3
pal: .res 16
palT: .res 16
fade: .res 1
; Spiel
score: .res 3
hisc: .res 3
lives: .res 1
light: .res 1
chain: .res 1
mult: .res 1
stage: .res 1
loopN: .res 1
inv: .res 1
rate: .res 1
wtp: .res 1
wCnt: .res 1
wTim: .res 1
wPau: .res 1
wY: .res 1
wDone: .res 1
wPass: .res 1
wDy: .res 1
bOn: .res 1
bHP: .res 1
bAg: .res 1
bAh: .res 1
bXl: .res 1
bX: .res 1
bY: .res 1
bFl: .res 1
bDy: .res 1
hudD: .res 1
dead: .res 1
state: .res 1
twk: .res 1
scrP: .res 1
scrX: .res 1
ttl: .res 1
k0: .res 1
k1: .res 1
; ------------------------------------------------------------
.segment "CODE"
 .word bend
 .word 2026
 .byte $9e,$32,$30,$36,$31,0
bend: .word 0
start: sei
 ldx #$ff
 txs
 lda #$35
 sta 1
 lda #$7f
 sta $dc0d
 sta $dd0d
 lda $dc0d
 lda $dd0d
 lda #0
 tax
: sta $02,x
 inx
 cpx #$f8
 bne :-
 ldx #0
: sta $c000,x
 sta $c100,x
 sta $c200,x
 sta $c300,x
 sta $c400,x
 sta $c500,x
 sta $c600,x
 inx
 bne :-
 sta $d020
 sta $d021
 sta $d015
 sta $d010
 sta $d017
 sta $d01d
 sta $d01b
 lda #$ff
 sta $d01c
 lda #0
 sta $d025
 lda #1
 sta $d026
 ldx #$18
 lda #0
: sta $d400,x
 dex
 bpl :-
 lda $dd00
 and #$fc
 ora #2
 sta $dd00
 lda #$3f
 sta $dd02
 lda #$ff
 sta $dc02
 lda #0
 sta $dc03
 ldx #NOBJ-1
: txa
 sta order,x
 lda #255
 sta dY,x
 dex
 bpl :-
 lda #40
 sta bufW
 lda #$a7
 sta rnd
 lda #$1d
 sta rnd2
 lda #<irq
 sta $fffe
 lda #>irq
 sta $ffff
 lda #<nmi
 sta $fffa
 sta $fffc
 lda #>nmi
 sta $fffb
 sta $fffd
 lda #11
 sta sI
 lda #255
 sta mNext
 lda #250
 sta $d012
 lda #$1b
 sta $d011
 lda #1
 sta $d01a
 sta $d019
 lda #0
 sta hisc
 lda #$50
 sta hisc+1
 cli
 jsr black
 jmp intro
nmi: rti
; ------------------------------------------------------------ IRQ
; Splitliste: Ausloesezeile
sTr: .byte 65,81,97,113,121,137,145,156,161,204,209,249
sPx: .byte 0,1,2,3,4,5,6,9,9,11,11,0
sKi: .byte 1,0,0,2,3,0,0,0,4,0,5,6
irq: pha
 txa
 pha
 tya
 pha
irl: ldx sI
 lda sTr,x
 sec
 sbc #4
 cmp mNext
 bcc *+5
 jmp domux
 lda sTr,x
: cmp $d012
 bcs :-
 ldy sKi,x
 bne :+
 ldy sPx,x
 lda pal,y
 nop

 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 sta $d021
 jmp sdone
: dey
 bne :+
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda pal      ; Himmel
 sta $d021
 lda pal+7
 sta $d022
 lda pal+8
 sta $d023
 jmp sdone
: dey
 bne :+
 nop
 nop
 nop
 lda pal+3    ; Laufschriftzeile
 ldy scrX
 sty $d016
 sta $d021
 jmp sdone
: dey
 bne :+
 nop
 lda pal+4    ; Berge
 ldy bSh2
 sty $d016
 sta $d021
 ldy d18m
 sty $d018
 lda pal+9
 sta $d022
 lda pal+10
 sta $d023
 jmp sdone
: dey
 bne :+
 lda pal+9    ; Wald
 ldy bSh2+1
 sty $d016
 sta $d021
 ldy d18f
 sty $d018
 lda pal+11
 sta $d022
 lda pal+12
 sta $d023
 jmp sdone
: dey
 beq *+5
 jmp botm
 lda pal+11
 ldy bSh2+2
 sty $d016
 sta $d021
 ldy d18g
 sty $d018
 lda pal+13
 sta $d022
 lda pal+14
 sta $d023
sdone: inc sI
 jmp inext
domux: ldy mI
 tya
 and #7
 tax
 lda mCc,y
 sta $d027,x
 lda mPp,y
 sta SCRN+$3f8,x
 lda $d010
 and nbit,x
 ora mMm,y
 sta $d010
 txa
 asl
 tax
 lda mXx,y
 sta $d000,x
 lda mYy,y
 sta $d001,x
 iny
 sty mI
 lda #255
 cpy mEnd
 bcs :+
 lda mLl,y
: sta mNext
inext: ldx sI
 lda sTr,x
 cmp mNext
 bcc :+
 lda mNext
: tay
 dey
 dey
 cpy $d012
 bcc irl2
 beq irl2
 sta $d012
 lda #1
 sta $d019
 pla
 tay
 pla
 tax
 pla
 rti
irl2: jmp irl
botm: lda #0
 sta $d021
 lda #$10
 sta $d016
 lda #$02
 sta $d018
 lda #0
 sta sI
 lda ready
 beq :+
 lda bufW
 sta bufR
 eor #40
 sta bufW
 lda cntW
 sta i0
 lda #0
 sta ready
 sta mt
: ldy bufR
 ldx #0
 stx $d010
: cpx i0
 bcs :+
 lda mCc,y
 sta $d027,x
 lda mPp,y
 sta SCRN+$3f8,x
 lda $d010
 ora mMm,y
 sta $d010
 txa
 asl
 tax
 lda mXx,y
 sta $d000,x
 lda mYy,y
 sta $d001,x
 txa
 lsr
 tax
 iny
 inx
 cpx #8
 bcc :-
: lda enT,x
 sta $d015
 ; Muxrest: Puffer beginnt bei 0/36 -> Slot = lfd. Nr
 sty mI
 lda bufR
 clc
 adc i0
 sta mEnd
 lda #255
 cpy mEnd
 bcs :+
 lda mLl,y
: sta mNext
 lda #65
 sta $d012
 lda #1
 sta $d019
 inc frm
 bne :+
 inc frmH
: jsr music
 pla
 tay
 pla
 tax
 pla
 rti
enT: .byte 0,1,3,7,15,31,63,127,255
nbit: .byte $fe,$fd,$fb,$f7,$ef,$df,$bf,$7f
bitT: .byte 1,2,4,8,16,32,64,128
bSh2: .byte $10,$10,$10
d18m: .byte $04
d18f: .byte $08
d18g: .byte $06
; ------------------------------------------------------------ Bild
; frame: Spritepuffer bauen, auf Bildende warten, scrollen, Eingabe
frame:
 ; aktive Objekte -> dY
 ldx #29
fr1: ldy #255
 lda oT,x
 beq :+
 ldy oY,x
: sty dY,x
 dex
 bpl fr1
 lda inv
 and #2
 beq :+
 lda #255
 sta dY
: lda bOn
 beq fr0
 ldx #9
: lda dY,x
 sec
 sbc bY
 clc
 adc #42
 cmp #64
 bcs :+
 txa
 eor frm
 lsr
 bcc :+
 lda #255
 sta dY,x
: dex
 bne :--
fr0: ; Einfuegesortierung
 ldx #1
so1: ldy order,x
 lda dY,y
 stx t0
 sty t1
so2: ldy order-1,x
 cmp dY,y
 bcs so3
 sty order,x
 dex
 bne so2
so3: ldy t1
 sty order,x
 ldx t0
 inx
 cpx #NOBJ
 bne so1
: lda ready
 bne :-
 ldy bufW
 sty t3
 lda #0
 sta t0
 sta t2
fr2: ldx t0
 cpx #NOBJ
 bcs fr9
 lda order,x
 tax
 lda dY,x
 cmp #255
 beq fr9
 lda t2
 cmp #8
 bcc fr3
 lda mYy-8,y
 clc
 adc #32
 bcs fr8
 cmp dY,x
 beq fr3
 bcs fr8
fr3: lda dY,x
 sta mYy,y
 cpy #8
 bcc :+
 lda mYy-8,y
 clc
 adc #22
 sta mLl,y
: lda oXl,x
 asl
 lda oX,x
 rol
 sta mXx,y
 lda #0
 bcc :+
 lda t2
 and #7
 stx t1
 tax
 lda bitT,x
 ldx t1
: sta mMm,y
 lda oP,x
 sta mPp,y
 lda oF,x
 beq :+
 dec oF,x
 lda #1
 .byte $2c
: lda oC,x
 sta mCc,y
 iny
 inc t2
fr8: inc t0
 bne fr2
fr9: lda t2
 sta cntW
 inc ready
; -- auf Bildende
 lda frm
: cmp frm
 beq :-
; -- Baender
 ldx #2
bd1: lda bLo,x
 clc
 adc bSl,x
 sta bLo,x
 lda bPx,x
 adc bSh,x
 cmp #8
 bcc :+
 sbc #8
 sta bPx,x
 inc bCol,x
 stx t5
 jsr shift
 ldx t5
 jmp bd2
: sta bPx,x
bd2: lda #7
 sec
 sbc bPx,x
 ora #$10
 sta bSh2,x
 dex
 bpl bd1
; -- Sterne
 lda frm
 and #7
 bne :+
 jsr random
 and #7
 tax
 ldy starO,x
 lda SCRN+80,y
 cmp #C_STAR
 bcc :+
 cmp #C_STAR+3
 bcs :+
 jsr random
 and #3
 tax
 lda starC,x
 sta $d800+80,y
:
; -- Eingabe
 lda joy
 sta joyO
 lda #$ff
 sta $dc00
 lda $dc00
 eor #$ff
 and #31
 sta t0
 lda #$fd
 sta $dc00
 lda $dc01
 tax
 and #2
 bne :+
 lda #1
 jsr orj
: txa
 and #4
 bne :+
 lda #4
 jsr orj
: txa
 and #32
 bne :+
 lda #2
 jsr orj
: lda #$fb
 sta $dc00
 lda $dc01
 and #4
 bne :+
 lda #8
 jsr orj
: lda #$ef
 sta $dc00
 lda $dc01
 tax
 and #4
 bne :+
 lda #16
 jsr orj
: txa
 and #32
 bne :+
 lda #32
 jsr orj
: lda #$7f
 sta $dc00
 lda $dc01
 and #16
 bne :+
 lda #32
 jsr orj
: lda #$ff
 sta $dc00
 lda t0
 sta joy
 ldx ttl
 beq random
 jsr scroller
random: lda rnd
 asl
 rol rnd2
 bcc :+
 eor #$2d
: adc frm
 sta rnd
 eor rnd2
 rts
orj: ora t0
 sta t0
 rts
starO: .byte 3,27,57,91,118,146,169,202
starC: .byte 1,3,6,1
; Band x um ein Zeichen weiter
shift: cpx #1
 beq sh1
 bcc sh0
 jmp sh2
.macro SH row,n,map,bnd
 .local l1
 ldx #0
l1:
 .repeat n,r
 lda SCRN+(row+r)*40+1,x
 sta SCRN+(row+r)*40,x
 .endrep
 inx
 cpx #39
 bne l1
 lda bCol+bnd
 clc
 adc #39
 and #63
 tax
 .repeat n,r
 lda map+r*64,x
 sta SCRN+(row+r)*40+39
 .endrep
 rts
.endmacro
sh0: SH 9,5,mapM,0
sh1: SH 14,6,mapF,1
sh2: SH 20,5,mapG,2
; Landschaft komplett zeichnen
land: ldy #0
ln1: tya
 clc
 adc bCol
 and #63
 tax
 .repeat 5,r
 lda mapM+r*64,x
 sta SCRN+(9+r)*40,y
 .endrep
 tya
 clc
 adc bCol+1
 and #63
 tax
 .repeat 6,r
 lda mapF+r*64,x
 sta SCRN+(14+r)*40,y
 .endrep
 tya
 clc
 adc bCol+2
 and #63
 tax
 .repeat 5,r
 lda mapG+r*64,x
 sta SCRN+(20+r)*40,y
 .endrep
 lda #9
 .repeat 5,r
 sta $d800+(9+r)*40,y
 .endrep
 lda #15
 .repeat 6,r
 sta $d800+(14+r)*40,y
 .endrep
 lda #13
 .repeat 5,r
 sta $d800+(20+r)*40,y
 .endrep
 iny
 cpy #40
 beq :+
 jmp ln1
: lda #$04
 sta d18m
 lda #$08
 sta d18f
 lda #$06
 sta d18g
 rts
; Zeichensatz A ueberall, alles schwarz, Schirm leer
cls: ldx #0
 txa
: sta SCRN,x
 sta SCRN+$100,x
 sta SCRN+$200,x
 sta SCRN+$2e8,x
 inx
 bne :-
 rts
black: jsr cls
 ldx #14
 lda #0
: sta pal,x
 sta palT,x
 dex
 bpl :-
 lda #$02
 sta d18m
 sta d18f
 sta d18g
 lda #0
 ldx #2
: sta bSl,x
 sta bSh,x
 dex
 bpl :-
 lda #$10
 sta scrX
 rts
; Himmel (Reihe 2-8) loeschen und Sterne
sky: ldx #0
 txa
: sta SCRN+80,x
 inx
 bne :-
 ldx #23
: sta SCRN+80+256,x
 dex
 bpl :-
 ldx #7
: ldy starO,x
 txa
 and #1
 clc
 adc #C_STAR
 sta SCRN+80,y
 lda #1
 sta $d800+80,y
 dex
 bpl :-
 rts
; Mond Phase A (0-4) definieren und nach (Reihe 3, Spalte 31)
moondef: asl
 tax
 lda moT,x
 sta sp0
 lda moT+1,x
 sta sp0+1
 ldy #0
: lda (sp0),y
 sta CHA+C_MOON*8,y
 iny
 cpy #200
 bne :-
 rts
moT: .repeat 5,i
 .word moons+i*200
 .endrep
moonput: ; sp1 = Schirmadresse
 lda #C_MOON
 sta t0
 ldx #5
mp1: ldy #0
mp2: lda t0
 sta (sp1),y
 inc t0
 lda sp1+1
 pha
 clc
 adc #$98
 sta sp1+1
 lda #15
 sta (sp1),y
 pla
 sta sp1+1
 iny
 cpy #5
 bne mp2
 lda sp1
 clc
 adc #40
 sta sp1
 bcc :+
 inc sp1+1
: dex
 bne mp1
 rts
; ------------------------------------------------------------ Text
.macro PR row,col,colr,txt
 .local s,e
 jsr print
 .word SCRN+row*40+col
 .byte colr
 .byte txt,$ff
.endmacro
print: pla
 sta sp0
 pla
 sta sp0+1
 ldy #1
 lda (sp0),y
 sta sp1
 iny
 lda (sp0),y
 sta sp1+1
 iny
 lda (sp0),y
 sta t0
 lda sp0
 clc
 adc #4
 sta sp0
 bcc :+
 inc sp0+1
: ldy #0
pr1: lda (sp0),y
 cmp #$ff
 beq pr2
 sta (sp1),y
 lda sp1+1
 pha
 clc
 adc #$98
 sta sp1+1
 lda t0
 sta (sp1),y
 pla
 sta sp1+1
 iny
 bne pr1
pr2: tya
 clc
 adc sp0
 tax
 lda sp0+1
 adc #0
 pha
 txa
 pha
 rts
; warte A Bilder, C=1 wenn Feuer neu gedrueckt
wait: sta k0
wa1: jsr frame
 jsr fired
 bcs wa2
 dec k0
 bne wa1
 clc
wa2: rts
fired: lda joyO
 eor #$ff
 and joy
 and #$10
 cmp #$10
 rts
; Palette A laden (Ziel) / Ueberblenden
setpal: asl
 asl
 asl
 asl
 tax
 ldy #0
: lda pals,x
 sta palT,y
 inx
 iny
 cpy #15
 bne :-
 rts
; Stufe A = Abdunklungen (0..4) pal = dunkel^A(palT)
dim: sta t4
 ldx #14
dm1: lda palT,x
 ldy t4
 beq dm3
dm2: stx t5
 tax
 lda dark,x
 ldx t5
 dey
 bne dm2
dm3: sta pal,x
 dex
 bpl dm1
 rts
dark: .byte 0,15,9,14,6,11,0,10,9,0,8,0,11,5,4,12
fadein: lda #5
 .byte $2c
fadeout: lda #$80
 sta fade
fd1: lda fade
 and #7
 jsr dim
 lda #5
 sta k1
: jsr frame
 dec k1
 bne :-
 lda fade
 bmi fd2
 dec fade
 bpl fd1
 lda #0
 sta fade
 rts
fd2: inc fade
 lda fade
 cmp #$86
 bne fd1
 rts
pals: ;     Himmel 7            Mond   Berge Wald  Boden
 .byte 0,6,6,4,8,10,7, 15,11, 4,10, 6,14, 0,11,0
 .byte 0,0,6,6,14,14,3, 15,11, 12,15, 6,14, 0,11,0
 .byte 0,9,11,11,5,5,13, 15,11, 12,5, 11,5, 0,9,0
 .byte 6,6,14,14,3,15,7, 15,11, 10,7, 2,8, 0,9,0
 .byte 0,0,0,6,6,4,14, 15,11, 11,12, 6,4, 0,11,0
; ------------------------------------------------------------ Musik
songon: sta mSong
 tax
 lda #0
 sta mPlay
 lda sgS,x
 sta mSpd
 lda sgL1,x
 sta mOl
 lda sgH1,x
 sta mOh
 lda sgL2,x
 sta mOl+1
 lda sgH2,x
 sta mOh+1
 lda sgL3,x
 sta mOl+2
 lda sgH3,x
 sta mOh+2
 ldx #2
: lda #0
 sta mOi,x
 sta mRs,x
 sta mNt,x
 sta mIn,x
 sta mOn,x
 ldy vo,x
 sta $d404,y
 jsr nxpat
 dex
 bpl :-
 lda #1
 sta mCnt
 sta mPlay
 rts
vo: .byte 0,7,14
nxpat: ; naechstes Pattern fuer Stimme x (nutzt mp)
 lda mOl,x
 sta mp
 lda mOh,x
 sta mp+1
np1: ldy mOi,x
 lda (mp),y
 cmp #$fe
 bcc np2
 beq :+
 lda #0
 sta mPlay
 sta mOn
 sta mOn+1
 sta mOn+2
 rts
: lda #0
 sta mOi,x
 beq np1
np2: tay
 lda ptL,y
 sta mPl,x
 lda ptH,y
 sta mPh,x
 lda #0
 sta mPi,x
 inc mOi,x
 rts
music: inc flt
 lda flt
 lsr
 tay
 lda sinT,y
 clc
 adc #128
 lsr
 lsr
 adc #26
 sta $d416
 lda #$81
 sta $d417
 lda #$1f
 sta $d418
 lda mPlay
 bne *+5
 jmp mu5
 dec mCnt
 beq *+5
 jmp mu5
 lda mSpd
 sta mCnt
 ldx #2
mu1: lda mRs,x
 beq mu2
 dec mRs,x
 jmp mu4
mu2: lda mPl,x
 sta mp
 lda mPh,x
 sta mp+1
 ldy mPi,x
 inc mPi,x
 lda (mp),y
 cmp #$ff
 bne :+
 jsr nxpat
 lda mPlay
 bne mu2
 beq mu5
: cmp #$80
 bcc :+
 and #$7f
 sta mRs,x
 jmp mu4
: cmp #$60
 bcc :+
 and #$1f
 sta mIn,x
 jmp mu2
: sta mNt,x
 ldy mIn,x
 lda iWv,y
 sta mWv,x
 lda iPW,y
 sta mPw,x
 lda #0
 sta mAg,x
 lda #1
 sta mOn,x
 cpx #2
 bne :+
 lda fxT
 bne mu4
: lda iAD,y
 pha
 lda iSR,y
 ldy vo,x
 sta $d406,y
 pla
 sta $d405,y
 lda #0
 sta $d404,y
mu4: dex
 bmi *+5
 jmp mu1
mu5: ; Klangfortschreibung
 ldx #2
mv1: lda mOn,x
 bne *+5
 jmp mv9x
 cpx #2
 bne :+
 lda fxT
 beq *+5
 jmp mv9x
: ldy mWv,x
 lda wtW,y
 cmp #$ff
 bne :+
 lda wtN,y
 tay
 lda wtW,y
: sta mt
 inc mWv,x
 tya
 clc
 adc #1
 sta mWv,x
 lda wtN,y
 bpl :+
 and #$7f
 jmp mv2
: clc
 adc mNt,x
mv2: sta mx
 ; Gate
 inc mAg,x
 bne :+
 dec mAg,x
: ldy mIn,x
 lda iGt,y
 beq :+
 cmp mAg,x
 bcs :+
 lda mt
 and #$fe
 sta mt
: lda iPS,y
 clc
 adc mPwl,x
 sta mPwl,x
 bcc :+
 lda mPw,x
 adc #0
 and #15
 sta mPw,x
: lda iVb,y
 beq mv3
 lda mAg,x
 cmp #14
 bcc mv3
 asl
 asl
 asl
 asl
 tay
 lda sinT,y
 cmp #$80
 ror
 cmp #$80
 ror
 ldy mx
 cmp #0
 bmi :+
 clc
 adc fqL,y
 sta mp
 lda fqH,y
 adc #0
 jmp mv4
: clc
 adc fqL,y
 sta mp
 lda fqH,y
 sbc #0
 jmp mv4
mv9x: jmp mv9
mv3: ldy mx
 lda fqL,y
 sta mp
 lda fqH,y
mv4: ldy vo,x
 sta $d401,y
 lda mp
 sta $d400,y
 lda mPwl,x
 sta $d402,y
 lda mPw,x
 sta $d403,y
 lda mt
 sta $d404,y
mv9: dex
 bmi :+
 jmp mv1
: ; Effekt auf Stimme 3
 lda fxT
 beq fx9
 dec fxT
 bne :+
 lda #0
 sta $d412
 sta mOn+2
 rts
: lda fxF
 clc
 adc fxD
 sta fxF
 sta $d40f
 lda fxW
 ldy fxT
 cpy #4
 bcs :+
 and #$fe
: sta $d412
fx9: rts
; Effekt A: 0 Schuss 1 Treffer 2 Explosion 3 Orb 4 Schaden 5 Nova 6 Gegnerschuss 7 Tipp
sfx: tay
 lda fxT
 beq :+
 lda fxP,y
 cmp fxCur
 bcc fx9
: lda fxP,y
 sta fxCur
 lda #0
 sta $d412
 lda fxA,y
 sta $d413
 lda fxS,y
 sta $d414
 lda #8
 sta $d411
 lda fxV,y
 sta fxF
 lda fxDl,y
 sta fxD
 lda fxWv,y
 sta fxW
 lda fxLn,y
 sta fxT
 rts
fxCur: .byte 0
fxP:  .byte 0,1,3,4,6,7,1,0
fxA:  .byte $05,$04,$0a,$08,$0b,$1c,$07,$02
fxS:  .byte $00,$00,$00,$40,$00,$a9,$00,$00
fxV:  .byte 60,30,26,40,50,8,20,90
fxDl: .byte 251,250,255,4,254,3,2,0
fxWv: .byte $41,$81,$81,$11,$81,$21,$41,$11
fxLn: .byte 7,5,18,12,26,50,9,4
; ------------------------------------------------------------ Intro
clrobj: ldx #NOBJ-1
 lda #0
: sta oT,x
 sta oF,x
 sta oU,x
 sta oUl,x
 sta oV,x
 sta oVl,x
 sta oXl,x
 cpx #30
 bcc :+
 lda #255
 sta dY,x
 lda #0
: dex
 bpl :--
 sta inv
 sta bOn
 rts
eyes: ; A = Zeiger Offset
 clc
 adc #P_EYE
 sta oP+1
 sta oP+2
 rts
intro: jsr clrobj
 lda #0
 sta ttl
 jsr black
 lda #0
 jsr songon
 lda #$ff
 sta $d01c
 lda #1
 sta oT+1
 sta oT+2
 lda #78
 sta oX+1
 lda #95
 sta oX+2
 lda #110
 sta oY+1
 sta oY+2
 lda #7
 sta oC+1
 sta oC+2
 lda #3
 jsr eyes
 lda #40
 jsr wait
 bcc *+5
 jmp iskip
 lda #2
 jsr eyes
 lda #6
 jsr wait
 lda #1
 jsr eyes
 lda #5
 jsr wait
 lda #0
 jsr eyes
 lda #40
 jsr wait
 bcs iskip
 ; Blinzeln
 lda #2
 jsr eyes
 lda #4
 jsr wait
 lda #3
 jsr eyes
 lda #5
 jsr wait
 lda #0
 jsr eyes
 lda #16
 jsr wait
 bcs iskip
 lda #0
 sta twk
: ldx twk      ; Buchstaben
 lda studio,x
 sta SCRN+14*40+12,x
 lda #7
 sta $d800+14*40+12,x
 lda #7
 jsr sfx
 lda #7
 jsr wait
 bcs iskip
 inc twk
 lda twk
 cmp #16
 bne :-
 PR 17,14,3,"PRAESENTIERT"
 lda #60
 jsr wait
 bcs iskip
 lda #3
 jsr eyes
 lda #5
 jsr wait
 lda #0
 jsr eyes
 lda #50
 jsr wait
iskip: ; --- Geschichte
 jsr clrobj
 jsr black
 lda #1
 jsr songon
 lda #4
 jsr moondef
 lda #<(SCRN+3*40+17)
 sta sp1
 lda #>(SCRN+3*40+17)
 sta sp1+1
 lda #15
 sta palT+7
 lda #11
 sta palT+8
 jsr moonput
 jsr moth
 lda #0
 sta oX
 lda #200
 sta oY
 lda #0
 sta twk
st1: ldx twk
 lda stL,x
 sta sp0
 lda stH,x
 sta sp0+1
 ldy #0
 sty scrP
st2: ldy scrP
 lda (sp0),y
 cmp #$ff
 beq st3
 pha
 lda twk
 asl
 tax
 lda rowA,x
 sta sp1
 lda rowA+1,x
 sta sp1+1
 pla
 sta (sp1),y
 tax
 lda sp1+1
 clc
 adc #$98
 sta sp1+1
 lda #1
 sta (sp1),y
 inc scrP
 lda sp0
 pha
 lda sp0+1
 pha
 jsr stmove
 lda #1
 jsr wait
 pla
 sta sp0+1
 pla
 sta sp0
 bcs stx9
 bcc st2
st3: lda #25
 sta k1
: jsr stmove
 lda #1
 jsr wait
 bcs stx9
 dec k1
 bne :-
 ldx twk
 lda stM,x
 bmi :+
 jsr moondef
 lda #2
 jsr sfx
: inc twk
 lda twk
 cmp #7
 beq *+5
 jmp st1
 lda #90
 sta k1
: jsr stmove
 lda #1
 jsr wait
 bcs stx9
 dec k1
 bne :-
stx9: jmp title
stmove: lda oX
 cmp #150
 bcs :+
 lda oXl
 adc #$60
 sta oXl
 bcc :+
 inc oX
: jsr mothfr
 lda frm
 asl
 tay
 lda sinT,y
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 adc #205
 sta oY
 rts
stL: .byte <s1,<s2,<s3,<s4,<s5,<s6,<s7
stH: .byte >s1,>s2,>s3,>s4,>s5,>s6,>s7
stM: .byte 255,3,2,1,0,255,255
rowA: .word SCRN+9*40+5,SCRN+10*40+5,SCRN+11*40+5,SCRN+12*40+5,SCRN+14*40+5,SCRN+16*40+5,SCRN+17*40+5
studio: .byte "KAUZWERK STUDIOS"
s1: .byte "ES WAR EINMAL EIN MOND...",$ff
s2: .byte "BIS VIER WAECHTER DER TIEFE",$ff
s3: .byte "SEIN LICHT ZERBRACHEN",$ff
s4: .byte "UND ES UNTER SICH TEILTEN.",$ff
s5: .byte "SEITHER IST ALLES DUNKEL.",$ff
s6: .byte "NUR EIN KLEINER FALTER",$ff
s7: .byte "FLIEGT NOCH.",$ff
moth: lda #1
 sta oT
 lda #7
 sta oC
 rts
mothfr: lda frm
 lsr
 lsr
 and #3
 clc
 adc #P_MOTH
 sta oP
 rts
; ------------------------------------------------------------ Titel
title: jsr clrobj
 jsr black
 jsr cls
 lda #4
 jsr setpal
 lda #0
 sta stage
 ldx #2
: lda spdL,x
 sta bSl,x
 lda spdH,x
 sta bSh,x
 dex
 bpl :-
 jsr land
 jsr sky
 ldx #0
: lda logo,x
 sta SCRN+3*40+11,x
 lda logo+LOGOW,x
 sta SCRN+4*40+11,x
 lda logo+LOGOW*2,x
 sta SCRN+5*40+11,x
 lda logo+LOGOW*3,x
 sta SCRN+6*40+11,x
 inx
 cpx #LOGOW
 bne :-
 lda mSong
 cmp #1
 beq :+
 lda #1
 jsr songon
: ldx #39
 lda #3
: sta $d800+8*40,x
 dex
 bpl :-
 lda #0
 sta scrP
 lda #8
 sta scrX2
 inc ttl
 jsr hudhi
 jsr moth
 lda #20
 sta oX
 lda #170
 sta oY
 jsr fadein
ti1: lda frm
 and #32
 beq :+
 PR 1,13,7,"FEUER = START "
 jmp ti2
: PR 1,13,7,"              "
ti2: ; Logofarben laufen
 ldx #0
ti3: txa
 lsr
 lsr
 sta t0
 lda frm
 lsr
 lsr
 lsr
 clc
 adc t0
 and #15
 tay
 lda logC,y
 sta $d800+3*40+11,x
 lda logC+1,y
 sta $d800+4*40+11,x
 lda logC+2,y
 sta $d800+5*40+11,x
 lda logC+3,y
 sta $d800+6*40+11,x
 inx
 cpx #LOGOW
 bne ti3
 ; Falter und Gluehwuermchen
 jsr mothfr
 lda frm
 tay
 lda sinT,y
 jsr asr2
 adc #150
 sta oY
 tya
 asl
 tay
 lda sinT,y
 jsr asr2
 clc
 adc #80
 sta oX
 ldx #2
ti4: txa
 lsr
 ror
 ora #$20
 sta t0
 lda frm
 clc
 adc t0
 sta t1
 tay
 lda sinT,y
 jsr asr2
 clc
 adc #165
 sta oY,x
 tya
 clc
 adc #70
 tay
 lda sinT,y
 cmp #$80
 ror
 clc
 adc #88
 sta oX,x
 lda frm
 lsr
 lsr
 and #1
 clc
 adc #P_GLOW
 sta oP,x
 lda #13
 sta oC,x
 lda #3
 sta oT,x
 dex
 beq *+5
 jmp ti4
 jsr frame
 jsr fired
 bcs :+
 jmp ti1
: lda #5
 jsr sfx
 lda #0
 sta ttl
 jsr fadeout
 jmp newgame
asr2: cmp #$80
 ror
 cmp #$80
 ror
 clc
 rts
logC: .byte 1,1,7,7,5,3,3,4,4,2,2,4,4,3,5,7,1,1,7,7
scrX2: .byte 0
scroller: dec scrX2
 bpl sc2
 lda #7
 sta scrX2
 ldx #0
: lda SCRN+8*40+1,x
 sta SCRN+8*40,x
 inx
 cpx #39
 bne :-
 ldx scrP
 lda sctx,x
 cmp #$ff
 bne :+
 ldx #0
 lda sctx
: sta SCRN+8*40+39
 inx
 stx scrP
sc2: lda scrX2
 ora #$10
 sta scrX
 rts
sctx: .byte "JOYSTICK IN PORT 2 ODER W A S D + J ...  LEERTASTE ODER K = LICHTNOVA BEI VOLLER LEISTE ...  SAMMLE LICHT, ES IST WAFFE UND SCHILD ZUGLEICH ...  HOL DEN MOND ZURUECK!  ...  KAUZWERK STUDIOS 2026        ",$ff
; ------------------------------------------------------------ HUD
hudhi: PR 0,1,3,"PUNKTE"
 PR 0,25,3,"REKORD"
 ldx #2
 ldy #0
: lda hisc,x
 jsr hex2
 sta SCRN+33,y
 lda t0
 sta SCRN+32,y
 lda #1
 sta $d800+32,y
 sta $d800+33,y
 iny
 iny
 dex
 bpl :-
hudsc: ldx #2
 ldy #0
: lda score,x
 jsr hex2
 sta SCRN+9,y
 lda t0
 sta SCRN+8,y
 lda #1
 sta $d800+8,y
 sta $d800+9,y
 iny
 iny
 dex
 bpl :-
 lda #1
 sta $d800+14
 sta $d800+38
 lda #27
 sta SCRN+14
 sta SCRN+38
 rts
hex2: pha
 lsr
 lsr
 lsr
 lsr
 clc
 adc #27
 sta t0
 pla
 and #15
 clc
 adc #27
 rts
hud: lda frm      ; reihum auffrischen
 and #3
 beq hudsc
 cmp #1
 beq hu1
 cmp #2
 beq hu2
 ; Leben + Multiplikator
 ldx #0
: lda #0
 cpx lives
 bcs :+
 lda #C_LIFE
: sta SCRN+40+32,x
 lda #7
 sta $d800+40+32,x
 inx
 cpx #6
 bne :--
 lda #24
 sta SCRN+17
 lda mult
 clc
 adc #27
 sta SCRN+18
 lda #7
 sta $d800+17
 sta $d800+18
 rts
hu1: ldx #0     ; Licht
 lda light
 lsr
 lsr
 sta t0
: lda #C_BAR+1
 cpx t0
 bcs :+
 lda #C_BAR
: sta SCRN+40+7,x
 lda light
 cmp #32
 bcs hu1f
 lda #7
 bne hu1g
hu1f: lda frm
 lsr
 lsr
 and #1
 clc
 adc #1
 bne :+
 lda #1
: cmp #2
 bne hu1g
 lda #3
hu1g: sta $d800+40+7,x
 inx
 cpx #8
 bne :---
 rts
hu2: lda bOn
 beq hu2z
 lda bHP
 lsr
 lsr
 lsr
 clc
 adc #1
hu2z: sta t0
 ldx #0
: lda #0
 cpx t0
 bcs :+
 lda #C_BAR
: sta SCRN+40+17,x
 lda #2
 sta $d800+40+17,x
 inx
 cpx #14
 bne :--
hu2e: rts
hudst: PR 1,1,3,"LICHT"
 jmp hudhi
; Punkte: A = BCD-Zehner, mal Multiplikator
addsc: sta t0
 ldy mult
 sed
: lda score
 clc
 adc t0
 sta score
 lda score+1
 adc #0
 sta score+1
 lda score+2
 adc #0
 sta score+2
 dey
 bne :-
 cld
 rts
; ------------------------------------------------------------ Spiel
spdL: .byte $60,$20,$80
spdH: .byte 0,1,2
newgame: lda #0
 sta score
 sta score+1
 sta score+2
 sta stage
 sta loopN
 sta chain
 lda #1
 sta mult
 lda #3
 sta lives
 lda #8
 sta light
newstage: jsr clrobj
 jsr black
 jsr cls
 lda stage
 jsr setpal
 ldx #2
: lda spdL,x
 sta bSl,x
 lda spdH,x
 sta bSh,x
 dex
 bpl :-
 jsr land
 jsr sky
 lda stage
 jsr moondef
 lda #<(SCRN+3*40+32)
 sta sp1
 lda #>(SCRN+3*40+32)
 sta sp1+1
 jsr moonput
 jsr hudst
 jsr moth
 lda #30
 sta oX
 lda #140
 sta oY
 jsr mothfr
 lda stage
 and #1
 clc
 adc #2
 jsr songon
 ldx stage
 lda wavS,x
 sta wtp
 lda #0
 sta wCnt
 sta wDone
 sta wPass
 sta dead
 lda #30
 sta wPau
 jsr stname
 jsr fadein
 lda #100
 sta twk
 jmp gloop
stname: lda stage
 asl
 tax
 lda snT,x
 sta sp0
 lda snT+1,x
 sta sp0+1
 ldy #0
: lda (sp0),y
 sta SCRN+5*40+8,y
 lda #1
 sta $d800+5*40+8,y
 iny
 cpy #22
 bne :-
 rts
snT: .word n1,n2,n3,n4
n1: .byte "NACHT 1 - DAEMMERWALD "
n2: .byte "NACHT 2 - FROSTGIPFEL "
n3: .byte "NACHT 3 - GIFTNEBEL   "
n4: .byte "NACHT 4 - LETZTE GLUT "
clrtx: ldy #21
 lda #0
: sta SCRN+5*40+8,y
 dey
 bpl :-
 rts
gloop: jsr frame
 lda twk
 beq :+
 dec twk
 bne :+
 jsr clrtx
: jsr player
 jsr spawner
 jsr objs
 lda bOn
 beq :+
 jsr boss
: jsr hits
 jsr hud
 lda dead
 beq gloop
 dec dead
 bne gloop
 lda state       ; 1 = Leben verloren, 2 = Boss besiegt
 cmp #2
 bne :+
 jmp stclear
: lda lives
 bne :+
 jmp gameover
: lda #1
 sta oT
 lda #30
 sta oX
 lda #140
 sta oY
 lda #120
 sta inv
 lda #8
 sta light
 lda #0
 sta state
 jmp gloop
; Spieler
player: lda inv
 beq :+
 dec inv
: lda oT
 bne :+
 rts
: lda joy
 lsr
 bcc :+
 ldy oY
 cpy #70
 bcc :+
 dec oY
 dec oY
: lsr
 bcc :+
 ldy oY
 cpy #224
 bcs :+
 inc oY
 inc oY
: lsr
 bcc :+
 ldy oX
 cpy #17
 bcc :+
 dec oX
: lsr
 bcc :+
 ldy oX
 cpy #150
 bcs :+
 inc oX
: jsr mothfr
 lda rate
 beq :+
 dec rate
: lda state
 cmp #2
 beq plr
 lda joy
 and #16
 beq pl5
 lda rate
 bne pl5
 lda #0
 jsr sfx
 lda light
 lsr
 lsr
 lsr
 tay
 lda ratT,y
 sta rate
 cpy #1
 beq pl2
 bcs pl3
 lda #0
 ldy #0
 jsr shot
 jmp pl5
pl2: lda #0
 ldy #6
 jsr shot
 lda #0
 ldy #250
 jsr shot
 jmp pl5
pl3: lda #0
 ldy #0
 jsr shot
 lda #1
 ldy #4
 jsr shot
 lda #$ff
 ldy #252
 jsr shot
pl5: lda joy
 and #32
 beq plr
 lda light
 cmp #32
 bcc plr
 jmp nova
plr: rts
ratT: .byte 9,9,10,7,6
shot: sta t0       ; vy, y-Versatz
 sty t1
 ldx #9
: lda oT,x
 beq :+
 dex
 bne :-
 rts
: lda #2
 sta oT,x
 lda oX
 clc
 adc #7
 sta oX,x
 lda oY
 clc
 adc t1
 sta oY,x
 lda #5
 sta oU,x
 lda #0
 sta oUl,x
 sta oVl,x
 sta oA,x
 sta oF,x
 lda t0
 sta oV,x
 lda #P_SHOT
 sta oP,x
 lda #7
 sta oC,x
 rts
nova: lda #14
 sta light
 lda #5
 jsr sfx
 ldx #20
: lda oT,x
 beq :+
 jsr boom
: inx
 cpx #27
 bne :--
 ldx #10
: lda oT,x
 cmp #10
 bcc :+
 lda #8
 sta t2
 jsr hurt
: inx
 cpx #20
 bne :--
 lda bOn
 beq :+
 lda #12
 jsr bosshit
: lda #20
 sta inv
 lda #$40
 sta fade
 rts
; Objektbewegung
objs: lda fade     ; Novaschein
 beq ob0
 cmp #$40
 bcc ob0
 inc fade
 cmp #$4c
 bcc :+
 lda #0
 sta fade
 jsr dim
 jmp ob0
: and #15
 lsr
 tax
 lda novC,x
 sta pal+6
 sta pal+5
 lda novC+1,x
 sta pal+4
 sta pal+3
 lda novC+2,x
 sta pal+2
 sta pal+1
ob0: ldx #29
ob1: lda oT,x
 beq ob8
 asl
 tay
 lda obT,y
 sta sp0
 lda obT+1,y
 sta sp0+1
 inc oA,x
 jsr callsp
 lda oT,x
 beq ob8
 ; Bewegung
 cpx #0
 beq ob8
 lda oXl,x
 clc
 adc oUl,x
 sta oXl,x
 lda oX,x
 adc oU,x
 sta oX,x
 cmp #190
 bcc :+
 lda #0
 sta oT,x
: lda oYl,x
 clc
 adc oVl,x
 sta oYl,x
 lda oY,x
 adc oV,x
 cmp #228
 bcs ob7
 cmp #66
 bcs :+
ob7: cpx #10
 bcc ob6
 cpx #20
 bcc ob8      ; Gegner bleiben im Feld
ob6: lda #0
 sta oT,x
 beq ob8
: sta oY,x
ob8: dex
 bpl ob1
 rts
callsp: jmp (sp0)
novC: .byte 1,7,3,14,4,6,6,4,6
obT: .word o_r,o_r,o_shot,o_boom,o_ebul,o_orb,o_r,o_r,o_r,o_r,o_gnat,o_bat,o_wasp,o_wisp,o_beet,o_glow
o_r: rts
o_shot: lda oA,x
 lsr
 and #1
 clc
 adc #P_SHOT
 sta oP,x
 rts
o_boom: lda oA,x
 lsr
 lsr
 cmp #6
 bcc :+
 lda #0
 sta oT,x
 rts
: adc #P_EXPL
 sta oP,x
 rts
o_ebul: lda oA,x
 lsr
 lsr
 and #1
 clc
 adc #P_EBUL
 sta oP,x
 rts
o_orb: lda oA,x
 lsr
 lsr
 and #3
 clc
 adc #P_ORB
 sta oP,x
 ; Anziehung in der Naehe
 lda oT
 beq o_r
 lda oX,x
 sec
 sbc oX
 bcs :+
 eor #$ff
 adc #1
: cmp #26
 bcs or2
 lda oY,x
 cmp oY
 beq or2
 bcs :+
 inc oY,x
 bcc or2
: dec oY,x
or2: rts
; vy = sin(A)<<t2
sinvy: tay
 lda sinT,y
 sta oVl,x
 ldy #0
 cmp #$80
 bcc :+
 dey
: tya
 sta oV,x
 ldy t2
 beq sv9
: asl oVl,x
 rol oV,x
 dey
 bne :-
sv9: rts
anim2: ; A = Basiszeiger; 2 Bilder
 sta t0
 lda oA,x
 lsr
 and #1
 clc
 adc t0
 sta oP,x
 rts
o_gnat: lda #P_GNAT
 jsr anim2
 lda #1
 sta t2
 lda oA,x
 asl
 asl
 jmp sinvy
o_bat: lda oA,x
 lsr
 lsr
 and #3
 clc
 adc #P_BAT
 sta oP,x
 lda #2
 sta t2
 lda oA,x
 asl
 jmp sinvy
o_wasp: lda #P_WASP
 jsr anim2
 lda oA,x
 cmp #38
 bcc owr
 beq ow1
 cmp #62
 beq ow2
owr: rts
ow1: lda #0       ; stehen
 sta oU,x
 sta oUl,x
 rts
ow2: lda #$fd     ; Sturzflug
 sta oU,x
 lda #$80
 sta oUl,x
 lda oY
 sec
 sbc oY,x
 ldy #0
 bcs :+
 dey
: pha
 tya
 sta oV,x
 pla
 asl
 rol oV,x
 asl
 rol oV,x
 sta oVl,x
 rts
o_wisp: lda oA,x
 lsr
 lsr
 lsr
 and #3
 cmp #3
 bne :+
 lda #1
: clc
 adc #P_WISP
 sta oP,x
 lda #0
 sta t2
 lda oA,x
 asl
 jsr sinvy
 lda oA,x
 and #63
 cmp #40
 bne owr
 lda oX,x
 cmp #60
 bcc owr
 jmp aimed
o_beet: lda oA,x
 lsr
 lsr
 lsr
 and #1
 clc
 adc #P_BEET
 sta oP,x
 lda oA,x
 and #127
 cmp #60
 bne owr
 lda oX,x
 cmp #70
 bcs *+5
 jmp owr
 jmp aimed
o_glow: lda #P_GLOW
 jsr anim2
 lda #2
 sta t2
 lda oA,x
 asl
 asl
 jmp sinvy
; Gegnerschuss von Objekt x auf Spieler
aimed: lda oX,x
 sta t0
 lda oY,x
 sta t1
aimxy: stx k1
 jsr dir16
 jsr efire
 ldx k1
 rts
; Richtung von t0,t1 zum Falter -> A 0..15
dir16: ldy #0
 lda oX
 sec
 sbc t0
 bcs :+
 eor #$ff
 adc #1
 ldy #2
: sta t2
 lda oY
 sec
 sbc t1
 bcs :+
 eor #$ff
 adc #1
 iny
: lsr
 sta t3
 lda t2
 lsr
 lsr
 cmp t3
 ldx #0
 bcs dr1
 lda t2
 lsr
 adc t2          ; ~ .7 ... Schwellen grob
 lsr
 inx
 cmp t3
 bcs dr1
 lda t2
 lsr
 adc t2
 inx
 cmp t3
 bcs dr1
 inx
 lda t2
 asl
 asl
 bcs dr1
 cmp t3
 bcs dr1
 inx
dr1: stx t2
 cpy #0
 beq dq0
 cpy #1
 beq dq1
 cpy #2
 beq dq2
 lda #8         ; links oben
 clc
 adc t2
 rts
dq0: txa          ; rechts unten
 rts
dq1: lda #16      ; rechts oben
 sec
 sbc t2
 and #15
 rts
dq2: lda #8       ; links unten
 sec
 sbc t2
 rts
; Kugel ab t0,t1 Richtung A
efire: sta t2
 ldy #26
: lda oT,y
 beq :+
 dey
 cpy #19
 bne :-
 rts
: lda #4
 sta oT,y
 lda t0
 sta oX,y
 lda t1
 sta oY,y
 lda #0
 sta oA,y
 sta oF,y
 sta oXl,y
 lda #10
 sta oC,y
 lda #P_EBUL
 sta oP,y
 lda t2
 and #15
 tax
 lda loopN
 bne ef2
 lda d1xl,x
 sta oUl,y
 lda d1xh,x
 sta oU,y
 lda d1yl,x
 sta oVl,y
 lda d1yh,x
 sta oV,y
 lda #6
 sty t2
 jsr sfx
 rts
ef2: lda d2xl,x
 sta oUl,y
 lda d2xh,x
 sta oU,y
 lda d2yl,x
 sta oVl,y
 lda d2yh,x
 sta oV,y
 rts
boom: lda #3      ; Objekt x explodiert
 sta oT,x
 lda #0
 sta oA,x
 sta oU,x
 sta oV,x
 sta oVl,x
 sta oUl,x
 sta oF,x
 lda #P_EXPL
 sta oP,x
 rts
; Lichtkugel bei Objekt x
orb: ldy #29
: lda oT,y
 beq :+
 dey
 cpy #26
 bne :-
 rts
: lda #5
 sta oT,y
 lda oX,x
 sta oX,y
 lda oY,x
 sta oY,y
 lda #0
 sta oV,y
 sta oVl,y
 sta oA,y
 sta oF,y
 lda #$ff
 sta oU,y
 lda #$60
 sta oUl,y
 lda #7
 sta oC,y
 lda #P_ORB
 sta oP,y
 rts
; Schaden t2 an Gegner x
hurt: lda oH,x
 sec
 sbc t2
 sta oH,x
 beq :+
 bcc :+
 lda #3
 sta oF,x
 lda #1
 jmp sfx
: lda oT,x
 sta t3
 sec
 sbc #10
 tay
 lda eSc,y
 jsr addsc
 inc chain
 lda chain
 and #7
 bne :+
 lda mult
 cmp #8
 bcs :+
 inc mult
: lda t3
 cmp #15
 beq hu5
 cmp #14
 beq hu5
 lda chain
 and #3
 bne hu6
hu5: jsr orb
hu6: jsr boom
 lda #2
 jmp sfx
;         Muecke Fled Wespe Irrl Kaefer Gluehw
eSc: .byte $01,$02,$03,$04,$08,$05
eHp: .byte 1,2,2,4,8,1
eCo: .byte 3,4,8,14,5,13
eUl: .byte $c0,$20,$00,$80,$90,$00
eUh: .byte $fe,$ff,$ff,$ff,$ff,$ff
; Wellen
spawner: lda state
 bne sw9
 lda wCnt
 bne sw3
 lda wPau
 beq sw1
 lda frm
 and #1
 bne sw9
 dec wPau
 rts
sw1: lda wDone
 bne sw9
 ldy wtp
 lda waves,y
 cmp #$ff
 bne swa
 lda wPass
 bne sw8
 inc wPass
 ldx stage
 lda wavS,x
 sta wtp
 rts
swa: lda waves+1,y
 sta wCnt
 lda waves+4,y
 sta wDy
 lda waves+3,y
 sta wY
 lda wPass
 beq :+
 lda #0
 sec
 sbc wDy
 sta wDy
 lda #37
 sec
 sbc wY
 sta wY
: lda #1
 sta wTim
 rts
sw8: ; Boss, sobald Feld leer
 ldx #19
: lda oT,x
 bne sw9
 dex
 cpx #9
 bne :-
 inc wDone
 jmp bossini
sw3: dec wTim
 beq :+
sw9: rts
: ldy wtp
 lda waves+2,y
 sta wTim
 lda waves,y
 sta t1
 ldx #19
: lda oT,x
 beq :+
 dex
 cpx #9
 bne :-
 inc wTim
 rts
: lda t1
 clc
 adc #10
 sta oT,x
 lda #180
 sta oX,x
 lda wY
 sta oY,x
 clc
 adc wDy
 sta wY
 lda waves+5,y
 sta t2
 lda #0
 sta oA,x
 sta oXl,x
 sta oYl,x
 sta oV,x
 sta oVl,x
 sta oF,x
 ldy t1
 lda eHp,y
 clc
 adc loopN
 sta oH,x
 lda eCo,y
 sta oC,x
 lda eUl,y
 sta oUl,x
 lda eUh,y
 sta oU,x
 dec wCnt
 bne sw9
 lda t2
 sta wPau
 lda wtp
 clc
 adc #6
 sta wtp
 rts
; Typ, Anzahl, Abstand, y, dy, Pause   (Muecke0 Fled1 Wespe2 Irrlicht3 Kaefer4 Gluehw5)

.macro WV p1,p2,p3,p4,p5,p6
 .byte p1,p2,p3,p4,<(p5),p6
.endmacro
waves:
w1: WV 0,5,14,110,0,50
 WV 0,5,14,180,0,40
 WV 5,1,10,140,0,40
 WV 1,4,24,120,20,60
 WV 0,6,12,90,20,50
 WV 5,2,40,170,-40,50
 WV 2,3,30,100,40,70
 WV 1,5,20,170,-12,60
 WV 3,1,10,140,0,80
 WV 0,8,10,200,-14,30
 .byte $ff
w2: WV 1,5,18,100,22,50
 WV 5,2,30,140,30,30
 WV 3,2,50,100,80,70
 WV 2,4,24,90,36,60
 WV 0,8,9,130,0,30
 WV 4,1,10,140,0,90
 WV 1,6,16,200,-16,40
 WV 3,2,30,120,50,70
 WV 5,3,20,100,40,40
 .byte $ff
w3: WV 2,5,18,90,30,40
 WV 4,2,60,100,80,80
 WV 5,3,20,170,-30,30
 WV 0,10,8,80,14,30
 WV 3,3,40,90,50,80
 WV 1,7,14,150,0,40
 WV 2,5,14,210,-28,50
 WV 4,2,40,170,-60,90
 WV 5,3,20,110,30,30
 .byte $ff
w4: WV 0,10,7,100,10,20
 WV 3,3,30,90,45,60
 WV 5,3,18,140,20,20
 WV 2,6,12,80,26,40
 WV 4,3,40,90,55,80
 WV 1,8,12,120,10,30
 WV 5,3,18,190,-30,20
 WV 3,3,24,200,-50,70
 WV 2,7,10,215,-22,50
 .byte $ff
wavS: .byte w1-waves,w2-waves,w3-waves,w4-waves
.assert w4-waves<200,error
; ------------------------------------------------------------ Boss
bossini: lda #4
 jsr songon
 lda #1
 sta bOn
 lda #0
 sta bAg
 sta bAh
 sta bFl
 sta bXl
 lda #200
 sta bX
 lda #130
 sta bY
 ldx stage
 lda bHps,x
 ldy loopN
 beq :+
 lda #111
: sta bHP
 lda #110
 sta twk
 lda stage
 asl
 tax
 lda bnT,x
 sta sp0
 lda bnT+1,x
 sta sp0+1
 ldy #0
: lda (sp0),y
 sta SCRN+5*40+8,y
 lda #7
 sta $d800+5*40+8,y
 iny
 cpy #22
 bne :-
 rts
bnT: .word b1,b2,b3,b4
b1: .byte "ARACHNA, DIE WEBERIN  "
b2: .byte "FROSTFUERST NOKTUR    "
b3: .byte "STRIX, DIE GIFTEULE   "
b4: .byte "UMBRA, DER LETZTE     "
bHps: .byte 63,79,95,111
bCo: .byte 10,14,13,4
bPt: .byte P_SPID,P_KBAT,P_OWL,P_DARK
boss: inc bAg
 bne :+
 inc bAh
: lda state
 cmp #2
 bne bs1
 jmp bdie
bs1: ; Bahn
 lda bX
 cmp #141
 bcc :+
 dec bX
 jmp bs2
: lda bAg
 tay
 lda sinT,y
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 ldy stage
 cpy #2
 bcc :+
 cmp #$80
 rol        ; weiter ausholen ab Nacht 3
: clc
 adc #124
 sta bX
bs2: lda bAg
 ldy stage
 beq :+
 asl
: tay
 lda sinT,y
 cmp #$80
 ror
 clc
 adc #146
 sta bY
 ; Angriffe
 lda oT
 bne :+
 jmp bdraw
: lda bX
 sec
 sbc #6
 sta t0
 lda bY
 sta t1
 lda stage
 beq ba0
 cmp #1
 beq ba1
 cmp #2
 beq ba2
 ; Umbra: Kreis + Zielschuss
 lda bAg
 and #127
 bne *+5
 jmp ring
 and #31
 cmp #16
 beq bas
 jmp bdraw
ba0: lda bAg
 and #31
 beq bas
 lda bAg
 cmp #120
 beq fan
 jmp bdraw
ba1: lda bAg
 and #63
 beq fan
 cmp #32
 bne bdraw
 ; ruft Fledermaeuse
 ldx #19
 lda oT,x
 bne bdraw
 lda #11
 sta oT,x
 lda t0
 sta oX,x
 lda t1
 sta oY,x
 lda #0
 sta oA,x
 sta oF,x
 lda #2
 sta oH,x
 lda #14
 sta oC,x
 lda #$ff
 sta oU,x
 lda #0
 sta oUl,x
 beq bdraw
ba2: lda bAg
 and #7
 bne bdraw
 lda bAg
 and #32
 beq bdraw
bas: jsr dir16
 jsr efire
 jmp bdraw
fan: jsr dir16
 sta k0
 jsr efire
 lda k0
 clc
 adc #1
 jsr efire
 lda k0
 sec
 sbc #1
 jsr efire
 jmp bdraw
ring: lda #5
 sta k0
: lda k0
 jsr efire
 inc k0
 lda k0
 cmp #12
 bne :-
bdraw: ; 6 Teile in Slots 30-35
 ldx stage
 lda bAg
 lsr
 lsr
 lsr
 and #3
 cpx #0
 bne :+
 and #1
: cmp #3
 bne :+
 lda #1
: sta t0
 asl
 adc t0
 asl
 adc bPt,x
 sta t0
 lda bCo,x
 sta t1
 lda bFl
 beq :+
 dec bFl
 lda #1
 sta t1
: ldx #0
bdr1: lda t0
 sta oP+30,x
 inc t0
 lda t1
 sta oC+30,x
 lda #0
 sta oF+30,x
 sta oXl+30,x
 lda bX
 clc
 adc bOx,x
 sta oX+30,x
 cmp #176
 lda bY
 bcc :+
 lda #255
 bne :++
: clc
 adc bOy,x
: sta dY+30,x
 inx
 cpx #6
 bne bdr1
 rts
bOx: .byte <(-18),<(-6),6,<(-18),<(-6),6
bOy: .byte <(-21),<(-21),<(-21),0,0,0
; Treffer A am Boss
bosshit: sta t2
 lda state
 bne bh9
 lda bX
 cmp #160
 bcs bh9
 lda #2
 sta bFl
 lda bHP
 sec
 sbc t2
 sta bHP
 beq :+
 bcc :+
 lda #1
 jmp sfx
: lda #0
 sta bHP
 lda #2
 sta state
 lda #200
 sta dead
 lda #0
 sta bAg
 ldx #26
: lda oT,x
 beq :+
 jsr boom
: dex
 cpx #19
 bne :--
bh9: rts
bdie: ; Boss zerplatzt
 lda bAg
 and #7
 bne :+
 lda #0
 sta fxT
 lda #2
 jsr sfx
 ldx #19
bd3: lda oT,x
 beq bd4
 dex
 cpx #9
 bne bd3
 beq :+
bd4: jsr random
 and #31
 clc
 adc bX
 sec
 sbc #20
 sta oX,x
 jsr random
 and #31
 clc
 adc bY
 sec
 sbc #18
 sta oY,x
 lda #7
 sta oC,x
 jsr boom
: lda bAg
 cmp #90
 bcs :+
 and #2
 sta bFl
 jmp bdraw
: ldx #5
 lda #255
: sta dY+30,x
 dex
 bpl :-
 rts
; ------------------------------------------------------------ Kollision
hits: ldx #9     ; Schuesse
hi1: lda oT,x
 cmp #2
 beq :+
hi1n: dex
 bne hi1
 jmp hi5
: lda oX,x
 sta t0
 lda oY,x
 sta t1
 ldy #19
hi2: lda oT,y
 cmp #10
 bcc hi3
 lda oX,y
 sec
 sbc t0
 clc
 adc #8
 cmp #17
 bcs hi3
 lda oY,y
 sec
 sbc t1
 clc
 adc #12
 cmp #25
 bcs hi3
 lda #0
 sta oT,x
 stx k1
 tya
 tax
 lda #1
 sta t2
 jsr hurt
 ldx k1
 jmp hi1n
hi3: dey
 cpy #9
 bne hi2
 lda bOn
 beq hi1n
 lda t0
 sec
 sbc bX
 clc
 adc #18
 cmp #30
 bcs hi1n
 lda t1
 sec
 sbc bY
 clc
 adc #28
 cmp #42
 bcs hi1n
 lda #0
 sta oT,x
 stx k1
 lda #1
 jsr bosshit
 ldx k1
 jmp hi1n
hi5: lda oT
 bne :+
hi9: rts
: ldx #29
hi6: lda oT,x
 cmp #4
 bcc hi7
 lda oX,x
 sec
 sbc oX
 clc
 adc #6
 cmp #13
 bcs hi7
 lda oY,x
 sec
 sbc oY
 clc
 adc #9
 cmp #19
 bcs hi7
 lda oT,x
 cmp #5
 beq hiorb
 lda inv
 bne hi7
 jsr boom
 jmp ouch
hiorb: lda #0
 sta oT,x
 lda light
 clc
 adc #4
 cmp #33
 bcc :+
 lda #32
: sta light
 lda #1
 jsr addsc
 lda #3
 jsr sfx
hi7: dex
 cpx #9
 bne hi6
 lda bOn
 beq hi9
 lda state
 ora inv
 bne hi9
 lda oX
 sec
 sbc bX
 clc
 adc #18
 cmp #30
 bcs hi9
 lda oY
 sec
 sbc bY
 clc
 adc #28
 cmp #42
 bcc *+5
 jmp hi9
ouch: lda #1
 sta mult
 lda #0
 sta chain
 lda #4
 jsr sfx
 lda light
 cmp #8
 bcc :+
 sbc #8
 sta light
 lda #75
 sta inv
 rts
: ldx #0
 jsr boom
 lda state
 cmp #2
 beq :+
 lda #1
 sta state
: lda dead
 bne :+
 lda #70
 sta dead
: lda state
 cmp #2
 beq :+
 dec lives
: rts
; ------------------------------------------------------------ Ablauf
stclear: lda #0
 sta bOn
 sta state
 jsr hu2
 jsr clrall
 lda #1
 sta oT
 lda #5
 jsr songon
 inc stage
 lda stage
 jsr moondef
 PR 4,8,7,"EIN VIERTEL MOND KEHRT"
 PR 5,8,7,"ZURUECK!              "
 lda #$50
 jsr addsc
 lda lives
 cmp #6
 bcs :+
 inc lives
: lda #150
 sta k0
sc1: jsr mothfr
 jsr hud
 jsr frame
 lda k0
 cmp #60
 bcs :+
 lda oX
 cmp #180
 bcs :+
 inc oX
 inc oX
: dec k0
 bne sc1
 jsr fadeout
 lda stage
 cmp #4
 beq finale
 jmp newstage
clrall: lda oX
 pha
 lda oY
 pha
 jsr clrobj
 pla
 sta oY
 pla
 sta oX
 rts
finale: jsr clrobj
 jsr black
 jsr cls
 lda #3
 jsr setpal
 lda #$60
 sta bSl+1
 lda #$20
 sta bSl
 lda #1
 sta bSh+2
 jsr land
 jsr sky
 lda #<(SCRN+2*40+33)
 sta sp1
 lda #>(SCRN+2*40+33)
 sta sp1+1
 jsr moonput
 jsr hudst
 lda #7
 jsr songon
 PR 3,3,1,"DER MOND LEUCHTET WIEDER."
 PR 5,3,7,"DANKE, KLEINER FALTER."
 PR 7,3,3,"EIN SPIEL VON KAUZWERK STUDIOS"
 jsr moth
 lda #80
 sta oX
 jsr fadein
fi1: lda frm
 tay
 lda sinT,y
 jsr asr2
 adc #160
 sta oY
 jsr mothfr
 jsr hud
 jsr frame
 jsr fired
 bcc fi1
 jsr fadeout
 inc loopN
 lda #0
 sta stage
 jmp newstage
gameover: lda #6
 jsr songon
 jsr clrall
 PR 5,8,7,"     SPIEL VORBEI     "
 ldx #2
: lda hisc,x
 cmp score,x
 bcc go1
 bne go2
 dex
 bpl :-
 bmi go2
go1: ldx #2
: lda score,x
 sta hisc,x
 dex
 bpl :-
 PR 7,8,3,"    NEUER REKORD!     "
 jsr hudhi
go2: lda #250
 jsr wait
 lda #0
 sta state
 jsr fadeout
 jmp title
.segment "RODATA"
.include "snd.inc"
mapM: .incbin "mapM.bin"
mapF: .incbin "mapF.bin"
mapG: .incbin "mapG.bin"
logo: .incbin "logo.bin"
moons: .incbin "moon.bin"
.segment "GFX"
 .incbin "sprA.bin"
 .res $4800-$4400-16*64
CHA: .incbin "csA.bin"
 .incbin "csB.bin"
 .incbin "csC.bin"
 .incbin "csF.bin"
 .incbin "sprB.bin"
