; ============================================================ world.s - Weltkarte NACHTFALTER ULTIMATE (org $8000)
.setcpu "6502"
.include "mainlab.inc"
.include "../gfx/gfx.inc"
.include "tables.inc"
SCRN=$4000
BMP=$6000
NQ=96
ZP=$d0
SVN=52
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
map_menu: lda #1
 .byte $2c
map_run: lda #0
 sta mMode
 tsx
 stx msp
; svNode zaehlt durch: 0-19 erste Karte, 20-39 zweite, 40 Endkampf. pg = Karte, node = Knoten auf der Karte (20 = Mond)
mapneu: ldx #0
 lda svNode
 cmp #41
 bcc :+
 lda #0
: cmp #20
 bcc :+
 sbc #20
 inx
: sta node
 stx pg
 jsr access
 lda pg             ; zweite Karte nur, wenn die erste geschafft ist
 beq :+
 dec pg
 jsr access
 ldy #1
 lda acc
 cmp #20
 beq :++
 ldy #0
 sty node
: ldy pg
: sty pg
 lda #<lgmap
 ldy #>lgmap
 jsr langd
 lda #0
 sta $d015
 sta un
 sta fly
 sta bx
 sta mtyp
 sta tSc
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
 jsr mklut
 jsr drawall
 jsr access
 lda node
 cmp acc
 bcc :+
 lda acc
: sta node
 jsr setpos
 jsr info
 lda #40
 sta gdim
 jsr hdraw
 lda vb
: cmp vb
 beq :-
 lda #0
 sta vb
 jsr show
 lda #$3b
 sta $d011
 lda mMode
 beq mloop
 ldx #40
: txa
 pha
 jsr mframe
 pla
 tax
 dex
 bne :-
 jsr menu
mloop: jsr mframe
 lda fly
 beq ml1
 jsr flystep
 jmp mloop
ml1: jsr f1key
 bcs mlm
 jsr fired
 bcc ml2
 lda joy
 and #1
 bne mlm
 jmp enter
mlm: jsr menu
 jmp mloop
ml2: lda joy
 and #15
 beq mloop
 ldx #255
: inx
 lsr
 bcc :-
 stx k2
 lda node
 asl
 asl
 adc k2
 tax
 lda nav,x
 cmp #255
 bne mlg
 lda pg             ; ganz am Anfang der zweiten Karte: links zurueck
 beq mloop
 lda node
 bne mloop
 lda k2
 cmp #2
 bne mloop
 lda #5
 jsr sfx
 jsr dunkel
 lda #19
 sta svNode
 jsr sv_store
 jmp mapneu
mlg: cmp acc
 beq :+
 bcs mlno
: sta nto
 ldx node
 jsr npos
 lda k2
 sta fx0
 lda k3
 sta fy0
 ldx nto
 jsr npos
 lda k2
 sta fx1
 lda k3
 sta fy1
 lda #1
 sta fly
 lda #0
 sta ft
 lda #9
 jsr sfx
 jmp mloop
mlno: lda bump       ; Weg noch dunkel
 bne :+
 lda #7
 jsr sfx
 lda #16
 sta bump
: jmp mloop
; ---- Level betreten: das Licht waechst, dann wird alles dunkel
enter: lda #5
 jsr sfx
 lda #70
 jsr burst
en1: lda enT
 clc
 adc #1
 sta enT
 cmp #18
 bcc :+
 sec
 sbc #17
 asl
 sta gdim
: jsr mframe
 lda enT
 cmp #38
 bne en1
 lda #0
 sta enT
 jsr dunkel
 jsr gnode
 sta svNode
 jsr sv_store
 lda node
 cmp #20
 bne :+
 lda pg
 bne :+
 lda #20            ; durchs Mondtor auf die zweite Karte
 sta svNode
 jsr sv_store
 lda #0
 sta mMode
 jmp mapneu
: jmp gnode
; Knoten -> durchgezaehlte Nummer (Mondtor zaehlt als 19)
gnode: lda node
 ldx pg
 beq :+
 clc
 adc #20
 rts
: cmp #20
 bcc :+
 lda #19
: rts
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
; Fortschritt von Knoten X auf dieser Karte (Y wird benutzt)
gF: ldy pg
 beq :+
 lda svF+20,x
 rts
: lda svF,x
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
: jsr gF
 bpl :+
 inx
 cpx #20
 bne :-
: stx acc
 rts
npos: lda mapx,x
 sta k2
 lda mapy,x
 sta k3
 rts
setpos: ldx node
 jsr npos
 lda k2
 sta mx
 lda k3
 sta my
 lda #0
 sta mxf
 rts
; ---- Flug: weich an- und abschwellend, mit Bogen
flystep: lda fx1        ; lange Strecken dauern laenger
 sec
 sbc fx0
 bcs :+
 eor #$ff
 adc #1
: cmp #60
 lda #9
 bcc :+
 lda #4
: clc
 adc ft
 sta ft
 bcc :+
 lda #0
 sta fly
 lda nto
 sta node
 lda #0
 sta tilt
 jsr setpos
 lda #24
 jsr burst
 lda #3
 jsr sfx
 jmp info
: tax
 lda ease,x
 sta k4
 ldx fx0
 ldy fx1
 jsr lerp
 stx mx
 sta mxf
 ldx fy0
 ldy fy1
 jsr lerp
 stx my
 lda ft
 lsr
 tay
 lda sinT,y
 lsr
 lsr
 lsr
 sta k2
 lda my
 sec
 sbc k2
 sta my
 lda ft               ; Steigflug-Bilder in der ersten Haelfte
 cmp #110
 lda #0
 bcs :+
 lda #4
: sta tilt
 rts
; X + (Y-X)*k4/256 -> X, Bruch in A
lerp: stx k2
 sty k3
 cpy k2
 bcs :+
 lda k2
 sec
 sbc k3
 jsr mul
 lda #0
 sec
 sbc k5
 tay
 lda k2
 sbc k6
 tax
 tya
 rts
: lda k3
 sec
 sbc k2
 jsr mul
 lda k6
 clc
 adc k2
 tax
 lda k5
 rts
mul: sta k6          ; A*k4 -> k6 (hoch), k5
 lda #0
 ldy #8
 lsr k6
: bcc :+
 clc
 adc k4
: ror
 ror k6
 dey
 bne :--
 ldy k6
 sty k5
 sta k6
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
 jsr nodecol
 jsr light
 jsr conv
 jsr psys
 jsr type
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
; ---- Farben der Knoten: jeder Stern (und das Schaffen) entzuendet ein Viertel
nodecol: lda bx
 beq :+
 rts
: ldx #19
nc1: stx k7
 lda mapcy,x
 tay
 lda r40l,y
 clc
 adc mapcx,x
 sta pp
 lda r40h,y
 adc #>col0
 sta pp+1
 lda pp
 clc
 adc #<col0
 sta pp
 bcc :+
 inc pp+1
: jsr gF
 bmi nc2
 cpx acc
 beq :+
 lda #12             ; verschlossen
 bne :++
: lda tick           ; naechstes Ziel pulsiert
 lsr
 lsr
 and #7
 tay
 lda isboss,x
 beq nc0
 tya
 ora #8
 tay
nc0: lda pulC,y
: ldy #0
 sta (pp),y
 iny
 sta (pp),y
 ldy #40
 sta (pp),y
 iny
 sta (pp),y
 bne nc9
nc2: and #3
 sta k2
 txa
 asl
 asl
 asl
 adc tick
 lsr
 lsr
 and #31
 sta k3              ; Glanz laeuft reihum
 ldx #0
nc3: ldy qofs,x
 lda k2
 cmp qneed,x
 bcc nc4
 lda #7
 cpx k3
 bne :+
 lda #1
 bne :+
nc4: lda #6
: sta (pp),y
 inx
 cpx #4
 bne nc3
nc9: ldx k7
 dex
 bmi *+5
 jmp nc1
 rts
qofs: .byte 0,1,41,40
qneed: .byte 0,1,2,3
pulC: .byte 1,1,7,15,12,15,7,1, 1,7,10,2,2,2,10,7
isboss: .byte 0,0,0,0,1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1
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
; ruhendes Licht: Grundlicht, Mond, geschaffte und offene Knoten
static: ldx #0
 lda #4
 ldy acc
 cpy #20             ; alles geschafft: die ganze Welt erwacht
 bne :+
 lda #11
: sta stat,x
 sta stat+256,x
 sta stat+512,x
 sta stat+744,x
 inx
 bne :-
 lda #<stat
 sta hbase
 lda #>stat
 sta hbase+1
 lda #0
 sta hd
 lda #>fallM
 sta hf+1
 lda #MOONX
 sta hx
 lda #MOONY
 sta hy
 lda #3
 ldx acc
 cpx #20
 bne :+
 lda #0
: sta hd
 lda #9
 jsr halo
 lda acc             ; der Vulkan gluet, sobald die vierte Welt offen ist
 cmp #15
 bcc :+
 lda #111
 sta hx
 lda #64
 sta hy
 lda #6
 sta hd
 lda #9
 jsr halo
: ldx #19
st1: stx k7
 cpx acc
 beq st2
 bcs st3
st2: jsr nodxy
 lda #>fallN
 sta hf+1
 lda #0
 sta hd
 ldx k7
 cpx acc
 bne :+
 lda #2
 sta hd
: lda #8
 jsr halo
st3: ldx k7
 dex
 bpl st1
 rts
nodxy: lda mapx,x
 sec
 sbc #6
 sta hx
 lda mapy,x
 sec
 sbc #40
 sta hy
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
 ldx #4              ; Bosshoehlen glimmen im Herzschlag
lt1: stx k7
 cpx acc
 beq :+
 bcs lt2
: jsr gF
 bmi lt2
 jsr nodxy
 lda tick
 asl
 and #127
 tay
 lda beat,y
 sta hd
 lda #>fallN
 sta hf+1
 lda #8
 jsr halo
lt2: lda k7
 clc
 adc #5
 tax
 cpx #20
 bcc lt1
 lda acc             ; der offene Mond
 cmp #20
 bne lt4
 lda #MOONX
 sta hx
 lda #MOONY
 sta hy
 lda #>fallM
 sta hf+1
 ldy tick
 lda sinT,y
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 adc #8
 sta hd
 lda #9
 jsr halo
lt4: ldx #7             ; funkelnde Sterne
lt5: lda twA,x
 bne :+
 jsr rnd8
 cmp #240
 bcs lt6
 sta twC,x
 lda #31
 sta twA,x
: lsr
 ldy twC,x
 clc
 adc lit+80,y
 cmp #27
 bcc :+
 lda #27
: pha
 lda lit+80,y
 cmp #31
 pla
 bcs :+
 sta lit+80,y
: dec twA,x
lt6: dex
 bpl lt5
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
 lda bx              ; Menue: nur der Falter
 beq :+
 lda #1
 sta sE
 rts
: lda #$7f
 sta sE
 ldx #5              ; Bewohner der Welt
hd1: lda tick
 ldy wSh,x
 beq :++
: lsr
 dey
 bne :-
: and #3
 cmp wNf,x
 bcc :+
 lda #1
: clc
 adc wPt,x
 sta sP+1,x
 lda wph,x
 clc
 adc wSp,x
 sta wph,x
 tay
 lda sinT,y
 ldy wAx,x           ; Ausschlag: 127 >> wAx
 jsr asry
 clc
 adc wX,x
 asl
 sta sX+1,x
 lda #0
 rol
 sta sXh+1,x
 lda wph,x
 asl
 adc #40
 tay
 lda sinT,y
 ldy wAy,x
 jsr asry
 clc
 adc wY,x
 sta sY+1,x
 lsr                 ; Zelle -> Licht
 lsr
 lsr
 sec
 sbc #5
 tay
 lda r40l,y
 clc
 adc #<lit
 sta pp
 lda r40h,y
 adc #>lit
 sta pp+1
 lda sXh+1,x
 lsr
 lda sX+1,x
 ror
 sec
 sbc #6
 lsr
 lsr
 tay
 lda (pp),y
 ldy wCo,x           ; nur im Licht zu sehen
 cmp #12
 bcs :+
 ldy #11
 cmp #8
 bcs :+
 lda sE
 and wBit,x
 sta sE
: tya
 sta sC+1,x
 dex
 bmi *+5
 jmp hd1
 lda acc             ; Mondtor
 cmp #20
 bne :++
 lda tick
 lsr
 lsr
 lsr
 and #3
 cmp #3
 bne :+
 lda #1
: clc
 adc #P_ORB
 sta sP+7
 lda #MOONX*2+12
 sta sX+7
 lda #0
 sta sXh+7
 lda #MOONY+40
 sta sY+7
 lda #7
 sta sC+7
 lda sE
 ora #$80
 sta sE
: rts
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
;          Kaefer Fleder Irrl  Auge  Glut  Kaefer2
wPt: .byte P_GLOW,P_BAT,P_WISP,P_EYEB,P_WISP,P_GLOW
wNf: .byte 2,4,3,2,3,2
wSh: .byte 2,2,3,3,3,2
wBit: .byte $fd,$fb,$f7,$ef,$df,$bf
wCo: .byte 13,4,3,14,8,13
wSp: .byte 1,2,1,1,1,1
; Mitte und Ausschlag der Bahnen: halten auf beiden Karten Abstand zu allen Levelpunkten (build.py prueft das)
wX: .byte 54,54,74,122,122,93
wY: .byte 176,118,174,176,114,118
wAx: .byte 5,4,4,4,4,5
wAy: .byte 5,4,5,5,5,5
asry: cmp #$80
 ror
 dey
 bne asry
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
: jsr rnd8            ; Wetter der vier Welten
 and #7
 cmp #5
 bcs ps1
 tay
 jsr rnd8
 and emM,y
 clc
 adc emX,y
 sta k2
 jsr rnd8
 and emN,y
 clc
 adc emY,y
 sta k3
 jsr rnd8
 and #15
 sec
 sbc #8
 clc
 adc emU,y
 sta k4
 lda emV,y
 sta k5
 lda emL,y
 sta k6
 jsr qnew
ps1: lda acc
 cmp #20
 bne ps2
 jsr rnd8            ; Licht stroemt aus dem Mond
 sta k4
 jsr rnd8
 sta k5
 lda #MOONX
 sta k2
 lda #MOONY
 sta k3
 lda #28
 sta k6
 jsr qnew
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
;         Wald steigt, Schnee, Sumpfblasen, Glut aus dem Vulkan, Asche rechts
emX: .byte 4,30,70,109,108
emM: .byte 31,63,63,3,31
emY: .byte 130,70,150,55,70
emN: .byte 31,15,31,1,31
emU: .byte 0,8,0,14,250
emV: .byte 236,40,226,200,30
emL: .byte 60,90,40,70,80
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
 ldx #192            ; Bild und Farben dieser Karte aus dem REU
 lda pg
 beq :+
 ldx #204
: txa
 pha
 jsr unpk
 pla
 clc
 adc #6
 tax
 jsr unpk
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
 TX 1,28,tF
 ldx #0               ; Sterne zaehlen
 stx k2
 stx k3
: jsr gF
 bpl :+
 inc k3
 and #3
 clc
 adc k2
 sta k2
: inx
 cpx #20
 bne :--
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
; ---- Fusszeilen fuer den aktuellen Knoten vorbereiten, type schreibt sie nach und nach
info: ldx #79
 lda #0
: sta ibuf,x
 dex
 bpl :-
 jsr gidx
 ldx node
 lda node5,x
 sta iw
 cmp #4              ; Welt: 0-7, 8 = jenseits
 bne :+
 lda #8
 bne :++
: ldy pg
 beq :+
 clc
 adc #4
: sta iwn
 tay
 lda wnL,y
 sta sp2
 lda wnH,y
 sta sp2+1
 ldx #1
 jsr icpy
 ldx gi
 lda lvEv,x
 ldx node
 cpx #20
 beq :+
 ldy isboss,x
 beq :+
 lda #8
: tay
 lda evTL,y
 sta sp2
 lda evTH,y
 sta sp2+1
 lda evTn,y
 tax
 jsr icpy
 ldx gi
 lda lnL,x
 sta sp2
 lda lnH,x
 sta sp2+1
 ldx #45
 lda node
 cmp #20
 beq if2
 lda iwn
 clc
 adc #17
 sta ibuf+41
 lda #'-'
 sta ibuf+42
 ldy node
 lda nodem,y
 clc
 adc #17
 sta ibuf+43
if2: jsr icpy
 lda #'*'
 ldx node
 cpx #20
 beq :+
 sta ibuf+74
 sta ibuf+76
 sta ibuf+78
: ldx #39             ; Farben
: ldy iwn
 lda wcol,y
 sta $d800+920,x
 lda #1
 cpx #4
 bcs :+
 lda wcol,y
: cpx #33
 bcc :+
 lda #11
: sta $d800+960,x
 dex
 bpl :---
 ldx #11
 lda #10
: sta $d800+948,x
 dex
 bpl :-
 ldx node
 cpx #20
 beq :+
 jsr gF
 bpl :+
 and #3
 tay
 beq :+
 lda #7
 sta $d800+960+34
 dey
 beq :+
 sta $d800+960+36
 dey
 beq :+
 sta $d800+960+38
: lda #0
 sta tpos
 rts
; Textnummer des Knotens: 0-39, 40 Endkampf, 41 Mondtor
gidx: lda node
 ldx pg
 beq :+
 clc
 adc #20
 bne :++
: cmp #20
 bne :+
 lda #41
: sta gi
 rts
icpy: ldy #0
: lda (sp2),y
 cmp #$ff
 beq :+
 sta ibuf,x
 inx
 iny
 bne :-
: rts
type: lda #2
 sta k6
: ldx tpos
 cpx #40
 bcs :+
 lda #<(BMP+23*320)
 ldy #>(BMP+23*320)
 jsr ty1
 lda ibuf,x
 jsr putch
 lda #<(BMP+24*320)
 ldy #>(BMP+24*320)
 ldx tpos
 jsr ty1
 lda ibuf+40,x
 jsr putch
 inc tpos
 dec k6
 bne :-
: rts
ty1: sta sp1
 sty sp1+1
 txa
 asl
 asl
 asl
 bcc :+
 inc sp1+1
 clc
: adc sp1
 sta sp1
 bcc :+
 inc sp1+1
: rts
wcol: .byte 13,14,5,10,3,7,10,15,7
evTL: .byte <e0,<e1,<e2,<e3,<e4,<e5,<e6,<e7,<e8
evTH: .byte >e0,>e1,>e2,>e3,>e4,>e5,>e6,>e7,>e8
node5: .repeat 21,i
 .byte i/5
 .endrep
nodem: .repeat 21,i
 .byte i .mod 5
 .endrep
.include "menu.s"
.include "names.inc"
.include "txt_map.inc"
r40l: .repeat 25,i
 .byte <(i*40)
 .endrep
r40h: .repeat 25,i
 .byte >(i*40)
 .endrep
.include "tabdata.inc"
; ---- Variablen
mMode: .byte 0
fly: .byte 0
ft: .byte 0
fx0: .byte 0
fy0: .byte 0
fx1: .byte 0
fy1: .byte 0
nto: .byte 0
node: .byte 0
pg: .byte 0
gi: .byte 0
iwn: .byte 0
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
