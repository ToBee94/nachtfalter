; ============================================================ Ablauf des Kampfes
; A = Vorzeichenwert / 8
asr3m: cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 rts
; z0 = Ziel, X = Zustandsversatz: um 1 annaehern (mit Vorzeichen)
appr: lda z0
 sec
 sbc BS,x
 beq ap9
 bmi :+
 inc BS,x
 rts
: dec BS,x
ap9: rts
logic: inc bT
 bne :+
 inc bTh
: lda bHi
 beq :+
 dec bHi
: lda bEn
 bne :+
 jmp coll
: ; Phase aus der Energie
 lda #0
 ldx bEn
 cpx #192
 bcs :+
 lda #1
 cpx #128
 bcs :+
 lda #2
 cpx #64
 bcs :+
 lda #3
: cmp bPh
 beq :+
 sta bPh
 lda #100
 sta bTr
 lda #0
 sta bLa
 sta bAt
 sta bSo
 lda #12
 jsr sfx
: ; Bewegung
 ldx bPh
 lda bMx
 clc
 adc spx,x
 sta bMx
 lda bT
 and #1
 beq :+
 lda bMy
 clc
 adc spy,x
 sta bMy
: ldy bMx
 lda sinT,y
 jsr asr3m
 cmp #$80
 ror
 clc
 adc #103
 sta bEx
 ldy bMy
 lda sinT,y
 jsr asr3m
 clc
 adc #46
 sta bEy
 ; Drehung, Ringe, Verdrillung, Tentakel
 lda bRo
 clc
 adc rol_,x
 sta bRo
 lda bRoh
 adc roh_,x
 sta bRoh
 lda bBe
 clc
 adc bes,x
 sta bBe
 lda bRi
 clc
 adc ris,x
 sta bRi
 lda bT
 and #15
 bne :+
 lda twz,x
 sta z0
 ldx #bTw-BS
 jsr appr
: lda bT
 and #7
 bne :+
 ldx bPh
 lda dkz,x
 sta z0
 ldx #bDk-BS
 jsr appr
: ; Lid
 lda bTr
 beq :+
 dec bTr
 lda #0
 beq lo2
: lda bLa
 bne lo1
 lda bAt
 cmp #60
 lda #0
 bcc lo2             ; kurze Ruhe
lo1: lda bT           ; ab und zu blinzeln
 cmp #6
 lda #2
 bcc lo2
 ldx bPh
 lda opz,x
lo2: sta z0
 ldx #bOp-BS
 jsr appr
 ldx #bOp-BS
 jsr appr
 ; Blick folgt dem Falter
 lda oX
 sec
 sbc #6
 sec
 sbc bEx
 jsr asr3m
 cmp #<-13
 bcs :+
 cmp #13
 bcc :+
 lda #<-13
: sta z0
 lda bT
 and #1
 bne :+
 ldx #bIx-BS
 jsr appr
 lda oY
 sec
 sbc #56
 lsr
 sec
 sbc bEy
 jsr asr3m
 sta z0
 ldx #bIy-BS
 jsr appr
 lda #4               ; Pupille: weit im Dunkeln, eng beim Zielen
 ldx bPh
 cpx #2
 bcc *+4
 lda #7
 ldx bLa
 beq *+4
 lda #2
 sta z0
 lda bT
 and #7
 bne :+
 ldx #bPu-BS
 jsr appr
: ; Tentakelspitzen wachsen nach
 lda bT
 and #7
 bne lo5
 ldx #NT-1
lo4: lda bTp,x
 bpl :+
 inc bTp,x
 bne :+
 lda #5
 sta bTp,x
: dex
 bpl lo4
lo5: lda bTr
 bne lo9
 lda bPh
 cmp #3
 beq att3
 inc bAt
 cmp #1
 bcs :+
 jmp att0
: bne :+
 jmp att1
: jmp att2
lo9: rts
spx: .byte 1,2,1,1
spy=spx
rol_: .byte $80,$40,$c0,$60
roh_: .byte 0,1,1,0
bes: .byte 1,2,1,1
ris: .byte 1,2,5,1
twz: .byte 6,12,20,2
dkz: .byte 0,2,0,9
opz: .byte 27,24,30,26
; ---- Phase 4: Finsternis und Laser
att3: lda bLa
 bne at31
 inc bAt
 lda bAt
 cmp #60
 bcc lo9
 and #31
 bne :+
 jsr aim1
: lda bAt
 cmp #150
 bcc lo9
 lda #1               ; Laser laden: Zeile gegenueber dem Falter
 sta bLa
 ldx #1
 ldy #60
 lda oY
 cmp #140
 bcc :+
 ldx #$ff
 ldy #170
: stx bLd
 sty bLy
 lda #5
 jmp sfx
at31: inc bLa
 cmp #48
 bne :+
 lda #10
 jsr sfx
: lda bLa
 cmp #48
 bcc lo9
 lda bLy
 clc
 adc bLd
 sta bLy
 lda bLa
 and #31
 bne :+
 jsr aim1
: lda bLa
 cmp #166
 bcs *+5
 jmp lo9
 lda #0
 sta bLa
 sta bAt
 rts
; ---- Phase 1: gezielte Faecher
att0: lda bAt
 cmp #60
 bcs *+5
 jmp lo9
 and #63
 beq *+5
 jmp lo9
 jsr eyepos
 bcc :+
 jsr dir16
 pha
 jsr efire
 pla
 pha
 clc
 adc #1
 jsr efire
 pla
 sec
 sbc #1
 jsr efire
: rts
; ---- Phase 2: Spirale aus dem Auge, Spitzen schiessen
att1: lda bAt
 cmp #60
 bcc at19
 and #15
 bne :+
 jsr eyepos
 bcc :+
 lda bDi
 clc
 adc #3
 and #15
 sta bDi
 cmp #4
 bcc :+
 cmp #13
 bcs :+
 jsr efire
: lda bAt
 and #63
 cmp #40
 bne at19
 jsr random           ; lebende Spitze
 and #7
 cmp #NT
 bcs at19
 tax
 lda bTp,x
 bmi at19
 lda tnx+1,x          ; letztes Glied
 cpx #NT-1
 bne :+
 lda #NT*NS
: tax
 lda sgx-1,x
 clc
 adc #6
 sta t0
 lda sgy-1,x
 clc
 adc #40
 bcs at19
 sta t1
 jsr dir16
 jsr efire
at19: rts
; ---- Phase 3: der Sog
att2: lda bAt
 cmp #60
 bcs :+
 lda #0
 sta bSo
 rts
: lda #1
 sta bSo
 lda oT
 beq at19
 lda bT               ; 2 von 3 Bildern ziehen, Steuerung bleibt staerker
 and #3
 beq :+
 lda oX
 cmp #120
 bcs :+
 inc oX
: lda bT
 and #3
 bne :++
 lda bEy
 asl
 adc #56
 cmp oY
 beq :++
 bcc :+
 inc oY
 bne :++
: dec oY
: lda bAt
 and #63
 cmp #32
 bne at19
 jsr eyepos
 bcc at19
 lda #6
: pha
 jsr efire
 pla
 clc
 adc #1
 cmp #11
 bne :-
 rts
aim1: jsr eyepos
 bcc at19
 jsr dir16
 jmp efire
; Augenmitte als Objektkoordinate -> t0,t1; C=0 wenn zu oder kein Falter
eyepos: lda oT
 beq :+
 lda bOp
 cmp #14
 bcc :++
 lda bEx
 clc
 adc bIx
 clc
 adc #6
 sta t0
 lda bEy
 clc
 adc bIy
 asl
 adc #56
 sta t1
 sec
 rts
: clc
: rts
; ---- Zusammenbruch: 250 Bilder
coll: lda bCo
 cmp #250
 bcc :+
 lda #1
 sta bFin
 rts
: inc bCo
 lda #0
 sta bLa
 sta bSo
 sta bTr
 lda bCo
 cmp #1
 bne :+
 lda #12
 jsr sfx
: lda bCo              ; immer schnellerer Strudel
 lsr
 lsr
 lsr
 clc
 adc bRoh
 sta bRoh
 lda bRi
 clc
 adc #9
 sta bRi
 lda bBe
 clc
 adc #5
 sta bBe
 lda bT
 and #7
 bne :+
 lda bTw
 cmp #40
 bcs :+
 inc bTw
: lda bCo
 cmp #30
 bcc co3
 cmp #120
 bcs co4
 ; Koerper schmilzt, das Auge starrt weit aufgerissen
 and #1
 bne :+
 lda bSh
 cmp #26
 bcs :+
 inc bSh
: lda #32
 sta z0
 ldx #bOp-BS
 jsr appr
 lda bT
 and #3
 bne co3
 lda #0
 sta z0
 ldx #bPu-BS
 jsr appr
co3: lda bCo           ; Funken am Rand
 and #7
 beq *+5
 jmp co9b
 jsr random
 and #63
 clc
 adc #72
 sta px
 jsr random
 and #127
 clc
 adc #36
 sta py
 lda #11
 jsr sfx
 lda #14
 jmp spray
co4: cmp #150
 bcs co5
 inc bSh               ; Auge faellt in sich zusammen
 lda #0
 sta z0
 ldx #bOp-BS
 jsr appr
 ldx #bOp-BS
 jsr appr
 lda bDk
 cmp #14
 bcs co9b
 inc bDk
 rts
co5: bne :+
 lda #0
 sta bOp
 lda #60
 sta bSh
 lda bEx
 sta px
 lda bEy
 asl
 adc #16
 sta py
 lda #5
 jsr sfx
 lda #120
 jmp spray
: lda bBl              ; Lichtring laeuft nach aussen
 clc
 adc #1
 cmp #96
 bcs :+
 sta bBl
: lda bCo
 cmp #190
 bcc co9b
 and #3
 bne co9b
 lda bDk               ; danach Stille
 cmp #30
 bcs co9b
 inc bDk
co9b: rts
; ============================================================ Treffer: X = Schuss
hit: lda bEn
 bne :+
 clc
 rts
: lda oX,x
 sec
 sbc #6
 sta z0
 lda oY,x
 sec
 sbc #40
 sta z1
 stx z9
 ldy #NT-1             ; Spitzen
hi_1: lda bTp,y
 bmi hi_2
 tya
 tax
 lda tnx,x
 tax
 lda sgx+NS-1,x
 sec
 sbc z0
 clc
 adc #6
 cmp #12
 bcs hi_2
 lda sgy+NS-1,x
 sec
 sbc z1
 clc
 adc #10
 cmp #21
 bcs hi_2
 tya
 tax
 dec bTp,x
 bne :+
 lda #$88              ; abgeschlagen, waechst nach
 sta bTp,x
 lda z0
 sta px
 lda z1
 sta py
 lda #24
 jsr spray
 lda #2
 jsr sfx
: ldx z9
 sec
 rts
hi_2: dey
 bpl hi_1
 ldx z9
 lda bOp
 cmp #10
 bcc hi_3
 lda bEx               ; Iris?
 clc
 adc bIx
 sec
 sbc z0
 clc
 adc #9
 cmp #19
 bcs hi_3
 lda bEy
 clc
 adc bIy
 asl
 adc #16
 sec
 sbc z1
 clc
 adc #20
 cmp #41
 bcs hi_3
 dec bEn
 beq :+
 lda #3
 sta bHi
 lda #1
 jsr sfx
 ldx z9
 sec
 rts
: lda #0
 sta bCo
 ldx z9
 sec
 rts
hi_3: lda z0           ; der Koerper verschluckt den Rest
 cmp bEx
 bcc :+
 lda bSh
 cmp #10
 rts
: clc
 rts
; ============================================================ Beruehrung
touch: lda bEn
 beq to0
 lda oX
 sec
 sbc #6
 sta z0
 lda oY
 sec
 sbc #40
 sta z1
 sec
 sbc #16
 lsr
 tay
 cpy #92
 bcs to2
 lda bl,y
 cmp #255
 beq to2
 lda z0
 adc #1
 cmp bl,y
 bcc to2
 sbc #3
 cmp br,y
 bcs to2
rts1: sec
 rts
to0: clc
 rts
to2: lda bLa
 cmp #48
 bcc to3
 lda z1
 sec
 sbc bLy
 clc
 adc #9
 cmp #18
 bcc rts1
to3: ldx #NT-1
to4: stx z8
 jsr tlen
 sta z9
 beq to6
 lda tnx,x
 tay
to5: lda sgx,y
 sec
 sbc z0
 clc
 adc #5
 cmp #10
 bcs :+
 lda sgy,y
 sec
 sbc z1
 clc
 adc #8
 cmp #17
 bcc rts1
: iny
 dec z9
 bne to5
to6: ldx z8
 dex
 bpl to4
 clc
 rts
; ============================================================ Aufbau (wird spaeter von Puffern ueberschrieben)
.segment "INIT"
init: ldx #63
 lda #0
: sta BS,x
 dex
 bpl :-
 lda #255
 sta bEn
 lda #103
 sta bEx
 lda #46
 sta bEy
 lda #4
 sta bPu
 lda #6
 sta bTw
 lda #90
 sta bTr
 lda #20
 sta bDk
 lda #5
 ldx #NT-1
: sta bTp,x
 dex
 bpl :-
 ldx #183
: lda #0
 sta L21+67,x
 lda #$14
 sta L16+67,x
 dex
 cpx #255
 bne :-
 ldx #0
: lda #$64
 sta $4050,x
 sta $4150,x
 sta $4250,x
 sta $42e8,x
 lda #7
 sta $d850,x
 sta $d950,x
 sta $da50,x
 sta $dae8,x
 inx
 bne :-
 ; --- Winkelviertel 56x32
 lda #<ANGQ
 sta d0
 lda #>ANGQ
 sta d0+1
 lda #0
 sta z0
iq1: ldy #0
iq2: ldx z0
 lda LG,x
 clc
 adc #128
 sta z1
 lda #0
 adc #0
 sta z2
 tya
 tax
 lda z1
 sec
 sbc LG,x
 tax
 lda z2
 sbc #0
 beq iq4
 bmi iq3
 lda #63
 bne iq5
iq3: lda #0
 beq iq5
iq4: lda T1,x
iq5: sta (d0),y
 iny
 cpy #56
 bne iq2
 tya
 clc
 adc d0
 sta d0
 bcc :+
 inc d0+1
: inc z0
 lda z0
 cmp #27
 bne iq1
 ; --- Wirbelkarte 80x92: Zone (oben) und Phase (unten)
 lda #<MAPB
 sta d0
 lda #>MAPB
 sta d0+1
 lda #0
 sta z0                ; Zeilenpaar
im1: lda #0
 sta z1                ; Spalte 0-79
 lda d0
 sta v0
 lda d0+1
 sta v0+1
im2: lda #0
 sta z6
 lda z1
 sec
 sbc #51
 bcs :+
 eor #$ff
 adc #1
 inc z6
: asl
 ora #1
 tay                   ; X
 lda z0
 sec
 sbc #46
 bcs :+
 eor #$ff
 adc #1
 inc z6
 inc z6
: ora #1
 tax
 lda LG,x
 sta z7
 sec
 sbc LG,y
 bcs :+
 cmp #128
 bcs imok
 lda #128              ; sehr flach
 bne imok
: cmp #128
 bcc imok
 lda #127
imok: eor #$80
 tax
 lda T2,x
 clc
 adc LG,y
 bcc :+
 lda #255
: cmp z7                ; fast senkrecht: r = dy
 bcs :+
 lda z7
: sta z2               ; log r
 lda T1,x              ; Winkel ins richtige Viertel
 ldy z6
 beq im5
 dey
 beq im3
 dey
 beq im4
 clc                   ; links oben
 adc #128
 jmp im5
im3: eor #$7f          ; links unten
 jmp im5
im4: eor #$ff          ; rechts oben
im5: sta z3
 asl
 clc
 adc z3                ; 3 Arme
 sta z3
 lda z0                ; Rastermatrix
 and #3
 asl
 asl
 sta z4
 lda z1
 and #3
 ora z4
 tax
 lda BAY,x
 clc
 adc z3
 lsr
 lsr
 lsr
 lsr
 sta z3
 txa
 eor #5
 tax
 lda BAY,x
 ldx z2
 clc
 adc ZN,x
 bcc :+
 lda #$f0
: and #$f0
 ora z3
 pha
 lda z1                ; Ziel: Zelle*8 + (Paar&3)*2 + (Spalte&1)
 and #1
 sta z5
 lda z0
 and #3
 asl
 ora z5
 tay
 pla
 sta (v0),y
 lda z1
 and #1
 beq :+
 lda v0
 clc
 adc #8
 sta v0
 bcc :+
 inc v0+1
: inc z1
 lda z1
 cmp #80
 beq :+
 jmp im2
: inc z0
 lda z0
 and #3
 bne :+
 lda d0
 clc
 adc #<320
 sta d0
 lda d0+1
 adc #>320
 sta d0+1
: lda z0
 cmp #48
 beq :+
 jmp im1
: rts
