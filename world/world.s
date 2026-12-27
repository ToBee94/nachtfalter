; ============================================================ world.s - Menue mit Speichern, Laden, Code (org $8000). Die Karte selbst ist karte.s
.setcpu "6502"
.include "mainlab.inc"
.include "../gfx/gfx.inc"
.include "tables.inc"
.include "levels.inc"
SCRN=$4000
BMP=$6000
NQ=96
ZP=$d0
SVN=99
LUT=$0300             ; 1280 Byte Farbtabellen (bis $07FF)
uL=pXl                ; Funken liegen in den Funkenfeldern der Maschine
uH=uL+NQ
uV=uH+NQ
qx=uV+NQ
qxl=qx+NQ
qy=qxl+NQ
qyl=qy+NQ
qu=qyl+NQ
qv=qu+NQ
ql=qv+NQ              ; bis pXl+960
hx=ZP
hy=ZP+1
hf=ZP+2              ; Zeiger auf Lichtabfall (Seite)
hd=ZP+4
hc0=ZP+5
hc1=ZP+6
hr0=ZP+7
hr1=ZP+8
hs=ZP+9
pq=ZP+10             ; 5 Zeiger: Licht, Bild0, Farbe0, Bildschirm, Farb-RAM
k0=ZP+5
k1=ZP+6
k2=ZP+20
k3=ZP+21
k4=ZP+22
k5=ZP+23
k6=ZP+24
k7=ZP+25
un=ZP+26
bz=ZP+27             ; Raster der Aufhellung, 2 Byte
fcol=ZP+29
pp=ZP+30
.segment "CODE"
 jmp map_run
 jmp map_menu
.macro DKX n             ; DMA ohne Stapel (die Stapelseite wird ja mitgetauscht)
 .local dkz
 lda #<dkz
 sta dkj+1
 lda #>dkz
 sta dkj+2
 ldx #n
 jmp dkdma
dkz:
.endmacro
.macro DKSWIN
 lda #0
 sta $d021
 sta $d418
 sta $d438
 DKX 0
 DKX 9
.endmacro
.macro DKSWOUT
 DKX 18
.endmacro
.macro DKRESUME
 lda #$8f
 sta $d031
 lda #1
 sta $d030
 lda #251
 sta ln
 sta $d012
 lda #0
 sta $dc03
 sta vb
 lda #$ff
 sta $dc02
 sta $dc00
 sta $d019
 lda #1
 sta $d01a
 cli
.endmacro
dkdma: ldy #0
: lda dkt,x
 sta $df02,y
 inx
 iny
 cpy #8
 bne :-
 lda #0
 sta $df0a
 lda dkt,x
 sta $df01
dkj: jmp $ffff
dkt: .word 0,$0800     ; Seiten 0-3 des Spiels sichern
 .byte $f1
 .word $400
 .byte 0,$90
 .word 0,0             ; Seiten 0-3 vom Start holen
 .byte $f1
 .word $400
 .byte 0,$91
 .word 0,$0800         ; und zurueck
 .byte $f1
 .word $400
 .byte 0,$91
.include "disk.s"
.assert * < $a000, error, "Diskettenteil muss unter A000 liegen"
.repeat 64,i            ; ab hier Zeichen = ASCII-32 wie in main
.charmap 32+i,i
.endrepeat
.include "code.s"
.include "code2.s"
; ============================================================ Rahmen
map_menu:
map_run: tsx
 stx msp
 lda #<lgmap
 ldy #>lgmap
 jsr langd
 lda #0
 sta $d015
 sta un
 sta bx
 sta mtyp
 sta gdim
 sta enT
 sta mxf
 sta tilt
 lda #100
 sta mx
 sta my
 ldx #0
: lda #$18
 sta L16,x
 lda #0
 sta L21,x
 inx
 bne :-
 lda #6              ; Zierlinien ueber und unter dem Bild
 sta L21+66
 sta L21+234
 lda #255
 sta bL1
 sta bL2
 sta evN
 sta evL
 ldx #NQ-1
 lda #0
: sta ql,x
 dex
 bpl :-
 jsr access
 jsr drawall
 jsr hdraw
 lda vb
: cmp vb
 beq :-
 lda #0
 sta vb
 jsr show
 lda #$3b
 sta $d011
 jsr menu
; Bild aus
dunkel: lda vb
 beq dunkel
 lda #0
 sta vb
 sta $d015
 lda #$0b
 sta $d011
 ldx #0
: lda #$10
 sta L16,x
 lda #0
 sta L21,x
 inx
 bne :-
 rts
f1key: lda #$fe
 sta $dc00
 lda $dc01
 ldx #$ff
 stx $dc00
 and #$10
 beq :+
 lda #0
 sta f1o
 clc
 rts
: lda f1o
 bne :+
 lda #1
 sta f1o
 sec
 rts
: clc
 rts
; wie weit offen? acc = hoechster erreichbarer Knoten (20 = Mond)
access: ldx #0
: lda svF,x
 bpl :+
 inx
 cpx #88
 bne :-
: stx acc
 rts
; ============================================================ ein Bild
mframe: jsr hdraw
idle: lda vb
 beq idle
mgo: lda #0
 sta vb
 jsr show
 jsr undo
 jsr bars
 jsr light
 jsr conv
 jsr psys
 jsr au_tick
 jsr input
 lda gdim
 beq :+
 lda enT
 bne :+
 dec gdim
: lda bump
 beq :+
 dec bump
: rts
; ---- Zierlinien atmen
bars: lda tick
 lsr
 lsr
 lsr
 and #7
 tax
 lda barC,x
 sta L21+66
 txa
 eor #4
 tax
 lda barC,x
 sta L21+234
 rts
barC: .byte 6,6,14,3,3,14,6,6
; ============================================================ Licht
; Farbtabellen: 5 Stufen, je 256 Byte (beide Halbbytes)
mklut: ldx #0
mk1: txa
 lsr
 lsr
 lsr
 lsr
 tay
 .repeat 5,i
 lda dkT+i*16,y
 asl
 asl
 asl
 asl
 sta LUT+i*256,x
 .endrep
 txa
 and #15
 tay
 .repeat 5,i
 lda dkT+i*16,y
 ora LUT+i*256,x
 sta LUT+i*256,x
 .endrep
 inx
 bne mk1
 rts
;         0 1  2 3 4 5 6 7  8 9 10 11 12 13 14 15
dkT: .byte 0,11,0,6,0,0,0,11,0,0,0,0,0,11,0,11        ; fast schwarz: nur Umrisse
 .byte 0,14,0,14,6,6,0,12,6,0,11,0,6,14,6,14          ; Mondschatten
 .byte 0,15,9,14,6,11,6,10,9,9,8,11,11,5,6,12         ; Daemmerung
 .byte 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
 .byte 0,1,10,1,10,13,14,7,10,8,7,12,15,1,3,1         ; im Lichtkegel
; ruhendes Licht: ueberall gleich
static: ldx #0
 lda #11
: sta stat,x
 sta stat+256,x
 sta stat+512,x
 sta stat+744,x
 inx
 bne :-
 rts
light: ldx #209
: .repeat 4,i
 lda stat+80+i*210,x
 sta lit+80+i*210,x
 .endrep
 dex
 cpx #255
 bne :-
 lda #<lit
 sta hbase
 lda #>lit
 sta hbase+1
 lda mx              ; der Falter
 sec
 sbc #6
 sta hx
 lda my
 sec
 sbc #40
 sta hy
 lda #>fallM
 sta hf+1
 lda enT
 beq :+
 lda #>fallX         ; beim Betreten waechst der Kegel
 sta hf+1
: lda tick
 and #63
 tax
 lda flick,x
 sta hd
 lda #10
 jsr halo
 rts
hbase: .word 0
; Lichthof: Mitte hx (0-159), hy (0-199), Abfalltabelle hf, abzueglich hd, Reichweite A Spalten
halo: sta hs
 lda hx
 lsr
 lsr
 sta k2
 sec
 sbc hs
 bcs :+
 lda #0
: sta hc0
 lda k2
 clc
 adc hs
 adc #1
 cmp #40
 bcc :+
 lda #40
: sta hc1
 lda hy
 lsr
 lsr
 lsr
 sta k2
 sec
 sbc hs
 bcc :+
 cmp #2
 bcs :++
: lda #2
: sta hr0
 lda k2
 clc
 adc hs
 adc #1
 cmp #23
 bcc :+
 lda #23
: sta hr1
 lda #<fallM          ; die drei Tabellen liegen im Abstand 256
 sta hf
ha1: ldx hr0
 cpx hr1
 bcs ha9
 lda r40l,x
 clc
 adc hbase
 sta pp
 lda r40h,x
 adc hbase+1
 sta pp+1
 txa
 asl
 asl
 asl
 ora #4
 sec
 sbc hy
 bcs :+
 eor #$ff
 adc #1
: lsr
 cmp #45
 bcs ha8
 tax
 lda sq,x
 sta k2
 ldy hc0
ha2: tya
 asl
 asl
 ora #2
 sec
 sbc hx
 bcs :+
 eor #$ff
 adc #1
: cmp #45
 bcs ha3
 tax
 lda sq,x
 clc
 adc k2
 bcs ha3
 sty k3
 tay
 lda (hf),y
 ldy k3
 sec
 sbc hd
 beq ha3
 bcc ha3
 clc
 adc (pp),y
 cmp #28
 bcc :+
 lda (pp),y
 cmp #31
 beq ha3
 lda #27
: sta (pp),y
ha3: iny
 cpy hc1
 bcc ha2
ha8: inc hr0
 jmp ha1
ha9: rts
; Licht -> Farben (Zeilen 2-22), geordnet gerastert, damit der Kegel weich auslaeuft
conv: lda #<(LVP+44)
 sec
 sbc gdim
 sta cv1+1
 sta cv2+1
 lda #>(LVP+44)
 sbc #0
 sta cv1+2
 sta cv2+2
 ldx #9
: lda cvP,x
 sta pq,x
 dex
 bpl :-
 lda #21
 sta k2
cvr: lsr
 bcc :+
 lda #0
 ldx #2
 bne :++
: lda #3
 ldx #1
: sta bz
 stx bz+1
 ldy #0
cvc: lda (pq),y
 clc
 adc bz
 tax
cv1: lda LVP,x
 sta cv3+2
 sta cv4+2
 lda (pq+2),y
 tax
cv3: lda LUT,x
 sta (pq+6),y
 lda (pq+4),y
 tax
cv4: lda LUT,x
 sta (pq+8),y
 iny
 lda (pq),y
 clc
 adc bz+1
 tax
cv2: lda LVP,x
 sta cv5+2
 sta cv6+2
 lda (pq+2),y
 tax
cv5: lda LUT,x
 sta (pq+6),y
 lda (pq+4),y
 tax
cv6: lda LUT,x
 sta (pq+8),y
 iny
 cpy #40
 bne cvc
 ldx #8
: lda pq,x
 clc
 adc #40
 sta pq,x
 bcc :+
 inc pq+1,x
: dex
 dex
 bpl :--
 dec k2
 lda k2
 bne cvr
 rts
cvP: .word lit+80,scr0+80,col0+80,SCRN+80,$d850
; ============================================================ Sprites
; Schattenregister im Voraus rechnen, show schreibt sie im unteren Rand
hdraw: lda tick
 lsr
 lsr
 and #3
 clc
 adc tilt
 adc #P_MOTH
 sta sP
 lda mxf
 asl
 lda mx
 rol
 sta sX
 lda #0
 rol
 sta sXh
 lda tick
 asl
 tay
 lda sinT,y
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 adc my
 sec
 sbc #10             ; der Falter schwebt etwas ueber dem Knoten
 sta sY
 lda bump
 lsr
 and #1
 clc
 adc sX
 sta sX
 lda #7
 sta sC
 ; nur der Falter
 lda #1
 sta sE
 rts
show: ldx #7
 ldy #14
: lda sX,x
 sta $d000,y
 lda sY,x
 sta $d001,y
 lda sC,x
 sta $d027,x
 lda sP,x
 sta SCRN+$3f8,x
 lsr sXh,x
 rol k2
 dey
 dey
 dex
 bpl :-
 lda k2
 sta $d010
 lda sE
 sta $d015
 rts
; ============================================================ Funken (Bitpaar 11), mit Zurueckschreiben des Bildes
undo: ldx un
 beq un9
: dex
 lda uL,x
 sta pp
 lda uH,x
 sta pp+1
 ldy #0
 lda uV,x
 sta (pp),y
 cpx #0
 bne :-
 stx un
un9: rts
rnd8: lda r1
 asl
 rol r2
 bcc :+
 eor #$2d
: adc #77
 sta r1
 eor r2
 rts
r1: .byte 99
r2: .byte 31
; neuer Funke: k2,k3 Ort, k4,k5 Tempo, k6 Leben
qnew: ldx qi
 inx
 cpx #NQ
 bcc :+
 ldx #0
: stx qi
 lda k2
 sta qx,x
 lda k3
 sta qy,x
 lda k4
 sta qu,x
 lda k5
 sta qv,x
 lda k6
 sta ql,x
 rts
; A Funken aus dem Falter
burst: sta k7
: lda mx
 sec
 sbc #6
 sta k2
 lda my
 sec
 sbc #44
 sta k3
 jsr rnd8
 sta k4
 jsr rnd8
 sta k5
 jsr rnd8
 and #31
 ora #16
 sta k6
 jsr qnew
 dec k7
 bne :-
 rts
psys: lda tick        ; Glitzerspur des Falters
 and #3
 bne :+
 lda mx
 sec
 sbc #6
 sta k2
 lda my
 sec
 sbc #42
 sta k3
 jsr rnd8
 and #31
 sec
 sbc #16
 sta k4
 jsr rnd8
 and #31
 sta k5
 lda #40
 sta k6
 jsr qnew
:
ps2: ldx #NQ-1
pq1: lda ql,x
 bne *+5
 jmp pq9
 dec ql,x
 lda qxl,x
 clc
 ldy qu,x
 bmi :+
 adc qu,x
 sta qxl,x
 bcc pq2
 inc qx,x
 bcs pq2
: adc qu,x
 sta qxl,x
 bcs pq2
 dec qx,x
pq2: lda qyl,x
 clc
 ldy qv,x
 bmi :+
 adc qv,x
 sta qyl,x
 bcc pq3
 inc qy,x
 bcs pq3
: adc qv,x
 sta qyl,x
 bcs pq3
 dec qy,x
pq3: ldy qy,x
 cpy #16
 bcc pqk
 cpy #184
 bcs pqk
 lda qx,x
 cmp #160
 bcs pqk
 stx k7
 sta k2
 lda bx              ; nicht ins Menue malen
 beq :+
 lda k2
 cmp #BXX*4
 bcc :+
 cmp #(BXX+BXW)*4
 bcs :+
 cpy #BXY*8
 bcc :+
 cpy #(BXY+BXH)*8
 bcc pq8
: lda ylo,y
 sta pp
 lda yhi,y
 sta pp+1
 lda k2
 and #$fc
 asl
 bcc :+
 inc pp+1
: clc
 adc pp
 sta pp
 bcc :+
 inc pp+1
: ldy un
 lda pp
 sta uL,y
 lda pp+1
 sta uH,y
 ldy #0
 lda (pp),y
 ldy un
 sta uV,y
 inc un
 lda k2
 and #3
 tay
 lda pm,y
 ldy #0
 ora (pp),y
 sta (pp),y
pq8: ldx k7
pq9: dex
 bpl pq1a
 rts
pq1a: jmp pq1
pqk: lda #0
 sta ql,x
 beq pq9
pm: .byte $c0,$30,$0c,$03
; ============================================================ Text
.macro TX row,col,adr
 lda #<(adr)
 sta sp2
 lda #>(adr)
 sta sp2+1
 ldx #row
 ldy #col
 jsr textat
.endmacro
; Bild und Farben neu entpacken, Kopf- und Fusszeile
drawall: jsr undo
 lda #0               ; schwarzes Bild mit ein paar Sternen
 sta sp2
 lda #$60
 sta sp2+1
 ldy #0
 tya
: sta (sp2),y
 iny
 bne :-
 inc sp2+1
 ldx sp2+1
 cpx #$80
 bne :-
 ldx #0
: lda #$6f
 sta scr0,x
 sta scr0+256,x
 sta scr0+512,x
 sta scr0+744,x
 lda #1
 sta col0,x
 sta col0+256,x
 sta col0+512,x
 sta col0+744,x
 inx
 bne :-
 ldx #90
dws: jsr rnd8
 sta sp2
 jsr rnd8
 and #$1f
 cmp #$1c
 bcs :+
 adc #$63
 sta sp2+1
 jsr rnd8
 and #3
 tay
 lda pm,y
 ldy #0
 sta (sp2),y
: dex
 bne dws
 jsr mklut
 jsr access
 jsr static
 ldx #39
: lda #0
 sta SCRN,x
 sta SCRN+40,x
 sta SCRN+920,x
 sta SCRN+960,x
 lda #15
 sta $d800,x
 lda #12
 sta $d828,x
 dex
 bpl :-
 TX 0,1,tS
 TX 0,24,tR
 TX 1,1,tL
 ldx #0               ; Sterne zaehlen
 stx k2
 stx k3
cnt1: lda svF,x
 bpl :+
 inc k3
 and #3
 clc
 adc k2
 sta k2
: inx
 cpx #88
 bne cnt1
 lda k3
 pha
 lda k2
 ldx #<(BMP+9*8)
 ldy #>(BMP+9*8)
 jsr num2
 pla
 ldx #<(BMP+320+9*8)
 ldy #>(BMP+320+9*8)
 jsr num2
 lda #<(BMP+31*8)
 sta sp1
 lda #>(BMP+31*8)
 sta sp1+1
 ldx #2
: lda svHi,x
 lsr
 lsr
 lsr
 lsr
 jsr dig1
 lda svHi,x
 and #15
 jsr dig1
 dex
 bpl :-
 lda #0
 jsr dig1
 ldx #7
: lda #7
 sta $d808,x
 sta $d800+31,x
 dex
 bpl :-
 rts
dig1: stx k4
 clc
 adc #16
 jsr putch
 lda sp1
 clc
 adc #8
 sta sp1
 bcc :+
 inc sp1+1
: ldx k4
 rts
num2: stx sp1
 sty sp1+1
 ldx #0
 cmp #100
 bcc :+
: cmp #100
 bcc :+
 sbc #100
 inx
 bcs :-
: pha
 txa
 jsr dig1
 pla
 ldx #0
: cmp #10
 bcc :+
 sbc #10
 inx
 bcs :-
: pha
 txa
 jsr dig1
 pla
 jmp dig1
.include "menu.s"
.include "txt_map.inc"
r40l: .repeat 25,i
 .byte <(i*40)
 .endrep
r40h: .repeat 25,i
 .byte >(i*40)
 .endrep
.include "tabdata.inc"
; ---- Variablen
msp: .byte 0
acc: .byte 0
mx: .byte 0
mxf: .byte 0
my: .byte 0
tilt: .byte 0
gdim: .byte 0
bump: .byte 0
enT: .byte 0
f1o: .byte 0
qi: .byte 0
tpos: .byte 0
iw: .byte 0
twC: .res 8,0
twA: .byte 0,1,5,9,13,17,21,25
wph: .byte 0,40,90,130,170,210
sX: .res 8,0
sXh: .res 8,0
sY: .res 8,0
sC: .res 8,0
sP: .res 8,0
sE: .byte 0
ibuf: .res 80,0
modend:
.segment "BUF"
.assert * = $b440, error, "scr0 verschoben (Kartenbilder werden dorthin entpackt)"
scr0: .res 1000
col0: .res 1000
stat: .res 1000
