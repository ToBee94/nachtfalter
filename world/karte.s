; ============================================================ karte.s - Weltkarte (org $A000, statt des Zusatzmoduls)
; Der Falter fliegt durch die echte Landschaft der Welt, jede Laterne ist ein Level. Zeichnen, Licht und Klang macht die Maschine.
; Rueckgabe in A: Level, 254 = Menue, 255 = andere Welt (svNode steht schon richtig)
.setcpu "6502"
.include "karlab.inc"
.include "../gfx/gfx.inc"
.include "../src/lang.inc"
.include "levels.inc"
BMP=$6000
ABST=46                ; Abstand der Laternen (Multicolor-Pixel)
RAND=70
P_LAMP=92
.repeat 64,i
.charmap 32+i,i
.endrepeat
.segment "CODE"
 jmp krun
 .res 21,$60
 jmp kdraw
 rts
 .res 2
krun: jsr clrobj
 jsr hudcol
 lda #1
 sta oT
 lda #26
 sta light
 ldx #0              ; Laternen-Sprites
: lda lamp0,x
 sta $4000+P_LAMP*64,x
 lda lamp0+256,x
 sta $4000+P_LAMP*64+256,x
 inx
 bne :-
 lda #<lgkart
 ldy #>lgkart
 jsr langd
 jsr offen
 lda svNode
 cmp acc
 bcc :+
 lda acc
 sta svNode
: ldx stage
 lda wSt,x
 sta ws
 lda wSt+1,x
 sec
 sbc ws
 sta wn
 lda svNode
 sec
 sbc ws
 sta node
 tax
 jsr npos
 lda k0x
 sta mwx
 lda k0x+1
 sta mwx+1
 lda k0y
 sta mwy
 lda #0
 sta mwf
 sta fly
 sta raus
 sta enterF
 sta cmf
 jsr ziel
 lda zx
 sta cam
 lda zx+1
 sta cam+1
 jsr kopf
 jsr banner
 lda #30
 sta zaehl
 jsr kstep
 jsr on
kloop: jsr kstep
 jsr frame
 lda zaehl
 beq :+
 dec zaehl
: lda raus           ; Abflug in eine andere Welt
 beq kl1
 dec raus
 bne kloop
 jsr off
 lda #255
 rts
kl1: lda fly
 bne kloop
 jsr f1key
 bcc :+
 lda #0
 sta msgT
 jsr sv_store
 jsr off
 lda #254
 rts
: lda zaehl
 bne kloop
 jsr fired
 bcc kl2
 lda joy
 and #1
 beq :+
 lda #254
 pha
 jsr off
 pla
 rts
: jmp betreten
kl2: lda joy
 lsr
 bcs kho
 lsr
 bcs kru
 lsr
 bcs kli
 lsr
 bcs kre
 jmp kloop
kho: ldx node          ; hoch: der Nachbar, der hoeher haengt
 inx
 jsr npos
 lda k0y
 cmp mwy
 bcc kre
 bcs kli
kru: ldx node
 inx
 jsr npos
 lda mwy
 cmp k0y
 bcc kre
kli: lda node
 beq :+
 sec
 sbc #1
 jmp kflug
: lda stage          ; erste Laterne: zurueck in die vorige Welt
 bne :+
 jmp kloop
: lda ws
 sec
 sbc #1
 sta svNode
 lda #255
 bne kweg
kre: lda ws
 clc
 adc node
 cmp acc
 bcc :+
 lda #7              ; dort ist es noch dunkel
 jsr sfx
 lda #16
 sta zaehl
 jmp kloop
: ldx node
 inx
 cpx wn
 beq :+
 txa
 jmp kflug
: lda ws
 clc
 adc wn
 sta svNode
 lda #1
kweg: sta rdir
 lda #34
 sta raus
 lda #9
 jsr sfx
 jsr sv_store
 jmp kloop
; Flug zur Laterne A
kflug: sta nto
 lda #0
 sta msgT
 lda nto
 tax
 jsr npos
 lda k0x
 sta fx1
 lda k0y
 sta fy1
 lda mwx
 sta fx0
 lda mwx+1
 sta fx0+1
 lda mwy
 sta fy0
 lda #0
 sta ft
 lda #1
 sta fly
 lda #9
 jsr sfx
 jmp kloop
; Level betreten: Lichtexplosion, dann dunkel
betreten: lda #5
 jsr sfx
 lda ws
 clc
 adc node
 sta svNode
 jsr sv_store
 ldx #0
 jsr objpx
 lda #90
 jsr spray
 lda #28
 sta raus
 sta enterF
: inc light
 lda light
 cmp #60
 bcc :+
 lda #60
 sta light
: jsr kstep
 jsr frame
 dec raus
 bne :--
 lda #0
 sta msgT
 jsr off
 lda svNode
 rts
; hoechstes offenes Level -> acc
offen: ldx #0
: lda svF,x
 bpl :+
 inx
 cpx #LV_FINAL
 bne :-
: stx acc
 rts
; Ort der Laterne X (0..wn) -> k0x (16 Bit), k0y
npos: stx npx
 lda #<RAND
 sta k0x
 lda #0
 sta k0x+1
 cpx #0
 beq np2
np1: lda k0x
 clc
 adc #ABST
 sta k0x
 bcc :+
 inc k0x+1
: dex
 bne np1
np2: lda stage
 asl
 adc stage
 adc npx
 and #15
 tax
 lda nyT,x
 sta k0y
 ldx npx
 rts
npx: .byte 0
nyT: .byte 128,158,176,150,118,104,134,166,184,152,120,142,172,140,108,124
; Kameraziel -> zx (16 Bit)
ziel: lda mwx
 sec
 sbc #66
 sta zx
 lda mwx+1
 sbc #0
 sta zx+1
 bcs :+
 lda #0
 sta zx
 sta zx+1
: rts
; ---- alles bewegen
kstep: inc frm
 bne :+
 inc frmH
: lda fly
 bne :+
 jmp ks3
: lda ft
 clc
 adc #7
 sta ft
 bcc ks1
 lda #0              ; angekommen
 sta fly
 sta tilt
 sta mwf
 ldx nto
 stx node
 jsr npos
 lda k0x
 sta mwx
 lda k0x+1
 sta mwx+1
 lda k0y
 sta mwy
 lda ws
 clc
 adc node
 sta svNode
 jsr sv_store
 lda #3
 jsr sfx
 ldx #0
 jsr objpx
 lda #24
 jsr spray
 jsr kopf
 jmp ks3
ks1: tax
 lda ease,x
 sta kf
 lda fx1             ; hoechstens 46 weit: 8 Bit mit Vorzeichen
 sec
 sbc fx0
 jsr smul
 lda k1
 sta mwf
 lda fx0
 clc
 adc k2
 sta mwx
 lda k2
 and #$80
 beq :+
 lda #$ff
: adc fx0+1
 sta mwx+1
 lda fy1
 sec
 sbc fy0
 jsr smul
 lda ft
 lsr
 tay
 lda sinT,y
 lsr
 lsr
 lsr
 sta k1
 lda fy0
 clc
 adc k2
 sec
 sbc k1
 sta mwy
 lda ft
 cmp #110
 lda #0
 bcs :+
 lda #4
: sta tilt
ks3: lda raus           ; Abflug: Falter beschleunigt zum Rand
 beq ks4
 lda fly
 bne ks4
 lda enterF
 bne ks4
 lda rdir
 bmi :+
 lda mwx
 clc
 adc #3
 sta mwx
 bcc ks5
 inc mwx+1
 bne ks5
: lda mwx
 sec
 sbc #3
 sta mwx
 bcs ks5
 lda mwx+1
 beq :+
 dec mwx+1
 jmp ks5
: lda #0
 sta mwx
 beq ks5
ks4: jsr ziel            ; Kamera folgt weich: ein Achtel des Weges je Bild
 lda #0
 sta k1
 lda zx
 sec
 sbc cam
 sta k2
 lda zx+1
 sbc cam+1
 sta k3
 ldy #3
: lda k3
 cmp #$80
 ror k3
 ror k2
 ror k1
 dey
 bne :-
 lda cmf
 clc
 adc k1
 sta cmf
 lda cam
 adc k2
 sta cam
 lda cam+1
 adc k3
 sta cam+1
ks5: ; ---- Ebenen: Boden 1:1, Mitte halb, Berge ein Achtel
 lda cmf
 asl
 lda cam
 rol
 sta ch
 lda cam+1
 rol
 sta ch+1             ; Kamera in Hires-Pixeln
 ldx stage
 lda ch
 clc
 adc woL,x
 sta k1
 lda ch+1
 adc woH,x
 sta k2
 ldx #2
 jsr ebene
 lsr k2
 ror k1
 dex
 jsr ebene
 lsr k2
 ror k1
 lsr k2
 ror k1
 dex
 jsr ebene
 ; ---- Falter
 lda mwf
 asl
 lda mwx
 rol
 sta k1
 lda mwx+1
 rol
 sta k2
 ldx #0
 jsr schirm
 lda tick
 asl
 tay
 lda sinT,y
 jsr asr3
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 adc mwy
 sec
 sbc #21              ; schwebt ueber der Laterne
 sta oY
 lda tick
 lsr
 lsr
 and #3
 clc
 adc tilt
 adc #P_MOTH
 sta oP
 ; ---- Laternen
 ldx #0
la1: cpx wn
 bcc :+
 lda #0               ; Platz leer
 sta oT+10,x
 jmp la8
: jsr npos
 asl k0x
 rol k0x+1
 lda k0x
 sta k1
 lda k0x+1
 sta k2
 txa
 pha
 clc
 adc #10
 tax
 jsr schirm
 pla
 tax
 txa                  ; sanft schaukeln
 asl
 asl
 asl
 asl
 asl
 adc tick
 tay
 lda sinT,y
 jsr asr3
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 adc k0y
 sta oY+10,x
 lda #0               ; Bild: 0 normal, 3 Boss, 6 Mond
 sta k3
 txa
 clc
 adc ws
 tay
 cpy #LV_FINAL
 bne :+
 lda #6
 bne la2
: txa
 clc
 adc #1
 cmp wn
 beq :+
 iny                  ; in der letzten Welt haengt der Mond hinter dem Boss
 cpy #LV_FINAL
 bne la3
 dey
 lda #3
 bne la2
: lda #3
la2: sta k3
 txa
 clc
 adc ws
 tay
 jmp la4
la3: dey
la4: cpy acc
 beq laoff
 bcs lazu
 lda svF,y            ; geschafft: brennt, Farbe nach Sternen
 and #3
 tay
 lda stC,y
 sta oC+10,x
 lda #3
 sta oT+10,x
 txa
 asl
 asl
 adc tick
 lsr
 lsr
 lsr
 and #1
 clc
 adc #1
la5: ldy k3
 cpy #6
 bne :+
 and #1
: clc
 adc k3
 adc #P_LAMP
 sta oP+10,x
la8: inx
 cpx #10
 beq :+
 jmp la1
: rts
laoff: lda tick          ; das naechste Ziel pulsiert
 lsr
 lsr
 and #7
 tay
 lda puC,y
 sta oC+10,x
 lda #3
 sta oT+10,x
 lda tick
 lsr
 lsr
 lsr
 lsr
 and #1
 clc
 adc #1
 bne la5
lazu: lda #11
 sta oC+10,x
 lda #9
 sta oT+10,x
 lda #0
 beq la5
stC: .byte 8,8,10,7
puC: .byte 1,1,3,14,6,14,3,1
; Ebene X aus k1/k2
ebene: lda k1
 and #7
 sta bPx,x
 lda k2
 sta k3
 lda k1
 lsr k3
 ror
 lsr k3
 ror
 lsr k3
 ror
 and #127
 sta bCol,x
 rts
; Weltort k1/k2 (Hires) -> Schirmort von Objekt X; 0 = nicht zu sehen
schirm: lda k1
 sec
 sbc ch
 sta k1
 lda k2
 sbc ch+1
 sta k2
 lda k1
 clc
 adc #12
 sta k1
 bcc :+
 inc k2
: lda k2
 cmp #2
 bcs :+
 lsr
 lda k1
 ror
 cmp #173
 bcs :+
 sta oX,x
 lda #0
 ror
 sta oXl,x
 rts
: lda #0
 sta oX,x
 rts
; A (mit Vorzeichen) * kf / 256 -> k2, Bruch k1
smul: sta k3
 cmp #$80
 bcc :+
 eor #$ff
 adc #0
: sta k2
 lda #0
 ldy #8
 lsr k2
: bcc :+
 clc
 adc kf
: ror
 ror k2
 dey
 bne :--
 ldy k2
 sty k1
 sta k2
 lda k3
 bpl :+
 lda #0
 sec
 sbc k1
 sta k1
 lda #0
 sbc k2
 sta k2
: rts
; ---- Lichterweg zwischen den Laternen (vom Zeichenkern nach dem Einfaerben gerufen)
kdraw: ldx #$ff
 lda stage
 bne :+
 inx
: stx seg
kd1: ldx seg            ; Anfang
 cpx #$ff
 bne :+
 ldx #0
: jsr npos
 lda k0y
 sta y0
 lda k0x
 sta x0
 lda k0x+1
 sta x0+1
 ldx seg
 cpx #$ff
 bne :+
 lda x0
 sec
 sbc #ABST
 sta x0
 lda x0+1
 sbc #0
 sta x0+1
: inx
 cpx wn
 bne :+
 dex
: jsr npos
 lda k0y
 sta y1
 lda seg              ; Weg offen?
 clc
 adc ws
 cmp acc
 lda #0
 rol
 sta zu
 lda #1
 sta kk
kd2: lda kk
 lsr
 bcc :+
 lda zu
 beq *+5
 jmp kd5
: ldx kk               ; Teilpunkt kk/8
 lda x0
 clc
 adc d46,x
 sta k1
 lda x0+1
 adc #0
 sta k2
 lda k1
 sec
 sbc cam
 sta px
 lda k2
 sbc cam+1
 bne kd5
 lda px
 cmp #159
 bcs kd5
 lda kk
 asl
 asl
 asl
 asl
 asl
 sta kf
 lda y1
 sec
 sbc y0
 jsr smul
 lda y0
 clc
 adc k2
 sec
 sbc #38
 sta py
 lda zu
 bne kd4
 jsr punkt            ; 2x2-Punkt
 lda tick              ; Lichtwelle laeuft den Weg entlang
 lsr
 lsr
 and #7
 cmp kk
 bne kd5
 dec px
 inc py
 jsr punkt
 inc px
 inc py
 jsr punkt
 inc px
 dec py
 jsr punkt
 dec px
 dec py
 dec py
 jsr punkt
 jmp kd5
; Punkt 2 breit, 2 hoch ab px,py; px,py bleiben
punkt: jsr plot
 inc py
 jsr plot
 inc px
 jsr plot
 dec py
 jsr plot
 dec px
 rts
kd4: jsr plot
kd5: inc kk
 lda kk
 cmp #8
 beq *+5
 jmp kd2
 inc seg
 lda seg
 cmp wn
 beq :+
 jmp kd1
: rts
d46: .byte 0,6,12,17,23,29,35,40
; ---- Kopfzeilen: Welt und Level der aktuellen Laterne
kopf: lda #<BMP
 sta sp0
 lda #>BMP
 sta sp0+1
 ldx #3
 ldy #0
 tya
: sta (sp0),y
 iny
 bne :-
 inc sp0+1
 dex
 beq :+
 cpx #1
 bne :-
: ldy #127
: sta (sp0),y
 dey
 bpl :-
 lda ws
 clc
 adc node
 sta gi
 cmp #LV_FINAL
 beq :+
 lda stage
 .byte $2c
: lda #16
 sta kwi
 tax
 lda #<LANGWN
 ldy #>LANGWN
 jsr hole
 ldx #0
 ldy #1
 jsr textk
 ldx gi
 lda #<LANGLN
 ldy #>LANGLN
 jsr hole
 ldx #1
 ldy #1
 lda kwi
 cmp #16
 beq :+
 jsr nummer
 ldy #6
 ldx #1
: jsr textk
 ; rechts: Besonderheit oder Rekord
 ldx node
 inx
 cpx wn
 beq kbo
 ldy gi
 iny
 cpy #LV_FINAL
 beq kbo
 ldx gi
 lda lvEv,x
 bne kev
 jmp krek
kbo: ldy gi
 cpy #LV_FINAL
 beq krek
 lda #8
kev: tay
 lda evTL,y
 sta sp2
 lda evTH,y
 sta sp2+1
 lda evTn,y
 tay
 ldx #0
 jsr textat
 ldx #10
 lda #10
: sta $d800+28,x
 dex
 bpl :-
 bmi kst
krek: ldx #11
 lda #15
: sta $d800+28,x
 dex
 bpl :-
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
 jsr zif
 lda svHi,x
 and #15
 jsr zif
 dex
 bpl :-
 lda #0
 jsr zif
kst: lda gi             ; Sterne
 cmp #LV_FINAL
 beq ks9
 tax
 lda svF,x
 bpl :+
 and #3
 .byte $2c
: lda #0
 sta k3
 lda #<(BMP+320+33*8)
 sta sp1
 lda #>(BMP+320+33*8)
 sta sp1+1
 ldx #0
: stx k2
 lda #'*'
 jsr putch
 lda sp1
 clc
 adc #16
 sta sp1
 bcc :+
 inc sp1+1
: ldx k2
 txa
 asl
 tay
 lda #11
 cpx k3
 bcs :+
 lda #7
: sta $d800+73,y
 inx
 cpx #3
 bne :---
ks9: rts
zif: stx k2
 clc
 adc #16
 jsr putch
 lda sp1
 clc
 adc #8
 sta sp1
 bcc :+
 inc sp1+1
: ldx k2
 rts
textk: lda #<kbuf
 sta sp2
 lda #>kbuf
 sta sp2+1
 jmp textat
; "12-3" in Zeile 1
nummer: ldx #0
 lda kwi
 clc
 adc #1
 cmp #10
 bcc :+
 sbc #10
 pha
 lda #'1'
 sta nbuf
 pla
 inx
: clc
 adc #16
 sta nbuf,x
 inx
 lda #'-'
 sta nbuf,x
 inx
 lda node
 clc
 adc #17
 sta nbuf,x
 inx
 lda #$ff
 sta nbuf,x
 lda #<nbuf
 sta sp2
 lda #>nbuf
 sta sp2+1
 ldx #1
 ldy #1
 jmp textat
; Text Nr. X (25 Byte) ab REU-Adresse A/Y nach kbuf
hole: sta kj+2
 sty kj+3
 cpx #0
 beq :++
: lda kj+2
 clc
 adc #25
 sta kj+2
 bcc *+5
 inc kj+3
 dex
 bne :-
: lda #<kj
 ldy #>kj
 jmp langd
kj: .word kbuf,0
 .byte $f6
 .word 25
; ---- Weltname gross in die Mitte
banner: ldx #79
 lda #0
: sta kmsg,x
 dex
 bpl :-
 ldy #0
: lda kW,y
 cmp #$ff
 beq :+
 sta kmsg+15,y
 iny
 bne :-
: iny
 ldx kwi
 inx
 txa
 cmp #10
 bcc :+
 sbc #10
 pha
 lda #17
 sta kmsg+15,y
 pla
 iny
: clc
 adc #16
 sta kmsg+15,y
 ldx kwi
 cpx #16
 bne :+
 rts
: lda #<LANGWN
 ldy #>LANGWN
 jsr hole
 ldx #0
: lda kbuf,x
 cmp #$ff
 beq :+
 inx
 bne :-
: stx k2
 lda #40
 sec
 sbc k2
 lsr
 tax
 ldy #0
: lda kbuf,y
 cmp #$ff
 beq :+
 sta kmsg+40,x
 inx
 iny
 bne :-
: lda #<kmsg
 sta sp2
 lda #>kmsg
 sta sp2+1
 jmp setmsg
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
woL: .repeat 16,i
 .byte <((i*389) .mod 1024)
 .endrep
woH: .repeat 16,i
 .byte >((i*389) .mod 1024)
 .endrep
evTL: .byte <e0,<e1,<e2,<e3,<e4,<e5,<e6,<e7,<e8
evTH: .byte >e0,>e1,>e2,>e3,>e4,>e5,>e6,>e7,>e8
.include "names.inc"
.include "txt_kart.inc"
.include "kartab.inc"
lamp0: .incbin "../gfx/lampen.bin"
; ---- Variablen
acc: .byte 0
ws: .byte 0
wn: .byte 0
node: .byte 0
nto: .byte 0
gi: .byte 0
kwi: .byte 0
mwx: .word 0
mwf: .byte 0
mwy: .byte 0
cam: .word 0
cmf: .byte 0
ch: .word 0
zx: .word 0
k0x: .word 0
k0y: .byte 0
k1: .byte 0
k2: .byte 0
k3: .byte 0
kf: .byte 0
kk: .byte 0
seg: .byte 0
zu: .byte 0
x0: .word 0
y0: .byte 0
y1: .byte 0
fly: .byte 0
ft: .byte 0
fx0: .word 0
fx1: .byte 0
fy0: .byte 0
fy1: .byte 0
raus: .byte 0
rdir: .byte 0
enterF: .byte 0
zaehl: .byte 0
f1o: .byte 1
nbuf: .res 6,0
kbuf: .res 26,$ff
kmsg: .res 80,0
