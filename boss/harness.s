.setcpu "6502"
NOBJ=30
NP=144
SCRN=$4000
BMP=$6000
.segment "LOAD"
 .word $0801
.segment "ZEROPAGE"
t0: .res 1
t1: .res 1
t2: .res 1
t3: .res 1
t4: .res 1
t5: .res 1
t6: .res 1
t7: .res 1
sp0: .res 2
sp1: .res 2
sp2: .res 2
sp3: .res 2
k0: .res 1
k1: .res 1
vb: .res 1
ia: .res 1
ix: .res 1
iy: .res 1
ln: .res 1
evN: .res 1
bL1: .res 1
bL2: .res 1
tick: .res 1
joy: .res 1
joyO: .res 1
px: .res 1
py: .res 1
sc2: .res 25
.segment "STATE"
rnd: .res 1
rnd2: .res 1
frm: .res 1
loopN: .res 1
oT: .res NOBJ
oXl: .res NOBJ
oX: .res NOBJ
oYl: .res NOBJ
oY: .res NOBJ
oUl: .res NOBJ
oU: .res NOBJ
oVl: .res NOBJ
oV: .res NOBJ
oA: .res NOBJ
oP: .res NOBJ
oC: .res NOBJ
oF: .res NOBJ
rw: .res 1
pI: .res 1
pXl: .res NP
pX: .res NP
pYl: .res NP
pY: .res NP
pU: .res NP
pV: .res NP
pL: .res NP
.segment "BSS"
L21: .res 256
L16: .res 256
god: .res 1         ; $C900
fr0: .res 1         ; $C901 spaetestes Ende von boss_draw (Zeile/2, nach Rahmenbeginn)
fr1: .res 1
over: .res 1        ; $C903 verlorene Bilder
hurtc: .res 1
nshot: .res 1
cur: .res 1
.segment "CODE"
 .word bend
 .word 2026
 .byte $9e,$32,$30,$36,$31,0
bend: .word 0
start: sei
 ldx #$ff
 txs
 lda #$8f
 sta $d031
 lda #1
 sta $d030
 lda #$35
 sta 1
 lda #$7f
 sta $dc0d
 sta $dd0d
 lda $dc0d
 lda $dd0d
 ldx #0
 txa
: sta $c000,x
 sta $c100,x
 sta $c200,x
 sta $c300,x
 sta $c400,x
 sta $c500,x
 sta $c600,x
 sta $c700,x
 sta $c800,x
 sta $c900,x
 inx
 bne :-
: sta 2,x
 inx
 cpx #$f0
 bne :-
 lda #<irq
 sta $fffe
 lda #>irq
 sta $ffff
 lda #0
 sta $d020
 lda $dd00
 and #$fc
 ora #2
 sta $dd00
 lda #$08
 sta $d018
 lda #$ff
 sta $dc02
 lda #0
 sta $dc03
 ldx #62             ; Testfalter
: lda spr,x
 sta $4400,x
 dex
 bpl :-
 lda #16
 sta $43f8
 lda #1
 sta $d015
 sta $d027
 lda #77
 sta rnd
 lda #255
 sta evN
 lda #251
 sta ln
 sta $d012
 jsr $8000
 lda #$3b
 sta $d011
 lda #1
 sta oT
 sta $d01a
 sta $d019
 lda #36
 sta oX
 lda #140
 sta oY
 cli
loop:
idle: lda vb
 beq idle
 cmp #2
 bcc :+
 inc over
: lda #0
 sta vb
 ; Zustand sichern: 1792+200 Byte
 sta $df04
 sta $df05
 sta $df06
 sta $df09
 sta $df0a
 lda #$d0
 sta $df07
 lda #7
 sta $df08
 lda #0
 sta $df02
 lda #$c0
 sta $df03
 lda #$90
 sta $df01
 lda oX
 asl
 sta $d000
 lda #0
 rol
 sta $d010
 lda oY
 sta $d001
 lda $d012
 sta fr0
 jsr $8003
 lda $d012
 sta fr1
 lda $d011
 sta over+1
 lda vb              ; wie spaet ist es?
 beq :+
 lda $d012
: jsr parts
 jsr swobj
 jsr input
 inc frm
 jsr move
 jsr $8006
 ldx #9
hl: lda oT,x
 cmp #2
 bne :+
 jsr $8009
 bcc :+
 lda #0
 sta oT,x
: dex
 bne hl
 lda #1
 sta $d027
 jsr $800c
 bcc :+
 lda #2
 sta $d027
 inc hurtc
: jmp loop
move: lda joy
 lsr
 bcc :+
 dec oY
 dec oY
: lsr
 bcc :+
 inc oY
 inc oY
: lsr
 bcc :+
 dec oX
: lsr
 bcc :+
 inc oX
: lda frm
 and #7
 bne mv2
 lda joy
 and #16
 beq mv2
 ldx #9
: lda oT,x
 beq :+
 dex
 bne :-
 beq mv2
: lda #2
 sta oT,x
 lda oX
 adc #7
 sta oX,x
 lda oY
 sta oY,x
 lda #5
 sta oU,x
 lda #0
 sta oUl,x
 sta oV,x
 sta oVl,x
mv2: ldx #29
mv3: lda oT,x
 beq mv5
 lda oXl,x
 clc
 adc oUl,x
 sta oXl,x
 lda oX,x
 adc oU,x
 sta oX,x
 cmp #190
 bcs mv4
 lda oYl,x
 clc
 adc oVl,x
 sta oYl,x
 lda oY,x
 adc oV,x
 sta oY,x
 cmp #228
 bcs mv4
 cmp #58
 bcs mv5
mv4: lda #0
 sta oT,x
mv5: dex
 bne mv3
 rts
sfx: rts
spr: .byte 0,24,0,0,60,0,0,126,0,0,255,0,1,255,128,3,255,192,1,255,128,0,255,0,0,126,0,0,60,0,0,24,0
 .res 40,0
; Funken streuen
P_EXPL=0
P_EBUL=0
asl0:
irq: sta ia
 stx ix
 ldx ln
 lda L21,x
 sta $d021
 lda L16,x
 sta $d016
 inx
 cpx #252
 bcc *+5
 jmp irqb
 stx ln
 stx $d012
 lda #1
 sta $d019
 cpx evN          ; naechstes Sprite-Ereignis faellig?
 bcs irqs
 cpx bL1
 beq irqy
 cpx bL2
 beq irqp
irqx: ldx ix
 lda ia
 rti
irqs=irqx
irqy=irqx
irqp=irqx
irqb: lda #0        ; unterer Rand
 sta $d021
 lda #50
 sta ln
 sta $d012
 lda #1
 sta $d019
 inc vb
 inc tick
 jmp irqx
plot: ldy py
 lda ylo,y
 sta sp0
 lda yhi,y
 sta sp0+1
 tya
 lsr
 lsr
 lsr
 tay
 lda px
 sec
 sbc sc2,y
 bcc pl9
 cmp #160
 bcs pl9
 tax
 and #$fc
 asl
 bcc :+
 inc sp0+1
: tay
 lda (sp0),y
 ora pmsk,x
 sta (sp0),y
pl9: rts
pmsk: .repeat 160,i
 .byte $c0>>((i&3)*2)
 .endrep
ylo: .repeat 200,i
 .byte <(BMP+(i/8)*320+(i&7))
 .endrep
yhi: .repeat 200,i
 .byte >(BMP+(i/8)*320+(i&7))
 .endrep
parts: ldx #NP-1
pa1: lda pL,x
 bne *+5
 jmp pa9
 lda rw
 bne pa5          ; rueckwaerts: nur zeichnen
 dec pL,x
 bne *+5
 jmp pa9
 lda pXl,x
 clc
 ldy pU,x
 bmi :+
 adc pU,x
 sta pXl,x
 bcc pa2
 inc pX,x
 bcs pa2
: adc pU,x
 sta pXl,x
 bcs pa2
 dec pX,x
pa2: lda pYl,x
 clc
 ldy pV,x
 bmi :+
 adc pV,x
 sta pYl,x
 bcc pa3
 inc pY,x
 bcs pa3
: adc pV,x
 sta pYl,x
 bcs pa3
 dec pY,x
pa3: lda frm        ; Schwerkraft
 and #3
 bne pa5
 lda pV,x
 cmp #$70
 beq pa5
 clc
 adc #3
 bvs pa5
 sta pV,x
pa5: lda pX,x
 cmp #160
 bcs pak
 sta px
 lda pY,x
 cmp #16
 bcc pak
 cmp #200
 bcs pak
 sta py
 stx k1
 jsr plot
 ldx k1
 lda pL,x
 cmp #20
 bcc pa9
 dec py           ; frische Funken sind groesser
 jsr plot
 ldx k1
pa9: dex
 cpx #255
 beq *+5
 jmp pa1
 rts
pak: lda #0
 sta pL,x
 beq pa9
; Funken streuen: Mitte px,py; A = Anzahl
spray: sta t7
spr1: ldx pI
 inx
 cpx #NP
 bcc :+
 ldx #0
: stx pI
 lda px
 sta pX,x
 lda py
 sta pY,x
 jsr random
 sta pU,x
 jsr random
 cmp #$80
 ror
 sta pV,x
 jsr random
 and #31
 ora #12
 sta pL,x
 dec t7
 bne spr1
 rts
; Objekt X -> px,py (Mitte)
objpx: lda oX,x
 sec
 sbc #6
 sta px
 lda oY,x
 sec
 sbc #40
 sta py
 rts
swobj: ldx #29
m_sw1: lda oT,x
 beq m_sw9
 cpx #10
 bcc :+
 cpx #20
 bcc m_sw9
: cmp #2
 bcc m_sw9
 cmp #6
 bcs m_sw9
 tay
 stx k0
 lda oX,x
 beq m_sw8
 cmp #172
 bcs m_sw8
 sec
 sbc #6
 sta t5
 lda oY,x
 sec
 sbc #40
 sta t6
 lda swl-2,y
 sta sp2
 lda swh-2,y
 sta sp2+1
 ldy #0
m_sw2: lda (sp2),y
 cmp #127
 beq m_sw8
 clc
 adc t5
 sta px
 iny
 lda (sp2),y
 clc
 adc t6
 sta py
 iny
 sty k1
 cmp #200
 bcs :+
 jsr plot
: ldy k1
 bne m_sw2
m_sw8: ldx k0
m_sw9: dex
 bne m_sw1
 rts
swl: .byte <shA,<shA,<shB,<shC
swh: .byte >shA,>shA,>shB,>shC
shA: .byte <-4,0,<-3,0,<-2,0,<-1,0,0,0,1,0,2,0,<-1,<-1,0,<-1,1,<-1,<-1,1,0,1,1,1,127
shB: .byte 0,<-2,<-1,<-1,0,<-1,1,<-1,<-1,0,0,0,1,0,<-1,1,0,1,1,1,0,2,127
shC: .byte 0,<-5,0,<-4,<-1,<-3,0,<-3,1,<-3,<-1,<-2,0,<-2,1,<-2,<-2,<-1,<-1,<-1,0,<-1,1,<-1,2,<-1,<-3,0,<-2,0,<-1,0,1,0,2,0,3,0,<-2,1,<-1,1,0,1,1,1,2,1,<-1,2,0,2,1,2,0,3,0,4,127
input: lda joy
 sta joyO
 lda #$ff
 sta $dc00
 lda $dc00
 eor #$ff
 and #31
 sta t0
 ldx #7
inp1: lda kcol,x
 sta $dc00
 lda $dc01
 and krow,x
 bne :+
 lda kval,x
 ora t0
 sta t0
: dex
 bpl inp1
 lda #$ff
 sta $dc00
 lda t0
 sta joy
 rts
;      W    A    S    D    J    K    SPC  L
kcol: .byte $fd,$fd,$fd,$fb,$ef,$ef,$7f,$df
krow: .byte 2,4,32,4,4,32,16,4
kval: .byte 1,4,2,8,16,32,32,64
random: lda rnd
 asl
 rol rnd2
 bcc :+
 eor #$2d
: adc frm
 sta rnd
 eor rnd2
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
 lda #0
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
sinT: .byte 0,3,6,9,12,16,19,22,25,28,31,34,37,40,43,46,49,51,54,57,60,63,65,68,71,73,76,78,81,83,85,88,90,92,94,96,98,100,102,104,106,107,109,111,112,113,115,116,117,118,120,121,122,122,123,124,125,125,126,126,126,127,127,127,127,127,127,127,126,126,126,125,125,124,123,122,122,121,120,118,117,116,115,113,112,111,109,107,106,104,102,100,98,96,94,92,90,88,85,83,81,78,76,73,71,68,65,63,60,57,54,51,49,46,43,40,37,34,31,28,25,22,19,16,12,9,6,3,0,253,250,247,244,240,237,234,231,228,225,222,219,216,213,210,207,205,202,199,196,193,191,188,185,183,180,178,175,173,171,168,166,164,162,160,158,156,154,152,150,149,147,145,144,143,141,140,139,138,136,135,134,134,133,132,131,131,130,130,130,129,129,129,129,129,129,129,130,130,130,131,131,132,133,134,134,135,136,138,139,140,141,143,144,145,147,149,150,152,154,156,158,160,162,164,166,168,171,173,175,178,180,183,185,188,191,193,196,199,202,205,207,210,213,216,219,222,225,228,231,234,237,240,244,247,250,253
d1xl: .byte 173,160,122,66,0,190,134,96,83,96,134,190,0,66,122,160
d1xh: .byte 0,0,0,0,0,255,255,255,255,255,255,255,0,0,0,0
d1yl: .byte 0,132,244,63,90,63,244,132,0,124,12,193,166,193,12,124
d1yh: .byte 0,0,0,1,1,1,0,0,0,255,255,254,254,254,255,255
d2xl: .byte 13,248,190,103,0,153,66,8,243,8,66,153,0,103,190,248
d2xh: .byte 1,0,0,0,0,255,255,255,254,255,255,255,0,0,0,0
d2yl: .byte 0,206,124,241,26,241,124,206,0,50,132,15,230,15,132,50
d2yh: .byte 0,0,1,1,2,1,1,0,0,255,254,254,253,254,254,255
