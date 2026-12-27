.setcpu "6502"
.include "gfx.inc"
.include "aulab.inc"
.include "levels.inc"
.include "items.inc"
.include "lang.inc"
LVBANK=$F3
LDBOOT=$C000
nodata=$C003
noreu=$C006
probe=$C009
BS=$C6C0
SCRN=$4000
BMP=$6000
STG=$8000
SKY=STG+$3600
NOBJ=42
xevent=$A000
xspawn=$A003
xboss=$A006
xbhit=$A009
xobj=$A00C
xspor=$A00F
xthrd=$A012
xlang=$A015
xtor=$A018            ; Felstore bzw. Lichterweg zeichnen, bevor der Strahl kommt
xtof=$A01B            ; Felstore unten: Lichtstufe 8 eintragen
NP=144
NDSP=20
.segment "HDR"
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
evI: .res 1
evN: .res 1
evX: .res 1
bL1: .res 1
bL2: .res 1
tick: .res 1
joy: .res 1
joyO: .res 1
px: .res 1
py: .res 1
sc2: .res 25     ; Bandversatz je Zeile (Multicolor-Pixel)
order: .res NDSP
dY: .res NDSP
sfr: .res 8
.segment "STATE"
; --- erste 8 Byte: Spur fuer das Zeit-Echo
stt0:
eTag: .res 1
eX: .res 1
eY: .res 1
eF: .res 1
eA: .res 1
eP: .res 1
 .res 2
frm: .res 1
frmH: .res 1
rnd: .res 1
rnd2: .res 1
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
bLo: .res 3
bPx: .res 3
bCol: .res 3
bSl: .res 3
bSh: .res 3
score: .res 3
lives: .res 1
light: .res 1
chain: .res 1
mult: .res 1
inv: .res 1
rate: .res 1
wtp: .res 1
wCnt: .res 1
wPau: .res 1
wTim: .res 1
wY: .res 1
wDy: .res 1
wDone: .res 1
wPass: .res 1
bOn: .res 1
bHP: .res 1
bAg: .res 1
bX: .res 1
bY: .res 1
bFl: .res 1
dead: .res 1
state: .res 1
msgT: .res 1
flash: .res 1
tilt: .res 1
orbC: .res 1
hitF: .res 1
evOn: .res 1
secs: .res 1
secF: .res 1
limit: .res 1
pI: .res 1
pXl: .res NP
pX: .res NP
pYl: .res NP
pY: .res NP
pU: .res NP
pV: .res NP
pL: .res NP
pwZ: .res 1
pwD: .res 1
pwT: .res 1
pwF: .res 1
pwS: .res 1
pwP: .res 1
pwC: .res 1
pwN: .res 1
pwK: .res 1
bM: .res 1            ; Miniboss: 0 noch nicht, 1 da, 2 besiegt
fCl: .res 1           ; Uhr fuer Gegnerschuesse
tX: .res 4            ; Felstore: linke Kante + 20 (0 = frei)
tXl: .res 4
tY: .res 4            ; Mitte der Luecke (Bildzeile)
tG: .res 4            ; halbe Luecke, Bit 7 = wandert
tW: .res 4            ; Breite (Tor 16, Tunnelstueck 60)
tK: .res 4            ; 1 = schliesst links an ein Tunnelstueck an
tL: .res 1            ; zuletzt gesetztes Tor
oE: .res 10           ; Einflug von oben/unten: Bilder, Bit 7 = von unten
pwE:
bK: .res 1            ; Bossfarbe
.segment "BSS"
L21: .res 256
L16: .res 256
lit: .res 1000
.assert lit=$C900, error, "unp.s benutzt lit"
;      ; Lichtstaerke je Zelle
evS: .res 24
evL: .res 24
evO: .res 24
evM: .res 24
evPt: .res 24
evC: .res 24
evXx: .res 24
evYy: .res 24
auSet: .res 1          ; geladener Musiksatz: 0 Karte 1, 1 Karte 2
stage: .res 1
loopN: .res 1
rw: .res 1
zeit: .res 2
idx: .res 2
hist: .res 2
echoN: .res 2
echoX: .res 1
echoY: .res 1
echoA: .res 1
echoF: .res 1
nolit: .res 1
ttl: .res 1
msg: .res 80
msgOn: .res 1
msgR: .res 1
fade: .res 1
sc16: .res 3
ambi: .res 1
lsz: .res 1
wob: .res 1
fin: .res 1
level: .res 1
sco: .res 3
disco: .res 1
grb: .res 112
.align 256
lvl: .res 256
; ------------------------------------------------------------
.segment "CODE"
 .word bend
 .word 2026
 .byte $9e,$32,$30,$36,$31,0
bend: .word 0
start: sei
 ldx #$ff
 txs
 jsr probe
 jsr sv_keep
 lda #$7f
 sta $dc0d
 sta $dd0d
 lda $dc0d
 lda $dd0d
 lda #0
 sta $d015
 sta $d020
 ; --- Datenteil $4000-$BFFF ins REU sichern (Bank $F0)
 lda #0
 sta $df02
 sta $df04
 lda #$40
 sta $df03
 sta $df05
 lda #$f0
 sta $df06
 lda #0
 sta $df07
 lda #$80
 sta $df08
 lda #0
 sta $df09
 sta $df0a
 lda #$35         ; RAM unter dem BASIC mitsichern
 sta 1
 lda #$90
 sta $df01
 lda #$37
 sta 1
 jsr LDBOOT
 bcc :+
 jmp nodata
: lda #$35
 sta 1
 lda #$c0
 sta $fc
 lda #0
 sta $fb
 tay
: sta ($fb),y
 iny
 bne :-
 inc $fc
 ldx $fc
 cpx #$d0
 bne :-
 tax
: sta $02,x
 inx
 cpx #$fa
 bne :-
 ldx #IT_AUD
 jsr unpk          ; Klang nach $E000
 ldx #IT_SPR
 jsr unpk          ; Sprites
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
 sta $d010
 sta $d017
 sta $d01b
 sta $d01d
 sta $d025
 lda #1
 sta $d026
 lda #$ff
 sta $d01c
 lda #$08
 sta $d018
 lda #$a7
 sta rnd
 jsr au_init
 jsr cls
 ldx #0
 lda #$10
: sta L16,x
 inx
 bne :-
 lda #251
 sta ln
 sta $d012
 lda #$3b
 sta $d011
 lda #1
 sta $d01a
 sta $d019
 jsr sv_boot
 cli
 jmp intro
nmi: rti
.include "save.s"
.repeat 64,i
.charmap 32+i,i
.endrepeat
; ---- Entpacken aus dem REU: X = Nummer in der Liste (build.py). Der Entpacker (unp.s) wird dazu nach $0400 geholt
unpk: ldy #8
: lda upj,y
 sta $df02,y
 dey
 bpl :-
 lda #$91
 sta $df01
 jmp $0400
upj: .word $0400,$4300
 .byte $f0
 .word $0400
 .byte 0,0
; ------------------------------------------------------------ Rasterkern: jede Zeile ein IRQ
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
irqy: lda bLyy       ; zweite Bossreihe: Y schon jetzt umsetzen
 sta $d00b
 sta $d00d
 sta $d00f
 jmp irqx
irqp: lda bLpt
 clc
 adc #3
 sta SCRN+$3fd
 adc #1
 sta SCRN+$3fe
 adc #1
 sta SCRN+$3ff
 jmp irqx
irqs: sty iy
 ldy evI
 ldx evS,y         ; Platz
 lda evPt,y
 sta SCRN+$3f8,x
 lda evC,y
 sta $d027,x
 lda $d010
 and nbit,x
 ora evM,y
 sta $d010
 txa
 asl
 tax
 lda evXx,y
 sta $d000,x
 lda evYy,y
 sta $d001,x
 iny
 sty evI
 lda evL,y
 sta evN
 ldy iy
 ldx ln
 cpx bL1
 beq irqy
 cpx bL2
 beq irqp
 jmp irqx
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
nbit: .byte $fe,$fd,$fb,$f7,$ef,$df,$bf,$7f
bitT: .byte 1,2,4,8,16,32,64,128
bPtr: .byte 0
bLpt: .byte 0
bLyy: .byte 0
; ------------------------------------------------------------ Ein Bild
frame: lda vb             ; zu spaet dran? Das Sichern ins REU haelt den Prozessor an und wuerde den Rasterkern
 beq idle            ; aus dem Tritt bringen (ein Bild ohne Himmel und Figuren). Dann lieber sauber ein Bild warten
 lda $d011
 bpl :+
 lda $d012           ; Zeile 256 und weiter
 cmp #24
 bcc idle
 bcs frl
: lda $d012
 cmp #250
 bcs idle
frl: jsr au_tick         ; die Musik laeuft weiter
 lda #0
 sta vb
idle: lda vb
 beq idle
 lda #0
 sta vb
 lda rw
 bne fr_rw
 jsr au_tick
 jsr stash
 jmp fr_go
fr_rw: jsr unstash
 jsr au_out
fr_go: jsr mux
 jsr raster
 jsr render
 jmp input
; ---- REU: Zustand sichern / zurueckholen
reuau: lda #<au_state     ; zweiter Block: Klang (Platz + $700)
 sta $df02
 lda #>au_state
 sta $df03
 lda #0
 sta $df04
 lda $df05
 and #$f8
 ora #7
 sta $df05
 lda #<(au_state_end-au_state)
 sta $df07
 lda #>(au_state_end-au_state)
 sta $df08
 rts
reuadr: lda #<stt0
 sta $df02
 lda #>stt0
 sta $df03
 lda #0
 sta $df04
 sta $df07
 sta $df09
 sta $df0a
 lda idx
 asl
 asl
 asl
 sta $df05
 lda idx+1
 sta t0
 lda idx
 lsr t0
 ror
 lsr t0
 ror
 lsr t0
 ror
 lsr t0
 ror
 lsr t0
 ror
 sta $df06
 lda #7
 sta $df08
 rts
stash: ; zuerst Echo aus dem alten Zeitstrang lesen
 lda #0
 sta echoA
 lda echoN
 ora echoN+1
 beq m_st2
 jsr reuadr
 lda #<echoB
 sta $df02
 lda #>echoB
 sta $df03
 lda #8
 sta $df07
 lda #0
 sta $df08
 lda #$91
 sta $df01
 lda echoB+1
 sta echoX
 lda echoB+2
 sta echoY
 lda echoB+3
 sta echoF
 lda echoB+4
 sta echoA
 lda echoN
 bne :+
 dec echoN+1
: dec echoN
m_st2: lda oX
 sta eX
 lda oY
 sta eY
 lda oT
 sta eA
 jsr reuadr
 lda #$90
 sta $df01
 jsr reuadr
 jsr reuau
 lda #$90
 sta $df01
 inc idx
 bne :+
 inc idx+1
: lda idx+1
 cmp #$1e          ; 7680 Bilder
 bcc :+
 lda #0
 sta idx+1
: lda hist+1
 cmp #$1d
 bcs :+
 inc hist
 bne :+
 inc hist+1
: rts
echoB: .res 10
unstash: lda hist
 ora hist+1
 beq :+++
 lda hist
 bne :+
 dec hist+1
: dec hist
 inc echoN
 bne :+
 inc echoN+1
: lda idx
 bne :++
 lda idx+1
 bne :+
 lda #$1e
 sta idx+1
: dec idx+1
: dec idx
 jsr reuadr
 lda #$91
 sta $df01
 jsr reuadr
 jsr reuau
 lda #$91
 sta $df01
 rts
; ------------------------------------------------------------ Sprite-Verteilung
; Anzeigeobjekte: 0 Falter, 1 Echo, 2-11 Gegner/Explosionen (Objekte 10-19)
mux: ldx #NDSP-1
 lda #255
: sta dY,x
 dex
 bpl :-
 lda oT
 beq mx1
 lda inv
 and #2
 bne mx1
 lda oY
 sta dY
mx1: lda echoA
 beq mx2
 lda rw
 bne mx2
 lda tick
 and #1
 bne mx2
 lda echoY
 sta dY+1
mx2: ldx #9
: lda oT+10,x
 beq :+
 lda oX+10,x
 beq :+
 cmp #173
 bcs :+
 lda oY+10,x
 sta dY+2,x
: dex
 bpl :--
 ldx #1           ; Sortieren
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
 cpx #12
 bne so1
 lda #32
 ldx #7
: sta sfr,x
 dex
 bpl :-
 lda #8
 sta t7
 lda bOn
 beq :+
 lda #5           ; 5-7 gehoeren dem Boss
 sta t7
: ldy #0          ; Ereigniszaehler
 sty t6
mxl: ldx t6
 cpx #12
 bcs mx9
 lda order,x
 tax
 lda dY,x
 cmp #255
 beq mx9
 stx t5
 ; fruehesten freien Platz suchen
 ldx #0
 stx t4
 lda sfr
 sta t3
: inx
 cpx t7
 bcs :+
 lda sfr,x
 cmp t3
 bcs :-
 sta t3
 stx t4
 bcc :-
: ldx t5
 lda dY,x
 cmp t3
 beq mxn
 bcc mxn          ; kein Platz mehr
 sta evYy,y
 clc
 adc #22
 ldx t4
 sta sfr,x
 txa
 sta evS,y
 lda t3
 sta evL,y
 jsr mxobj
 iny
mxn: inc t6
 bne mxl
mx9: lda #255
 sta evL,y
 lda #0
 sta evI
 lda evL
 sta evN
 ; Freigabe
 lda bOn
 beq :+
 lda bX
 cmp #190
 bcs :+
 jsr bossspr
 lda #$ff
 bne :++
: lda #255
 sta bL1
 sta bL2
 lda #0
 sta $d00b
 sta $d00d
 sta $d00f
 lda #$ff
: sta $d015
 ldx #14          ; alte Reste ausblenden
 lda #0
 ldy bOn
 beq :+
 ldx #8
: sta $d001,x
 dex
 dex
 bpl :-
 rts
; Position, Bild, Farbe fuer Anzeigeobjekt X -> Ereignis Y
mxobj: ldx t5
 beq *+5
 jmp mxo1
 lda oXl
 asl
 lda oX
 jsr mxpos
 lda oP
 sta evPt,y
 lda oF
 bne mxw
 lda disco
 cmp #5
 lda #7
 ldx pwS
 beq *+4
 lda #3          ; Schild faerbt den Falter
 bcc :+
 lda tick
 lsr
 lsr
 and #7
 tax
 lda dcol,x
: sta evC,y
 rts
dcol: .byte 2,8,7,5,3,14,4,10
mxo1: cpx #1
 bne :+
 lda #0
 asl
 lda echoX
 jsr mxpos
 lda tick
 lsr
 lsr
 and #3
 clc
 adc #P_MOTH
 sta evPt,y
 lda #3
 sta evC,y
 rts
: lda oXl+8,x
 asl
 lda oX+8,x
 jsr mxpos
 ldx t5
 lda oP+8,x
 sta evPt,y
 lda oF+8,x
 beq :+
 dec oF+8,x
mxw: lda #1
 sta evC,y
 rts
: lda oT+8,x
 cmp #3
 beq mxf
 ; Licht an seiner Stelle bestimmt die Farbe
 lda oY+8,x
 sec
 sbc #40
 lsr
 lsr
 lsr
 tax
 lda ltl,x
 sta sp0
 lda lth,x
 sta sp0+1
 ldx t5
 lda oX+8,x
 sec
 sbc #6
 lsr
 lsr
 sty t2
 tay
 lda (sp0),y
 ldy t2
 cmp #4
 bcs mxf
 cmp #2
 bcs :+
 lda evOn         ; Finsternis: nur die Augen
 cmp #1
 bne mxf
 lda #0
 sta evC,y
 rts
: lda evOn
 cmp #1
 bne mxf
 lda oC+8,x
 tax
 lda dark,x
 sta evC,y
 rts
mxf: lda oC+8,x
 sta evC,y
 rts
mxpos: rol
 sta evXx,y
 lda #0
 bcc :+
 ldx t4
 lda bitT,x
: sta evM,y
 rts
; Boss: Plaetze 5-7 direkt setzen
bossspr: lda bX
 sec
 sbc #18
 jsr bsx
 sta $d00a
 lda $d010
 and #$1f
 bcc :+
 ora #$20
: sta $d010
 lda bX
 sec
 sbc #6
 jsr bsx
 sta $d00c
 bcc :+
 lda $d010
 ora #$40
 sta $d010
: lda bX
 clc
 adc #6
 jsr bsx
 sta $d00e
 bcc :+
 lda $d010
 ora #$80
 sta $d010
: lda bY
 sec
 sbc #21
 sta $d00b
 sta $d00d
 sta $d00f
 clc
 adc #4
 sta bL1
 adc #17
 sta bL2
 lda bY
 sta bLyy
 lda bPtr
 sta bLpt
 sta SCRN+$3fd
 clc
 adc #1
 sta SCRN+$3fe
 adc #1
 sta SCRN+$3ff
 lda bFl
 beq :+
 lda #1
 bne :++
: lda bK
: sta $d02c
 sta $d02d
 sta $d02e
 rts
bsx: cmp #176        ; ausserhalb rechts: verstecken
 bcc :+
 lda #176
: asl
 rts
dark: .byte 0,15,9,14,6,11,0,10,9,0,8,0,11,5,4,12
; ------------------------------------------------------------ Rastertabellen
raster: lda fin
 beq :+
 rts
: lda stgrad
 sta sp0
 lda stgrad+1
 sta sp0+1
 ldy #111
 ldx fade
 beq rs1
rsf: lda (sp0),y     ; abgedunkelt
 sty t0
 tay
 ldx fade
: lda dark,y
 tay
 dex
 bne :-
 ldy t0
 sta L21+67,y
 dey
 bpl rsf
 bmi rs2
rs1: lda (sp0),y
 sta L21+67,y
 dey
 bpl rs1
rs2: ; Baender
 ldx #2
: lda #7
 sec
 sbc bPx,x
 ora #$10
 sta sc16,x
 dex
 bpl :-
 lda sc16
 ldx #39
: sta L16+123,x
 dex
 bpl :-
 lda sc16+1
 ldx #47
: sta L16+163,x
 dex
 bpl :-
 lda sc16+2
 ldx #39
: sta L16+211,x
 dex
 bpl :-
 ; Waldhintergrund = Bergkoerper
 lda cMb
 ldx #47
: sta L21+163,x
 dex
 bpl :-
 lda cGb
 ldx #39
: sta L21+211,x
 dex
 bpl :-
 lda #$10
 ldx #55
: sta L16+67,x
 dex
 bpl :-
 ; Zeitverzerrung: Zeilen wackeln
 lda wob
 beq rs9
 ldx #250
rsw: txa
 clc
 adc tick
 asl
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
 adc L16,x
 and #7
 ora #$10
 sta L16,x
 dex
 cpx #66
 bne rsw
 lda rw
 beq rs9
 ldy #7           ; Stoerstreifen
: jsr rndx
 and #127
 clc
 adc #70
 tax
 lda rnc,y
 sta L21,x
 sta L21+1,x
 dey
 bpl :-
rs9: lda flash
 beq :+
 lsr
 lsr
 tax
 lda flc,x
 ldx #111
rsl: sta L21+67,x
 dex
 dex
 bpl rsl
: rts
flc: .byte 6,14,3,1,1,1,1,1
rnc: .byte 11,12,6,14,11,12,6,4
rndx: lda rx1        ; unabhaengiger Zufall (nicht im Zustand)
 asl
 rol rx2
 bcc :+
 eor #$2d
: adc tick
 sta rx1
 eor rx2
 rts
rx1: .byte 77
rx2: .byte 13
; ------------------------------------------------------------ Bild aufbauen
render: lda ttl
 cmp #2
 bne :+
 rts
: lda fin
 beq :+
 jsr $8003
 ldx #24
 lda #0
rf1: sta sc2,x
 dex
 bpl rf1
 jsr hud
 jsr msgdraw
 jsr parts
 jmp swobj
: jsr sky
 ldx #24
: lda #0
 sta sc2,x
 dex
 bpl :-
 ldx #4
 lda #7
 sec
 sbc bPx
 lsr
: sta sc2+9,x
 dex
 bpl :-
 ldx #5
 lda #7
 sec
 sbc bPx+1
 lsr
: sta sc2+14,x
 dex
 bpl :-
 ldx #4
 lda #7
 sec
 sbc bPx+2
 lsr
: sta sc2+20,x
 dex
 bpl :-
 lda ttl
 cmp #2
 beq rnt           ; Szenen ohne Landschaft
 jsr bands
rnt: jsr swobj
 jsr parts
 lda ttl
 cmp #1
 beq :+
 jsr xtor
: jsr hud
 jsr msgdraw
 jsr ambient
 lda ttl
 cmp #1
 beq rntt
 jsr lights
 jsr xtof            ; Fels bekommt Lichtstufe 8
 jmp colors
rntt: jsr lights
 jmp colors
; Himmel zuruecksetzen: 2240 Bytes
sky: ldx #0
sk1: 
 .repeat 8,p
 lda SKY+p*256,x
 sta BMP+640+p*256,x
 .endrep
 inx
 bne sk1
 ldx #191
: lda SKY+2048,x
 sta BMP+640+2048,x
 dex
 cpx #255
 bne :-
 rts
; Landschaft: 16 Reihen aus Zellzeigern
bands: ldx #0
bn1: stx t0          ; Reihe 0-15
 lda rowb,x
 tay
 lda bCol,y
 and #127
 sta t1
 txa              ; Kartenzeiger: STG + Reihe*128
 lsr
 sta t2
 lda #0
 ror
 sta bnl+1
 sta bnh+1
 lda t2
 ora #>STG
 sta bnl+2
 clc
 adc #8
 sta bnh+2
 lda bdl,x
 sta sp1
 lda bdh,x
 sta sp1+1
 lda #40
 sta t2
 ldx t1
bn2:
bnl: lda STG,x
 sta sp0
bnh: lda STG+$800,x
 sta sp0+1
 ldy #7
 .repeat 7
 lda (sp0),y
 sta (sp1),y
 dey
 .endrep
 lda (sp0),y
 sta (sp1),y
 lda sp1
 clc
 adc #8
 sta sp1
 bcc :+
 inc sp1+1
: inx
 bpl :+
 ldx #0
: dec t2
 bne bn2
 ldx t0
 inx
 cpx #16
 beq *+5
 jmp bn1
 rts
rowb: .byte 0,0,0,0,0,1,1,1,1,1,1,2,2,2,2,2
bdl: .repeat 16,i
 .byte <(BMP+(9+i)*320)
 .endrep
bdh: .repeat 16,i
 .byte >(BMP+(9+i)*320)
 .endrep
; ---- Pixel setzen: px (0-159), py (0-199)  -> Bitpaar 11, Zelle wird hell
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
; ---- Funken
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
; ---- Wetter: reine Funktion der Bildnummer (laeuft auch rueckwaerts)
ambient: ldx #63
am1: stx k1
 lda ttl
 bne :+
 ldy stage
 lda aVy,y
 sta t3
 lda aVx,y
 sta t4
 jmp am2
: lda #1
 sta t3
 sta t4
am2: lda amS,x        ; Startwerte aus Tabelle
 sta t0
 lda frm
 jsr mulsm         ; frm*vy (vy in t3) -> A
 clc
 adc t0
am3: cmp #184
 bcc :+
 sbc #184
 jmp am3
: adc #16
 sta py
 lda t4
 sta t3
 lda frm
 jsr mulsm
 clc
 adc amS+64,x
 sta t1
 lda py           ; etwas Schlingern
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
 clc
 adc t1
: cmp #160
 bcc :+
 sbc #160
: sta px
 jsr plot
 ldx k1
 dex
 bpl am1
 rts
; A*t3 (t3 klein, mit Vorzeichen in Bit7), Bruchteil je Teilchen
mulsm: sta t5
 lda t3
 bmi ms2
 beq ms0
 tay
 lda #0
: clc
 adc t5
 dey
 bne :-
ms0: rts
ms2: and #$7f
 tay
 lda #0
: sec
 sbc t5
 dey
 bne :-
 rts
;     Nacht1 Gluehstaub, 2 Schnee, 3 Regen, 4 Funken aufwaerts
aVy: .byte $00,1,4,$81,$82,1,$81,2, 1,2,$81,$82,$81,1,$81,1
aVx: .byte $81,$82,$82,$81,$81,$81,$82,$81, $81,$81,$81,$82,$81,$82,$81,$82
amS: .repeat 128,i
 .byte (i*i*37+i*91+13) .mod 184
 .endrep
; ---- Software-Objekte: Schuesse, Kugeln, Lichtkugeln
swobj: ldx #NOBJ-1
m_sw1: lda oT,x
 beq m_sw9
 cmp #18           ; Spinnenfaden
 bne m_sw0
 stx k0
 jsr xthrd
 jmp m_sw8
m_sw0:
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
 lda pwS           ; Schild: kreisende Lichter
 beq shr9
 lda oT
 beq shr9
 lda #7
 sta k0
shr1: ldx #0
 jsr objpx
 lda k0
 asl
 asl
 asl
 sta t0
 lda tick
 clc
 adc t0
 asl
 asl
 tay
 sty k1
 lda sinT,y
 jsr asr3
 cmp #$80
 ror
 clc
 adc px
 sta px
 lda k1
 clc
 adc #64
 tay
 lda sinT,y
 jsr asr3
 clc
 adc py
 sta py
 jsr plot
 inc px
 jsr plot
 inc py
 jsr plot
 dec px
 jsr plot
 dec k0
 bpl shr1
shr9: rts
swl: .byte <shA,<shA,<shB,<shC
swh: .byte >shA,>shA,>shB,>shC
shA: .byte <-4,0,<-3,0,<-2,0,<-1,0,0,0,1,0,2,0,<-1,<-1,0,<-1,1,<-1,<-1,1,0,1,1,1,127
shB: .byte 0,<-2,<-1,<-1,0,<-1,1,<-1,<-1,0,0,0,1,0,<-1,1,0,1,1,1,0,2,127
shC: .byte 0,<-5,0,<-4,<-1,<-3,0,<-3,1,<-3,<-1,<-2,0,<-2,1,<-2,<-2,<-1,<-1,<-1,0,<-1,1,<-1,2,<-1,<-3,0,<-2,0,<-1,0,1,0,2,0,3,0,<-2,1,<-1,1,0,1,1,1,2,1,<-1,2,0,2,1,2,0,3,0,4,127
; ------------------------------------------------------------ Licht
ltl: .repeat 25,i
 .byte <(lit+i*40)
 .endrep
lth: .repeat 25,i
 .byte >(lit+i*40)
 .endrep
lights: ldx #0         ; loeschen (Rest vom Vorbild klingt nach)
lc1:
 .repeat 4,p
 ldy lit+p*250,x
 lda decay,y
 sta lit+p*250,x
 .endrep
 inx
 cpx #250
 bne lc1
 lda nolit
 beq *+5
 jmp li9
 ; Falter
 lda oT
 beq li2
 ldx #0
 jsr objpx
 lda light
 lsr
 lsr
 clc
 adc #4
 sta lsz
 lda evOn
 cmp #1
 bne :+
 lda lsz
 sec
 sbc lvl+7
 sta lsz
: cmp #2
 bne :+
 dec lsz
 dec lsz
: lda tick          ; Flackern
 and #7
 bne :+
 inc lsz
: jsr lamp
li2: lda evOn
 cmp #1
 beq lem9
 ldy STG+$3ec0       ; feste Lichter: Fenster, Laternen, Glut
 beq lem9
 ldx #0
lem1: sty t7
 lda STG+$3ec2,x
 cmp #11
 lda bCol+1
 bcc :+
 lda bCol+2
: sta t0
 lda STG+$3ec1,x
 sec
 sbc t0
 and #127
 cmp #40
 bcs lem5
 sta t0
 lda STG+$3ec2,x
 clc
 adc #9
 sta t1
 lda STG+$3ec3,x
 sta lsz
 stx k0
 lda t7
 pha
 jsr lampc
 pla
 sta t7
 ldx k0
lem5: inx
 inx
 inx
 ldy t7
 dey
 bne lem1
lem9: lda echoA
 beq :+
 lda rw
 bne :+
 lda echoX
 sec
 sbc #6
 sta px
 lda echoY
 sec
 sbc #40
 sta py
 lda #6
 sta lsz
 jsr lamp
: ldx #29
li3: lda oT,x
 beq li5
 cmp #6           ; Kapsel
 bne :+
 lda #5
 bne li4
: cmp #3
 bne :+
 lda #6            ; Explosion
 bne li4
: cmp #2
 bne :+
 lda #2
 bne li4
: cmp #4
 bne :+
 lda #2
 bne li4
: cmp #5
 bne :+
 lda #4
 bne li4
: cmp #13          ; Irrlicht
 bne :+
 lda #3
 bne li4
: cmp #15          ; Gluehkaefer
 bne li5
 lda #4
li4: sta lsz
 lda oX,x
 cmp #172
 bcs li5
 stx k0
 jsr objpx
 jsr lamp
 ldx k0
li5: dex
 bne li3
 lda flash
 beq li9
 ldx #0
 lda #7
: sta lit+400,x
 sta lit+640,x
 inx
 bne :-
li9: rts
decay: .byte 0,0,1,2,3,3,4,5,2
; Lampe bei px,py (Pixel), Groesse lsz Zellen
lamp: lda px
 lsr
 lsr
 sta t0            ; Spalte
 lda py
 lsr
 lsr
 lsr
 sta t1            ; Reihe
lampc:
 ; Zeilen von t1-lsz bis t1+lsz
 lda t1
 sec
 sbc lsz
 bcs :+
 lda #0
: sta t2
la1: lda t2
 cmp #25
 bcc *+5
 jmp la9
 tax
 lda ltl,x
 sta sp0
 lda lth,x
 sta sp0+1
 lda t2
 sec
 sbc t1
 bcs :+
 eor #$ff
 adc #1
: cmp lsz
 beq :+
 bcs la9
: tax             ; |dy|
 lda sqr,x
 sta t3
 lda t0
 sec
 sbc lsz
 bcs :+
 lda #0
: tay
la2: tya
 sec
 sbc t0
 bcs :+
 eor #$ff
 adc #1
: cmp lsz
 beq :+
 bcs la5
: tax
 lda sqr,x
 clc
 adc t3            ; dx^2+dy^2
 bcs la4
 tax
 lda sqrt,x        ; Abstand*8
 sta t4
 ldx lsz
 lda ldiv,x        ; Helligkeit = 8 - Abstand*8/lsz
 tax
 lda #0
 sta t5
 ; t4*ldiv/64
 lda t4
 stx t6
 jsr mul8
 sta t5
 lda #8
 sec
 sbc t5
 bcc la4
 beq la4
 cmp #8
 bcc :+
 lda #7
: cmp (sp0),y
 bcc la4
 sta (sp0),y
la4: iny
 cpy #40
 bcc la2
 bcs la6
la5: ; rechts vorbei?
 cpy t0
 bcs la6
 iny
 bcc la2
la6: inc t2
 beq *+5
 jmp la1
la9: rts
; A*t6 >> 6 (Tabellenfrei, 8 Runden)
mul8: sta t7
 lda #0
 ldx #8
: lsr t7
 bcc :+
 clc
 adc t6
: ror
 dex
 bne :--
 asl               ; >>8 dann *4 ~ >>6 reicht als Naeherung
 asl
 rts
sqr: .repeat 16,i
 .byte i*i
 .endrep
sqrt: .include "sqrt.inc"
ldiv: .byte 255,255,32,21,16,13,11,9,8,7,6,6,5,5,5,4
; ---- Licht -> Farben
colors: lda ttl
 cmp #2
 bne *+5
 jmp co9
 ldx #0
 ldy #0
co1:
 .repeat 6,r
 ldy lit+(14+r)*40,x
 lda lF1,y
 sta SCRN+(14+r)*40,x
 lda lF2,y
 sta $d800+(14+r)*40,x
 .endrep
 .repeat 5,r
 ldy lit+(20+r)*40,x
 lda lG1,y
 sta SCRN+(20+r)*40,x
 lda lG2,y
 sta $d800+(20+r)*40,x
 .endrep
 inx
 cpx #40
 beq *+5
 jmp co1
co9: rts
lF1: .res 9            ; Stufe 8 = Felstor
lF2: .res 9
lG1: .res 9
lG2: .res 9
cMb: .byte 0
cGb: .byte 0
stgrad: .word 0
; Farbvariante des Levels (lvl+8) auf Farbe A
pv: stx pvx
 ldx ttl
 bne :+
 ldx lvl+8
 beq :+
 clc
 adc pvo,x
 tax
 lda pvt,x
: ldx pvx
 rts
pvx: .byte 0
pvo: .byte 0,0,16,32
pvt: .byte 0,1,4,3,6,5,6,13,12,11,14,11,14,3,14,15
 .byte 0,1,8,15,14,13,4,7,10,8,15,12,15,1,15,15
 .byte 0,7,8,13,2,13,9,7,10,9,7,9,8,7,4,10
; Farbsatz A laden (0-3 Naechte, 4 Titel)
colset: sta csj+3        ; Farben der Welt A aus dem REU nach $0200 (gfx/gfx.py: farben.bin)
 lda #<csj
 ldy #>csj
 jsr langd
 ldy #111
: lda $0200,y
 jsr pv
 sta grb,y
 dey
 bpl :-
 lda #<grb
 sta stgrad
 lda #>grb
 sta stgrad+1
 ldy #0
 ldx #0
: lda st_fbody,y
 jsr pv
 asl
 asl
 asl
 asl
 sta t0
 lda st_fedge,y
 jsr pv
 ora t0
 sta lF1,x
 lda st_fglow,y
 sta lF2,x
 lda st_gbody,y
 asl
 asl
 asl
 asl
 sta t0
 lda st_gbg,y
 jsr pv
 ora t0
 sta lG1,x
 lda st_gglow,y
 sta lG2,x
 iny
 inx
 cpx #8
 bne :-
 ldx #0
 lda st_mtn,x
 jsr pv
 sta cMb
 asl
 asl
 asl
 asl
 sta t1
 lda st_mtn+1,x
 jsr pv
 ora t1
 sta t1
 lda st_mtn+2,x
 sta t2
 lda st_sky,x
 asl
 asl
 asl
 asl
 ora st_sky+1,x
 sta t3
 lda st_sky+2,x
 sta t4
 lda t3               ; fuer die Felstore merken
 sta cSk
 lda t4
 sta cSk+1
 lda t1
 sta cSk+2
 lda t2
 sta cSk+3
 lda #0
 sta cGb
 ldx #0
: lda t3
 sta SCRN+80,x
 lda t4
 sta $d800+80,x
 inx
 bne :-
 ldx #23
: lda t3
 sta SCRN+80+256,x
 lda t4
 sta $d800+80+256,x
 dex
 bpl :-
 ldx #199
: lda t1
 sta SCRN+360-1+1,x
 lda t2
 sta $d800+360,x
 dex
 cpx #255
 bne :-
 rts
csj: .word $0200,0
 .byte $f6
 .word 256
cSk: .byte 0,0,0,0
st_sky=$0200+112
st_mtn=st_sky+3
st_fbody=st_mtn+3
st_fedge=st_fbody+8
st_fglow=st_fedge+8
st_gbody=st_fglow+8
st_gbg=st_gbody+8
st_gglow=st_gbg+8
; ------------------------------------------------------------ Schirm leeren
cls: lda #<BMP
 sta sp0
 lda #>BMP
 sta sp0+1
 ldx #32
 lda #0
 tay
: sta (sp0),y
 iny
 bne :-
 inc sp0+1
 dex
 bne :-
 ldx #0
: lda #$10
 sta SCRN,x
 sta SCRN+256,x
 sta SCRN+512,x
 sta SCRN+744,x
 lda #1
 sta $d800,x
 sta $d900,x
 sta $da00,x
 sta $dae8,x
 inx
 bne :-
 rts
; ------------------------------------------------------------ Text (Schrift 8x8, Bitpaar 11)
; Zeichen A nach sp1 (Bitmap), oder-verknuepft
putch: sta t0
 lda #0
 sta sp0+1
 lda t0
 asl
 rol sp0+1
 asl
 rol sp0+1
 asl
 rol sp0+1
 clc
 adc #<font
 sta sp0
 lda sp0+1
 adc #>font
 sta sp0+1
 ldy #7
: lda (sp0),y
 sta (sp1),y
 dey
 bpl :-
 rts
; Textzeile: X=Reihe Y=Spalte, sp2 = Text bis $ff
textat: stx t1
 sty t2
 lda cl320,x
 sta sp1
 lda ch320,x
 sta sp1+1
 tya
 asl
 asl
 asl
 bcc :+
 inc sp1+1
: clc
 adc sp1
 sta sp1
 bcc :+
 inc sp1+1
: ldy #0
ta1: lda (sp2),y
 cmp #$ff
 beq ta9
 sty t3
 jsr putch
 ldy t3
 iny
 lda sp1
 clc
 adc #8
 sta sp1
 bcc ta1
 inc sp1+1
 bne ta1
ta9: rts
cl320: .repeat 25,i
 .byte <(BMP+i*320)
 .endrep
ch320: .repeat 25,i
 .byte >(BMP+i*320)
 .endrep
; Farbe A fuer Reihe X (Bitpaar 11)
rowcol: sta t0
 lda crl,x
 sta sp0
 lda crh,x
 sta sp0+1
 ldy #39
 lda t0
: sta (sp0),y
 dey
 bpl :-
 rts
crl: .repeat 25,i
 .byte <($d800+i*40)
 .endrep
crh: .repeat 25,i
 .byte >($d800+i*40)
 .endrep
; Meldung (wird jedes Bild ueber den Himmel gelegt): msg 2x40
msgdraw: lda msgT
 beq :+
 lda #<msg
 sta sp2
 lda #>msg
 sta sp2+1
 ldx #4
 ldy #0
 jsr msgln
 lda #<(msg+40)
 sta sp2
 lda #>(msg+40)
 sta sp2+1
 ldx #6
 ldy #0
 jmp msgln
: rts
msgln: lda cl320,x
 sta sp1
 lda ch320,x
 sta sp1+1
 ldy #0
ml1: lda (sp2),y
 beq :+
 sty t3
 jsr putch
 ldy t3
: lda sp1
 clc
 adc #8
 sta sp1
 bcc :+
 inc sp1+1
: iny
 cpy #40
 bne ml1
 rts
; Meldung setzen: sp2 = 80 Zeichen
clrmsg: ldy #79
 lda #0
: sta msg,y
 dey
 bpl :-
 rts
setmsg: ldy #79
: lda (sp2),y
 sta msg,y
 dey
 bpl :-
 lda #110
 sta msgT
 rts
.macro MSG adr,dur
 lda #<adr
 sta sp2
 lda #>adr
 sta sp2+1
 jsr setmsg
 lda #dur
 sta msgT
.endmacro
.macro TXT row,col,adr
 lda #<adr
 sta sp2
 lda #>adr
 sta sp2+1
 ldx #row
 ldy #col
 jsr textat
.endmacro
; ------------------------------------------------------------ Eingabe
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
fired: lda joyO
 eor #$ff
 and joy
 and #$10
 cmp #$10
 rts
random: lda rnd
 asl
 rol rnd2
 bcc :+
 eor #$2d
: adc frm
 sta rnd
 eor rnd2
 rts
.include "play.s"
.segment "RODATA"
.include "logofarb.inc"
.include "sintab.inc"
