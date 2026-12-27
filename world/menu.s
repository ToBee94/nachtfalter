; ============================================================ menu.s - Menue und Code-Eingabe
BXX=7                 ; Fenster in Zellen
BXY=4
BXW=26
BXH=17
.macro MT row,adr
 lda #<(adr)
 ldy #>(adr)
 ldx #row
 jsr mtext
.endmacro
; Fenster leeren: Rahmen, Farben, volles Licht
box: jsr undo
 lda #1
 sta bx
 ldx #BXY
bo1: stx k7
 lda cl320,x
 clc
 adc #<(BXX*8)
 sta pp
 lda ch320,x
 adc #0
 sta pp+1
 ldy #BXW*8-1
 lda #0
: sta (pp),y
 dey
 cpy #255
 bne :-
 ldy #0               ; Seitenlinien
 lda #$c0
: sta (pp),y
 iny
 cpy #8
 bne :-
 ldy #BXW*8-8
 lda #$03
: sta (pp),y
 iny
 cpy #BXW*8
 bne :-
 lda k7
 cmp #BXY
 bne :+
 ldy #0
 jsr bline
: lda k7
 cmp #BXY+BXH-1
 bne :+
 ldy #7
 jsr bline
: ldx k7
 lda #0
 jsr mrowc
 ldy #BXW-1
bo2: lda #$60
 sta (pp),y
 lda #31
 sta (sp3),y
 lda #14
 cpy #0
 beq :+
 cpy #BXW-1
 beq :+
 ldx k7
 cpx #BXY
 beq :+
 cpx #BXY+BXH-1
 beq :+
 lda #15
: sta (sp1),y
 dey
 bpl bo2
 ldx k7
 inx
 cpx #BXY+BXH
 bne bo1
 rts
bline: ldx #BXW
: lda #$ff
 sta (pp),y
 tya
 clc
 adc #8
 tay
 dex
 bne :-
 rts
; Zeiger fuer Zeile X: pp = scr0, sp1 = col0, sp3 = stat (ab Fensterspalte)
mrowc: lda r40l,x
 clc
 adc #BXX
 sta k2
 lda r40h,x
 adc #0
 sta k3
 lda k2
 clc
 adc #<scr0
 sta pp
 lda k3
 adc #>scr0
 sta pp+1
 lda k2
 clc
 adc #<col0
 sta sp1
 lda k3
 adc #>col0
 sta sp1+1
 lda k2
 clc
 adc #<stat
 sta sp3
 lda k3
 adc #>stat
 sta sp3+1
 rts
; Farbe A fuer Fensterzeile X
mcol: sta fcol
 jsr mrowc
 ldy #BXW-2
 lda fcol
: sta (sp1),y
 dey
 bne :-
 rts
; Text A/Y in Zeile X, im Fenster zentriert (erst Zeile leeren)
mtext: sta sp2
 sty sp2+1
 stx k7
 lda cl320,x
 clc
 adc #<(BXX*8+8)
 sta pp
 lda ch320,x
 adc #0
 sta pp+1
 ldy #(BXW-2)*8-1
 lda #0
: sta (pp),y
 dey
 cpy #255
 bne :-
 iny
: lda (sp2),y
 cmp #$ff
 beq :+
 iny
 bne :-
: tya
 lsr
 sta k2
 lda #BXX+BXW/2
 sec
 sbc k2
 tay
 ldx k7
 jmp textat
; ---- Hauptmenue
menu: lda #9
 jsr sfx
 lda #0
 sta msel
 sta mtyp
mn0: jsr box
 MT 5,m0
 MT 7,m1
 MT 9,m2
 MT 11,m3
 MT 13,m4
 jsr mcode
 ldx #5
 lda #7
 jsr mcol
mn1: ldx #3
: stx k6
 txa
 asl
 adc #7
 tax
 lda #12
 ldy k6
 cpy msel
 bne :+
 lda tick
 lsr
 lsr
 and #7
 tay
 lda selC,y
: jsr mcol
 ldx k6
 dex
 bpl :--
 lda #46              ; der Falter sitzt neben der Zeile
 jsr glx
 lda msel
 asl
 asl
 asl
 asl
 adc #107
 jsr gly
 jsr mframe
 jsr edge
 lsr
 bcc :+
 lda msel
 beq :+
 dec msel
 lda #7
 jsr sfx
: lda joyE
 and #2
 beq :+
 lda msel
 cmp #3
 bcs :+
 inc msel
 lda #7
 jsr sfx
: jsr f1key
 bcs mnx
 lda joyE
 and #16
 beq mn1
 lda #3
 jsr sfx
 lda msel
 beq mnx
 cmp #3
 beq mnc
 jsr mdisk
 jmp mn0a
mnc: jsr codein
 jmp mn0
mn0a: jsr mcode
 jmp mn1
mnx: lda #0
 sta bx
 rts
selC: .byte 1,1,7,7,10,7,7,1
edge: lda joyO
 eor #$ff
 and joy
 sta joyE
 rts
; Falter gleitet zu A (x) bzw. A (y)
glx: ldx #0
 beq :+
gly: ldx #my-mx
: sec
 sbc mx,x
 beq :++
 ror                  ; vorzeichenrichtig ueber den Uebertrag halbieren
 eor #$80
 cmp #$80
 ror
 bne :+
 lda #1
: clc
 adc mx,x
 sta mx,x
: rts
; Zeilen 15 und 17: der aktuelle Code in breiter Schrift
mcode: MT 15,e0
 MT 17,e0
 jsr c3_enc
 lda #9
 sta cn
 lda #15
 sta wrow
; cn Zeichen aus cdS ab Zeile wrow, 12 je Zeile, Dreiergruppen farbig getrennt
wcode: ldx wrow
 jsr wcf
 ldx wrow
 inx
 inx
 jsr wcf
 ldx #0
: cpx cn
 beq :++
 stx k7
 ldy wrow
 txa
 cmp #12
 bcc :+
 sbc #12
 iny
 iny
: sty wrw
 asl
 adc #BXX+1
 tay
 lda cdS,x
 ldx wrw
 jsr wide
 ldx k7
 inx
 bne :--
: rts
wcf: jsr mrowc
 ldy #24
: lda #3
 cpy #9
 bcc :+
 cpy #17
 bcs :+
 lda #1
: sta (sp1),y
 dey
 bne :--
 rts
wrw: .byte 0
; breites Zeichen A (0-31) in Zeile X, Spalte Y
wide: sta k2
 asl
 asl
 asl
 sec
 sbc k2
 sta k4               ; *7 (hoechstens 217)
 tya
 asl
 asl
 asl
 sta pp
 lda #0
 rol
 sta pp+1
 lda pp
 clc
 adc cl320,x
 sta pp
 lda pp+1
 adc ch320,x
 sta pp+1
 ldy #0
: ldx k4
 lda wfont,x
 inc k4
 pha
 lsr
 lsr
 lsr
 lsr
 tax
 lda dbl,x
 sta (pp),y
 pla
 and #15
 tax
 tya
 ora #8
 tay
 lda dbl,x
 sta (pp),y
 tya
 and #7
 tay
 iny
 cpy #7
 bne :-
 rts
dbl: .byte $00,$03,$0c,$0f,$30,$33,$3c,$3f,$c0,$c3,$cc,$cf,$f0,$f3,$fc,$ff
wrow: .byte 0
m0: .byte "NACHTFALTER",$ff
; ---- Diskette: msel 1 sichern, 2 laden
mdisk: lda msel
 cmp #2
 bne :+
 MT 19,d1
 jmp :++
: MT 19,d0
: ldx #19
 lda #7
 jsr mcol
 jsr mframe
 jsr mframe
 jsr sv_store
 lda msel
 sec
 sbc #1
 jsr dk_go
 bcs mdE
 lda msel
 cmp #2
 bne mdS
 ldx #SVN-1           ; geladenen Stand pruefen
: lda svb,x
 sta svT,x
 lda dkbuf,x
 sta svb,x
 dex
 bpl :-
 jsr altneu
 jsr sv_chk
 bcs md4
 jsr mback
 lda #4
 sta dkerr
 bne mdE
md4: lda svT+SVN-4       ; Sprache bleibt, besseren Rekord behalten
 sta svOpt
 lda svT+SVN-7
 cmp svHi
 lda svT+SVN-6
 sbc svHi+1
 lda svT+SVN-5
 sbc svHi+2
 bcc :+
 ldx #2
md5: lda svT+SVN-7,x
 sta svHi,x
 dex
 bpl md5
: jsr sv_store
 MT 19,d3
 jsr mdG
 jmp neustart
mdS: MT 19,d2
mdG: ldx #19
 lda #13
 jmp mcol
mdE: lda dkerr
 cmp #2
 bne :+++
 ldx #0               ; Text der Floppy selbst, z.B. 26, WRITE PROTECT ON
: lda dkst,x
 beq :+
 sec
 sbc #32
 and #63
 sta dkst,x
 inx
 cpx #22
 bne :-
: lda #$ff
 sta dkst,x
 MT 19,dkst
 jmp mdR
: cmp #1
 bne :+
 MT 19,d4
 jmp mdR
: cmp #3
 bne :+
 MT 19,d5
 jmp mdR
: MT 19,d6
mdR: lda #4
 jsr sfx
 ldx #19
 lda #10
 jmp mcol
neustart: ldx #50        ; Meldung kurz zeigen, dann die Karte mit dem neuen Stand aufbauen
: txa
 pha
 jsr mframe
 pla
 tax
 dex
 bne :-
 jsr dunkel
 ldx msp
 txs
 rts
; Stand bis 1.4 (NFU1: 21 Level, 32 Byte) in svb umwandeln
altneu: ldx #29
 ldy #25             ; Rekord ab hier, Level davor
 lda svb+3
 and #31
 cmp #17             ; NFU1
 beq :+
 ldx #49
 ldy #45
 cmp #18             ; NFU2
 bne anx
: sty anH
 jsr sv_sumx
 ldx anH
 cmp svb+5,x
 bne anx
 tya
 cmp svb+6,x
 bne anx
 ldy #0              ; Rekord
: lda dkbuf,x
 sta anR,y
 inx
 iny
 cpy #3
 bne :-
 lda dkbuf+1,x       ; Knoten (dahinter lag die Sprache)
 sta anR+3
 ldx anH             ; alles ab dem alten Endkampf leeren: 20 bzw. 40 Level bleiben
 dex
 lda #0
: sta svb,x
 inx
 cpx #SVN-2
 bne :-
 ldx #2
: lda anR,x
 sta svHi,x
 dex
 bpl :-
 ldx anH
 dex
 dex
 dex
 dex
 dex
 stx anH             ; 20 oder 40
 lda anR+3
 cmp anH
 bcc :+
 lda anH
: sta svNode
 lda svm+3
 sta svb+3
 jsr sv_sum
 sta svC
 sty svC+1
anx: rts
anH: .byte 0
anR: .byte 0,0,0,0
mback: ldx #SVN-1
: lda svT,x
 sta svb,x
 dex
 bpl :-
 rts
svT: .res SVN,0
; ---- Code eingeben: 4 x 8 Zeichen, darunter LOESCHEN / ZURUECK
codein: jsr box
 MT 5,c0
 MT 19,c1
 ldx #5
 lda #7
 jsr mcol
 ldx #9
 lda #1
 jsr mcol
 ldx #0
 stx cn
 stx cc
 stx cr
: stx k5              ; Zeichenfeld
 txa
 and #7
 asl
 adc #BXX+5
 tay
 txa
 lsr
 lsr
 lsr
 asl
 adc #11
 sta k6
 txa
 ldx k6
 jsr wide
 ldx k5
 inx
 cpx #32
 bne :-
ci0: MT 7,cdots       ; Eingabezeilen: Punkte, darueber die Zeichen
 MT 9,cdots
 lda #7
 sta wrow
 jsr wcode
ci1: ldx #3            ; Farben: Zeichen unter dem Falter leuchtet
: stx k6
 txa
 asl
 adc #11
 tax
 lda #14
 jsr mcol
 ldx k6
 dex
 bpl :-
 lda cr
 cmp #4
 bne ci2
 lda #14
 ldx #19
 jsr mcol
 ldy #1
 ldx #12
 lda cc
 cmp #4
 bcc :+
 ldy #13
: lda #1
: sta (sp1),y
 iny
 dex
 bne :-
                       ; Falterplatz unten
 ldy #208
 lda cc
 cmp #4
 lda #40
 bcc :+
 lda #96
: jmp ci3
ci2: ldx #19
 lda #12
 jsr mcol
 lda cr
 asl
 adc #11
 tax
 jsr mrowc
 lda cc
 asl
 adc #5
 tay
 lda tick
 and #4
 beq :+
 lda #6
: ora #1
 sta (sp1),y
 iny
 sta (sp1),y
 lda cr
 asl
 asl
 asl
 asl
 adc #147
 tay
 lda #46
ci3: sty k7
 jsr glx
 lda k7
 jsr gly
 jsr mframe
 jsr edge
 lsr
 bcc :+
 lda cr
 beq :+
 dec cr
: lda joyE
 and #2
 beq :+
 lda cr
 cmp #4
 bcs :+
 inc cr
: lda joyE
 and #4
 beq :++
 lda cr
 cmp #4
 bne :+
 lda #4
 sta cc
: dec cc
 lda cc
 and #7
 sta cc
: lda joyE
 and #8
 beq :++
 lda cr
 cmp #4
 bne :+
 lda #3
 sta cc
: inc cc
 lda cc
 and #7
 sta cc
: lda joyE
 and #15
 beq :+
 lda #7
 jsr sfx
: jsr f1key
 bcs cix
 lda joyE
 and #16
 bne :+
 jmp ci1
: lda cr
 cmp #4
 bne cip
 lda cc
 cmp #4
 bcs cix
 lda cn                ; letztes Zeichen loeschen
 beq :+
 dec cn
: lda #7
 jsr sfx
 jmp ci0
cix: rts
cip: asl
 asl
 asl
 adc cc
 ldx cn
 cpx #24
 bcs :+
 sta cdS,x
 inc cn
: lda #1
 jsr sfx
 lda cn
 cmp #4
 bcs :+
cinx: jmp ci0
: cmp #9               ; heutige Codes: 9 Zeichen
 bne :+
 jsr c3_dec
 bcs ciok
 lda cn
: cmp #12              ; Codes bis Version 1.4 haben immer 12 Zeichen
 bne :+
 jsr cd_dec
 bcs ciok
: jsr cdhead
 bcs cialt            ; kein neuer Code: weiter bis 12
 lda cn
 cmp cdL
 bcc cinx
 jsr cd_dec2
 bcs ciok
 lda cn               ; koennte noch ein alter werden
 cmp #12
 bcc cinx
 bcs cifal
cialt: lda cn
 cmp #12
 bcc cinx
cifal: MT 7,e0
 MT 9,c2
 lda #10
 bne ci9
ciok: ldx #0             ; auf den ersten offenen Knoten
: lda svF,x
 bpl :+
 inx
 cpx #LV_FINAL
 bne :-
: stx svNode
 jsr sv_store
 lda #5
 jsr sfx
 MT 7,e0
 MT 9,c3
 ldx #9
 lda #13
 jsr mcol
 jmp neustart
ci9: ldx #9
 jsr mcol
 ldx #70
: txa
 pha
 jsr mframe
 pla
 tax
 dex
 bne :-
 rts
cdots: .byte ". . . . . . . . . . . . ",$ff
msel: .byte 0
joyE: .byte 0
bx: .byte 0
mtyp: .byte 0
tSc: .byte 0
cn: .byte 0
cc: .byte 0
cr: .byte 0
