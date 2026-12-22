; ============================================================ DIE LEERE - Endboss von NACHTFALTER ULTIMATE
.setcpu "6502"
.include "mainlab.inc"
BMPA=$6000+640
MAPB=$B100              ; Wirbelkarte, gleicher Aufbau wie die Bitmap ab Reihe 2
ANGQ=$AB00              ; Winkel eines Viertels 56x32
H0=$A300
Q0=$A400
H1=$A500
Q1=$A600
HM=$A700
sid=$9BC1
NT=6
NS=9
; ---- Zustand (64 Byte, wird zurueckgespult)
BS=$C6C0
bEn=BS
bFin=BS+1
bT=BS+2
bTh=BS+3
bPh=BS+4                ; Phase 0-3
bEx=BS+5                ; Augenmitte x (px)
bEy=BS+6                ; Augenmitte in Zeilenpaaren ab Reihe 2
bIx=BS+7                ; Iris relativ
bIy=BS+8
bOp=BS+9                ; Lidoeffnung 0-32
bPu=BS+10               ; Pupille
bRo=BS+11               ; Drehung (16 Bit)
bRoh=BS+12
bTw=BS+13               ; Verdrillung
bSh=BS+14               ; Schrumpfen des Koerpers
bHi=BS+15               ; Treffer-Leuchten
bTr=BS+16               ; Phasenwechsel-Zaehler
bLy=BS+17               ; Laserzeile (0-199)
bLa=BS+18               ; Laser: 0 aus, 1-48 Warnung, >48 Feuer
bLd=BS+19
bDk=BS+20               ; Dunkelheit
bMx=BS+21
bMy=BS+22
bAt=BS+23               ; Angriffszaehler
bDi=BS+24               ; Richtung Spirale
bSo=BS+25               ; Sog aktiv
bCo=BS+26               ; Zusammenbruch
bTp=BS+27               ; 6x Tentakelspitze
bRi=BS+33               ; Ringlauf
bBe=BS+34               ; Tentakelphase
bBl=BS+35               ; Lichtring nach dem Zusammenbruch
.segment "ZEROPAGE"
d0: .res 2
z0: .res 1
z1: .res 1
z2: .res 1
z3: .res 1
z4: .res 1
z5: .res 1
z6: .res 1
z7: .res 1
row: .res 1
pr: .res 1
icx: .res 1
icy: .res 1
c0: .res 1
c1: .res 1
sy: .res 1
xl: .res 1
xr: .res 1
cl_: .res 1
cr_: .res 1
ec0: .res 1
ec1: .res 1
bx: .res 1
by: .res 1
v0: .res 2
v1: .res 2
z8: .res 1
z9: .res 1
.segment "CODE"
 jmp init
 jmp draw
 jmp logic
 jmp hit
 jmp touch
; ============================================================ Bild
draw: lda bEx
 clc
 adc bIx
 sta icx
 lda bEy
 clc
 adc bIy
 sta icy
 jsr lutb
 jsr irisb
 jsr shape
 jsr tents
 jsr dtent
 jsr eyes
 lda #0
 sta row
rowl: lda row             ; hinter dem Strahl bleiben
 asl
 asl
 asl
 adc #75
 tax
: lda vb
 bne :+
 cpx ln
 beq :+
 bcs :-
: jsr patch
 ; Koerpergrenzen dieser Reihe
 lda row
 asl
 asl
 tay
 sta pr
 lda #0
 sta c0
 lda #39
 sta c1
 lda #255
 sta ec0
 lda #0
 sta ec1
 ldx #4
rw1: lda bl,y
 cmp #255
 beq rwn             ; kein Koerper in diesem Paar -> alles zeichnen
 lsr
 lsr
 cmp c0
 bcc :+
 sta c0
: lda br,y
 lsr
 lsr
 cmp c1
 bcs :+
 sta c1
: lda al,y
 cmp #255
 beq rwm
 cmp ec0
 bcs :+
 sta ec0
: lda ar,y
 cmp ec1
 bcc :+
 sta ec1
: jmp rwm
rwn: lda #39
 sta c0
 sta c1
 iny
 dex
 bne rwx
 beq rw3
rwm: iny
 dex
 bne rw1
 beq rw3
rwx: iny
 dex
 bne rwx
rw3: ; links: Spalten 0..c0, rechts c1..39
 lda c0
 cmp #20
 bcs :+
 asl
 asl
 asl
 adc #8
 sta bge+1
 ldy #0
 jsr bg
 jmp rw4
: lda #160
 sta bge+1
 ldy #0
 jsr bg
rw4: jsr patch2
 lda c0
 cmp #20
 bcc rw5
 sbc #19
 asl
 asl
 asl
 sta bge+1
 ldy #0
 jsr bg
rw5: lda c1
 cmp #39
 bcc :+
 lda c0
 cmp #39
 beq rw6             ; schon ganz gezeichnet
 lda #39
: cmp c0
 bcs :+
 lda c0
: cmp #20
 bcs :+
 lda #20
: sec
 sbc #20
 asl
 asl
 asl
 tay
 lda #160
 sta bge+1
 jsr bg
rw6: jsr body
 jsr cols
 jsr bobs
 inc row
 lda row
 cmp #23
 beq :+
 jmp rowl
: jmp laser
; ---- Wirbel: selbstveraendernde Schleife, 8 Zeilen je Zelle
.macro BGP k
.ident(.sprintf("ma%d",k)): ldx MAPB+k*2,y
 lda H0,x
.ident(.sprintf("mb%d",k)): ldx MAPB+k*2+1,y
 ora Q0,x
.ident(.sprintf("da%d",k)): sta BMPA+k*2,y
 lda Q1,x
.ident(.sprintf("mc%d",k)): ldx MAPB+k*2,y
 ora H1,x
.ident(.sprintf("db%d",k)): sta BMPA+k*2+1,y
.endmacro
bg: BGP 0
 BGP 1
 BGP 2
 BGP 3
 tya
 clc
 adc #8
 tay
bge: cpy #160
 bcc bg
 rts
.macro PBG k
 lda z3
 ora #k*2
 sta .ident(.sprintf("da%d",k))+1
 ora #1
 sta .ident(.sprintf("db%d",k))+1
 stx .ident(.sprintf("da%d",k))+2
 stx .ident(.sprintf("db%d",k))+2
 lda z4
 eor #k*2
 sta .ident(.sprintf("ma%d",k))+1
 sta .ident(.sprintf("mc%d",k))+1
 ora #1
 sta .ident(.sprintf("mb%d",k))+1
 sty .ident(.sprintf("ma%d",k))+2
 sty .ident(.sprintf("mb%d",k))+2
 sty .ident(.sprintf("mc%d",k))+2
.endmacro
; Reihen 12-22 lesen die Karte gespiegelt (Zeilen rueckwaerts, zweiter Tabellensatz)
patch: ldx row
 beq :+
 cpx #12
 bne :++
: ldy #>H0
 cpx #12
 bne *+4
 ldy #>H0+4
 .repeat 4,k
 sty .ident(.sprintf("ma%d",k))+5
 .endrep
 iny
 .repeat 4,k
 sty .ident(.sprintf("mb%d",k))+5
 .endrep
 iny
 .repeat 4,k
 sty .ident(.sprintf("mc%d",k))+5
 .endrep
 iny
 .repeat 4,k
 sty .ident(.sprintf("da%d",k))+5
 .endrep
: lda rlo,x
 sta z3
 lda rhi,x
 tay
 cpx #12
 bcs :+
 lda rlo,x
 eor #$80
 sta z4
 bcc :++
: txa                  ; 22-Reihe
 eor #$ff
 clc
 adc #23
 tax
 lda rlo,x
 eor #$86
 sta z4
: lda mhi,x
 sty z5
 tay
 ldx z5
 sty z6
pt1: PBG 0
 PBG 1
 PBG 2
 PBG 3
 rts
patch2: ldx z5
 lda z3
 clc
 adc #160
 sta z3
 bcc :+
 inx
: ldy z6
 lda z4               ; Bits 1-2 bleiben erhalten
 clc
 adc #160
 sta z4
 bcc :+
 iny
: jmp pt1
mhi: .repeat 12,i
 .byte >(MAPB+i*320)
 .endrep
rlo: .repeat 23,i
 .byte <(BMPA+i*320)
 .endrep
rhi: .repeat 23,i
 .byte >(BMPA+i*320)
 .endrep
; ---- Umrisse von Koerper und Auge fuer alle 92 Zeilenpaare
shape: lda bT
 asl
 sta z4              ; Wabern
 lda bOp
 tax
 lda STL,x
 sta z0
 lda STH,x
 sta z1
 ldy #0
sh1: sty z5
 tya
 sec
 sbc bEy
 bcs :+
 eor #$ff
 adc #1
: tax                 ; |d|
 cpx #46
 bcs shn
 lda CT,x
 sec
 sbc bSh
 bcc shn
 beq shn
 sta z2
 tya                 ; links
 asl
 asl
 asl
 adc z4
 tax
 jsr wb
 clc
 adc z2
 bmi shn
 sta z3
 lda bEx
 sec
 sbc z3
 bcs :+
 lda #0
: sta bl,y
 txa                 ; rechts anders
 eor #$5a
 tax
 jsr wb
 clc
 adc z2
 clc
 adc bEx
 cmp #160
 bcc :+
 lda #159
: sta br,y
 jmp sh2
shn: lda #255
 sta bl,y
sh2: lda #255
 sta al,y
 iny
 cpy #92
 bne sh1
 lda bOp
 cmp #2
 bcc sh9
 lda #0              ; Mandelform: von der Mitte nach aussen
 sta z2
 sta z3
 lda bEy
 sta z4
 sta z5
sh4: ldx z3
 cpx #32
 bcs sh9
 lda bEx
 sec
 sbc AW,x
 sta z6
 lda bEx
 clc
 adc AW,x
 sta z7
 ldy z4
 bmi :+
 lda z6
 sta al,y
 lda z7
 sta ar,y
: ldy z5
 cpy #92
 bcs :+
 lda z6
 sta al,y
 lda z7
 sta ar,y
: dec z4
 inc z5
 lda z2
 clc
 adc z0
 sta z2
 lda z3
 adc z1
 sta z3
 bcc sh4
sh9: rts
wb: lda sinT,x
 jsr asr3m
 cmp #$80
 ror
 cmp #$80
 ror
 rts
; ---- Koerper und Auge einer Reihe
body: lda #4
 sta z9
bo1: ldy pr
 lda bl,y
 cmp #255
 bne :+
 jmp bo9
: sta xl
 lda br,y
 sta xr
 tya
 asl
 adc #16
 tax
 lda ylo,x
 sta v0
 lda yhi,x
 sta v0+1
 ; Augenbereich?
 lda #255
 sta cl_
 lda al,y
 cmp #255
 beq bo2
 sec
 sbc #8
 lsr
 lsr
 sta cl_
 lda ar,y
 clc
 adc #7
 lsr
 lsr
 cmp #40
 bcc :+
 lda #39
: sta cr_
bo2: ; linker Rand
 lda xl
 lsr
 lsr
 sta z2
 jsr setd
 lda xl
 and #3
 tax
 lda (d0),y
 and MLi,x
 ora EL0,x
 sta (d0),y
 iny
 lda (d0),y
 and MLi,x
 ora EL0,x
 sta (d0),y
 lda EL1,x
 sta z3
 ; rechter Rand
 lda xr
 lsr
 lsr
 sta z4
 jsr setd
 lda xr
 and #3
 tax
 lda (d0),y
 and MR,x
 ora ER1,x
 sta (d0),y
 iny
 lda (d0),y
 and MR,x
 ora ER1,x
 sta (d0),y
 stx z5
 ; Fuellung z2+1 .. z4-1
 lda z2
 clc
 adc #1
 sta z6
 lda cl_
 cmp #255
 beq bo5
 sta z7              ; bis ausschliesslich
 jsr fill
 lda cr_
 clc
 adc #1
 cmp z6
 bcc bo5
 sta z6
bo5: lda z4
 sta z7
 jsr fill
 ; zweites Byte der Raender
 lda z2
 clc
 adc #1
 cmp cl_
 bcs bo6
 cmp z4
 bcs bo6
 jsr setd
 lda z3
 sta (d0),y
 iny
 sta (d0),y
bo6: lda z4
 sec
 sbc #1
 beq bo7
 cmp z2
 beq bo7
 bcc bo7
 ldx cl_
 cpx #255
 beq :+
 cmp cr_
 bcc bo7
 beq bo7
: jsr setd
 ldx z5
 lda ER0,x
 sta (d0),y
 iny
 sta (d0),y
bo7: lda cl_
 cmp #255
 beq bo9
 jsr eyel
bo9: inc pr
 dec z9
 beq :+
 jmp bo1
: rts
MLi: .byte $00,$c0,$f0,$fc
; Spalte A -> d0,y
setd: asl
 asl
 asl
 tay
 lda v0+1
 sta d0+1
 lda v0
 sta d0
 bcc :+
 inc d0+1
: rts
; schwarze Spalten z6 .. z7-1
fill: lda z7
 sec
 sbc z6
 bcc fi9
 beq fi9
 tax
 lda z6
 jsr setd
fi1: lda #0
 sta (d0),y
 iny
 sta (d0),y
 tya
 clc
 adc #7
 tay
 bcc :+
 inc d0+1
: dex
 bne fi1
fi9: rts
; ---- eine Augenzeile (2 Bildzeilen): Lider, Augapfel, Iris, Pupille
eyel: ldy pr
 lda al,y
 sta xl
 lda ar,y
 sta xr
 lda cl_             ; Lidfalten links
 asl
 asl
 tay
 lda xl
 sec
 sbc cl_
 sbc cl_
 sbc cl_
 sbc cl_
 tax
: dex
 bmi :+
 lda LID,x
 sta BUF,y
 iny
 bne :-
: lda icx             ; Winkelzeile aufbauen
 sec
 sbc xl
 bcs :+
 lda #0
: sta z0
 lda xr
 sec
 sbc icx
 bcs :+
 lda #0
: cmp z0
 bcs :+
 lda z0
: adc #7
 cmp #56
 bcc :+
 lda #55
: sta z0              ; groesster Abstand
 lda pr
 sec
 sbc icy
 ldy #0
 bcs :+
 eor #$ff
 adc #1
 ldy #$80
: sty eyf+1
 tax
 lda SQ+56,x
 sta eys+1
 cpx #27
 bcc :+
 ldx #26
: lda aql,x
 sta eya+1
 lda aqh,x
 sta eya+2
 lda icx
 clc
 adc #<ANGB
 sta eyb+1
 lda icx
 sec
 sbc z0
 clc
 adc #<ANGB
 sta eyc+1
 lda pr               ; jede Winkelzeile gilt fuer zwei Paare
 lsr
 bcs eyz
 ldx #0
 ldy z0
eya: lda ANGQ,x
eyb: sta ANGB,x
 eor #$7f
eyc: sta ANGB,y
 inx
 dey
 bpl eya
eyz:
 lda #<(SQ+56)
 sec
 sbc icx
 sta eyq+1
 lda #>(SQ+56)
 sbc #0
 sta eyq+2
 ldy xl
 clc
eyq: lda SQ,y
eys: adc #0
 tax
 lda RZ,x
 ldx ANGB,y
eyf: adc NOI0,x
 sta BUF,y
 iny
 cpy xr
 bcc eyq
 ; Lidfalten rechts
 ldx #0
: lda LID,x
 sta BUF,y
 iny
 inx
 cpx #12
 bne :-
 ; Schattenkante am Lid
 ldy xl
 lda #7
 sta BUF,y
 ldy xr
 sta BUF-1,y
 ; Schlitzpupille
 lda pr
 sec
 sbc icy
 bcs :+
 eor #$ff
 adc #1
: cmp #18
 bcs eyh
 tax
 lda bPu
 sec
 sbc SLT,x
 bcc eyh
 beq eyh
 sta z0
 asl
 sta z1
 lda icx
 sec
 sbc z0
 tay
 ldx z1
 lda #0
: cpy xl
 bcc :+
 cpy xr
 bcs :+
 sta BUF,y
: iny
 dex
 bne :--
eyh: lda icy             ; Glanzlicht
 sec
 sbc pr
 sec
 sbc #7
 cmp #4
 bcs eyo
 tax
 lda icx
 sec
 sbc #9
 tay
 lda #31
 cpy xl
 bcc eyo
 iny
 sta BUF,y
 cpx #0
 beq :+
 cpx #3
 beq :+
 sta BUF-1,y
 sta BUF+1,y
: sta BUF+1,y
eyo: ; Umwandeln in Bitmuster
 lda cl_
 jsr setd
 tya
 clc
 adc d0
 sta ey0+1
 ora #1
 sta ey1+1
 lda d0+1
 adc #0
 sta ey0+2
 sta ey1+2
 lda pr               ; Raster wechselt je Zeilenpaar
 lsr
 ldx #<C00
 bcc *+4
 ldx #<C10
 clc
 txa
 sta ec_0+1
 adc #32
 sta ec_1+1
 adc #32
 sta ec_2+1
 adc #32
 sta ec_3+1
 lda cr_
 sec
 sbc cl_
 clc
 adc #1
 sta z0
 lda cl_
 asl
 asl
 tay
eyp: ldx BUF,y
ec_0: lda C00,x
 ldx BUF+1,y
ec_1: ora C01,x
 ldx BUF+2,y
ec_2: ora C02,x
 ldx BUF+3,y
ec_3: ora C03,x
ey0: sta BMPA
ey1: sta BMPA
 iny
 iny
 iny
 iny
 lda ey0+1
 clc
 adc #8
 sta ey0+1
 ora #1
 sta ey1+1
 bcc :+
 inc ey0+2
 inc ey1+2
: dec z0
 bne eyp
 rts
aql: .repeat 27,i
 .byte <(ANGQ+i*56)
 .endrep
aqh: .repeat 27,i
 .byte >(ANGQ+i*56)
 .endrep
SLT: .byte 0,0,0,0,0,0,0,1,1,1,2,2,2,3,3,4,5,6
; ---- Zellfarben der Reihe
cols: ldx row
 lda rlo,x            ; Bitmapadresse/8
 sta d0
 lda rhi,x
 .repeat 3
 lsr
 ror d0
 .endrep
 clc
 adc #$34
 sta d0+1
 ldx bPh
 lda acol,x
 ldy bTr
 beq :+
 lda #$b4
: ldy #39
: sta (d0),y
 dey
 bpl :-
 lda ec1
 beq co9
 lda ec0
 clc
 adc #1
 lsr
 lsr
 tay
 lda ec1
 lsr
 lsr
 sta z0
 ldx bPh
 lda ecol,x
 ldx bHi
 beq :+
 lda #$8a
: sta (d0),y
 cpy z0
 iny
 bcc :-
co9: rts
acol: .byte $64,$6e,$b5,$92
ecol: .byte $28,$2a,$5d,$28
; ---- Wirbel-Tabellen: 16 Zonen x 16 Phasen
lutb: ldx #0
 stx z0              ; Index
lu1: lda z0
 lsr
 lsr
 lsr
 lsr
 sta z1              ; Zone
 tax
 lda bDk
 clc
 adc DK,x
 sta z2              ; Abdunkelung
 txa                 ; Ringe laufen durch die Zonen
 asl
 asl
 asl
 asl
 asl
 clc
 adc bRi
 tay
 lda sinT,y
 jsr asr3m
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 adc z2
 sta z2
 lda #0
 sta z5
 lda bBl             ; Lichtring (Zusammenbruch)
 beq lu2
 lsr
 lsr
 sec
 sbc z1
 bcc lu2
 cmp #6
 bcs lu2
 tay
 lda blt,y
 sta z5
lu2: txa                 ; Verdrillung je Zone
 asl
 asl
 asl
 adc bT
 tay
 lda sinT,y
 jsr asr3m
 sta z3
 lda #0
 ldy z1
 beq lu4
: clc
 adc bTw
 dey
 bne :-
lu4: clc
 adc z3
 clc
 adc bRoh
 sta z4
lu3: lda z4
 lsr
 tax
 lda WAV,x
 sec
 sbc z2
 bvc :+
 lda #0
: bpl :+
 lda #0
: clc
 adc z5
 cmp #25
 bcc :+
 lda #24
: tay
 ldx z0
 lda PH0,y
 sta H0,x
 lda PL0,y
 sta Q0,x
 lda PH1,y
 sta H1,x
 lda PL1,y
 sta Q1,x
 txa                 ; gespiegelte Phase fuer die untere Haelfte
 eor #15
 tax
 lda PH0,y
 sta HM,x
 lda PL0,y
 sta HM+$100,x
 lda PH1,y
 sta HM+$200,x
 lda PL1,y
 sta HM+$300,x
 lda z4
 clc
 adc #16
 sta z4
 inc z0
 lda z0
 and #15
 bne lu3
 lda z0
 beq :+
 jmp lu1
: rts
blt: .byte 10,24,20,14,8,4
; ---- Iris: Radialprofil und Fasern
irisb: lda bHi
 beq :+
 lda #3
: sta z1
 lda bPu
 lsr
 sta z0
 ldx #0
: lda RT,x
 clc
 adc #1
 sec
 sbc z0
 bcs :+
 lda #0
: tay
 lda PROF,y
 clc
 adc z1
 sta RZ,x
 inx
 bne :--
 lda bT
 lsr
 lsr
 sta z0
 ldx #0
: txa
 clc
 adc z0
 and #127
 tay
 lda NOI,y
 sta NOI0,x
 txa
 eor #$ff
 clc
 adc z0
 and #127
 tay
 lda NOI,y
 sta NOI1,x
 inx
 bpl :-
 rts
; ---- viele kleine Augen im Koerper
eyes: ldx #8
es1: lda #$f8
 sta sid+NT*NS,x
 lda bSh
 cmp #8
 bcs es8
 stx z8
 txa
 asl
 asl
 asl
 asl
 asl
 adc bT
 adc esx,x
 lsr
 cmp #90              ; Blinzeln
 bcs es8
 lda bEx
 clc
 adc esx,x
 sta sgx+NT*NS,x
 lda bEy
 clc
 adc esy,x
 cmp #92
 bcs es8
 asl
 adc #16
 sta sgy+NT*NS,x
 ldy #4
 jsr mkid
 sta sid+NT*NS,x
es8: dex
 bpl es1
 rts
; y=A, Bild Y -> Kennung: unterste Reihe*8 + Bild+1
mkid: sty z0
 clc
 adc BH,y
 bcs mki1
 sec
 sbc #16
 bcc mki2
 cmp #176
 bcc :+
mki1: lda #176
: and #$f8
 ora z0
 rts
mki2: lda #$f8
 rts
; Bilder, deren unterste Reihe jetzt fertig ist
bobs: lda row
 asl
 asl
 asl
 sta xl
 ldx #0
bb1: lda sid,x
 and #$f8
 cmp xl
 bne bb2
 stx z8
 lda sgx,x
 sta bx
 lda sgy,x
 sta by
 lda sid,x
 and #7
 jsr bob
 ldx z8
bb2: inx
 cpx #NT*NS+9
 bne bb1
 rts
esx: .byte <-14,3,18,<-26,28,<-20,<-3,14,<-30
esy: .byte <-33,<-36,<-31,<-25,<-23,32,36,33,24
; ---- Bild A mittig bei bx,by
bob: tax
 lda BH,x
 sta z0
 txa
 asl
 asl
 sta z1
 lda bx
 sec
 sbc #5
 bcs *+5
 jmp bo_9
 sta z2
 lsr
 lsr
 cmp #37
 bcc *+5
 jmp bo_9
 sta z3
 lda z2
 and #3
 ora z1
 tax
 lda BAL,x
 sta z4
 lda BAH,x
 tay
 .repeat 4,c
 lda z4
 ora #c*2
 sta .ident(.sprintf("k0%d",c))+1
 sta .ident(.sprintf("k2%d",c))+1
 ora #1
 sta .ident(.sprintf("k1%d",c))+1
 sta .ident(.sprintf("k3%d",c))+1
 sty .ident(.sprintf("k0%d",c))+2
 sty .ident(.sprintf("k1%d",c))+2
 sty .ident(.sprintf("k2%d",c))+2
 sty .ident(.sprintf("k3%d",c))+2
 .endrep
 lda by
 and #$fe
 sec
 sbc z0
 clc
 adc #1
 sta z5              ; oberste Zeile
 lda z3
 asl
 asl
 asl
 sta z6
 lda #0
 rol
 sta z7
 ldx #0
bo_1: ldy z5
 cpy #16
 bcc bo_2
 cpy #199
 bcs bo_2
 lda ylo,y
 clc
 adc z6
 sta d0
 lda yhi,y
 adc z7
 sta d0+1
 .repeat 4,c
 ldy #c*8
.ident(.sprintf("k0%d",c)): lda $ffff,x
 cmp #$ff
 beq :+
 and (d0),y
.ident(.sprintf("k1%d",c)): ora $ffff,x
 sta (d0),y
 iny
 lda (d0),y
.ident(.sprintf("k2%d",c)): and $ffff,x
.ident(.sprintf("k3%d",c)): ora $ffff,x
 sta (d0),y
:
 .endrep
bo_2: txa
 clc
 adc #8
 tax
 inc z5
 inc z5
 dec z0
 beq *+5
 jmp bo_1
bo_9: rts
; ---- Tentakelglieder berechnen (nur aus dem Zustand)
; A = Wert -> z2/z3 = *12, z4/z5 = *24
mul12: sta z2
 ldy #0
 cmp #$80
 bcc :+
 dey
: sty z3
 asl z2
 rol z3
 asl z2
 rol z3
 lda z2
 sta z4
 lda z3
 sta z5
 asl z2
 rol z3
 lda z2
 clc
 adc z4
 sta z2
 sta z4
 lda z3
 adc z5
 sta z3
 sta z5
 asl z4
 rol z5
 rts
tents: ldx #0
 stx z8
te1: ldx z8
 txa
 clc
 adc tnx,x
 sta z6
 lda tof,x
 clc
 adc bBe
 tay
 lda sinT,y
 jsr asr3m
 clc
 adc tba,x
 sta z7              ; Winkel
 tay                 ; Ansatz am Koerperrand: 34 px
 tya
 clc
 adc #64
 tay
 lda sinT,y
 jsr mul12
 lda z3              ; *24*... 6 Schritte zu 5.95
 asl
 sta z0
 asl
 clc
 adc z0
 clc
 adc bEx
 sta v0+1
 ldy z7
 lda sinT,y
 jsr mul12
 lda z5
 asl
 sta z0
 asl
 clc
 adc z0
 sta z0
 lda bEy
 asl
 adc #16
 clc
 adc z0
 sta v1+1
 lda #$80
 sta v0
 sta v1
 lda #0
 sta z9
te2: ; Glied ablegen
 ldx z8
 lda z9
 clc
 adc tnx,x
 tax
 lda v0+1
 sta sgx,x
 lda v1+1
 sta sgy,x
 ldx z8
 lda z9
 asl
 asl
 asl
 asl
 sta z0
 lda tof,x
 clc
 adc bBe
 clc
 adc bBe
 sec
 sbc z0
 tay
 lda sinT,y
 jsr asr3m
 ldy bPh
 cpy #1
 beq :+              ; Sturm: peitscht staerker
 cmp #$80
 ror
: clc
 adc z7
 sta z7
 tay
 tya
 clc
 adc #64
 tay
 lda sinT,y
 jsr mul12
 lda v0
 clc
 adc z2
 sta v0
 lda v0+1
 adc z3
 sta v0+1
 ldy z7
 lda sinT,y
 jsr mul12
 lda v1
 clc
 adc z4
 sta v1
 lda v1+1
 adc z5
 sta v1+1
 inc z9
 lda z9
 cmp #NS
 bne te2
 inc z8
 lda z8
 cmp #NT
 beq :+
 jmp te1
: rts
tnx: .repeat NT,i
 .byte i*NS
 .endrep
tof: .byte 0,90,170,40,215,130
tba: .byte 72,96,117,139,160,184
; Laenge von Tentakel X -> A
tlen: lda bSh
 cmp #6
 bcs tl0
 lda bTp,x
 bmi :+
 lda #NS
 rts
: and #$7f            ; waechst nach
 lsr
 lsr
 lsr
 lsr
 rts
tl0: lda #0
 rts
; Tentakel in die Bildliste eintragen
dtent: ldx #NT-1
dt1: stx z8
 jsr tlen
 sta z9
 ldy tnx,x
 lda #0
 sta xl
dt2: lda #$f8
 sta sid,y
 ldx xl
 cpx z9
 bcs dt4
 lda sgx,y
 cmp #160
 bcs dt4
 lda tsz,x
 inx
 cpx #NS
 bne :+
 lda #3               ; leuchtende Spitze
: sty z7
 tay
 ldx z7
 lda sgy,x
 jsr mkid
 ldy z7
 sta sid,y
dt4: iny
 inc xl
 lda xl
 cmp #NS
 bne dt2
 ldx z8
 dex
 bpl dt1
 rts
tsz: .byte 0,0,1,1,1,2,2,2,2
; ---- Laser
laser: ldx #183
las1: txa                ; Hitzeflimmern bei Sog und Phasenwechsel
 clc
 adc bT
 asl
 asl
 tay
 lda bSo
 ora bTr
 beq :+
 lda sinT,y
 jsr asr3m
 cmp #$80
 ror
 cmp #$80
 ror
: clc
 adc #$14
 sta L16+67,x
 lda #0
 sta L21+67,x
 dex
 cpx #255
 bne las1
 lda bLa
 bne :+
 rts
: lda bEy
 clc
 adc bIy
 asl
 adc #16
 sta z4
 lda icx             ; Laenge in Spalten
 lsr
 lsr
 sta z3
 lda bLa
 cmp #48
 bcs la2
 and #4              ; Warnlinie
 beq :+
 rts
: lda bLy
 and #$fe
 ldx #$88
 jmp laln
la2: ldy #0
la3: sty z2
 lda bLy
 and #$fe
 clc
 adc lao,y
 ldx lap,y
 jsr laln
 ldy z2
 iny
 cpy #14
 bne la3
 lda bLy
 and #$fe
 tax                 ; Gluehen ueber die ganze Breite
 lda #9
 .repeat 4,i
 sta L21+51-10+i,x
 sta L21+51+8+i,x
 .endrep
 lda #2
 .repeat 3,i
 sta L21+51-6+i*2,x
 sta L21+51+4+i*2,x
 .endrep
 rts
lao: .byte <-6,<-5,<-4,<-3,<-2,<-1,0,1,2,3,4,5,6,7
lap: .byte $88,$22,$aa,$ee,$ff,$ff,$ff,$ff,$ff,$ff,$bb,$aa,$22,$88
; Zeile A mit Muster X, Spalten 0..z3
laln: cmp #16
 bcc la9
 cmp #200
 bcs la9
 tay
 lda ylo,y
 sta d0
 lda yhi,y
 sta d0+1
 stx z0
 ldx z3
 ldy #0
: lda (d0),y
 ora z0
 sta (d0),y
 tya
 clc
 adc #8
 tay
 bcc :+
 inc d0+1
: dex
 bpl :--
la9: rts
.include "logic.s"
.segment "DATA"
.include "tables.inc"
.segment "BUFS"
NOI0: .res 128
NOI1=NOI0+$80
 .res 128
RZ: .res 256
ANGB: .res 174
BUF: .res 176
bl: .res 92
br: .res 92
al: .res 92
ar: .res 92
sgx: .res NT*NS+9
sgy: .res NT*NS+9
