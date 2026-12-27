; ============================================================ disk.s - NFSAVE auf Diskette (Teil des Moduls, muss unter $A000 liegen)
; dk_go: A=0 sichern (svb -> Datei), A=1 laden (Datei -> svb, ungeprueft in dkbuf). C=0 gut; sonst dkerr (1 kein Laufwerk,
; 2 Fehlerkanal, 3 Zeit abgelaufen/RESTORE, 4 Daten falsch), dkst = Text des Fehlerkanals bis 0
; Ablauf: Seiten 0-3 des Spiels ins REU, Seiten vom Start holen, 1 MHz, $01=$36, KERNAL, dann alles zurueck.
dk_go: sta dkop
 sei
 lda #0
 sta $d01a
 sta $d015
 lda #$7f
 sta $dc0d
 sta $dd0d
 lda $dc0d
 lda $dd0d
 lda #$ff
 sta $d019
 tsx
 stx dksp
 DKSWIN              ; Seiten tauschen
 ldx #$ff
 txs
 lda #$2f
 sta 0
 lda #$36
 sta 1
 lda #0
 sta $d031
 sta $d030
 sta $9d
 sta $90
 jsr $ff8a          ; Standardvektoren
 lda #<dknmi
 sta $0318
 lda #>dknmi
 sta $0319
 lda #$ff           ; Wachhund: CIA2 A+B = 25 s -> NMI
 sta $dd04
 sta $dd05
 lda #$7d
 sta $dd06
 lda #1
 sta $dd07
 lda #$11
 sta $dd0e
 lda #$51
 sta $dd0f
 lda #$82
 sta $dd0d
 lda #0
 sta dkst
 sta dkerr
 jsr $ffe7          ; CLALL
 ldx $ba            ; Laufwerk, von dem geladen wurde
 cpx #8
 bcc :+
 cpx #12
 bcc :++
: ldx #8
: stx dkdev
 lda #0
 jsr $ffbd
 lda #15
 tay
 ldx dkdev
 jsr $ffba
 jsr $ffc0          ; OPEN 15,dev,15
 bcc :+
 jmp dkno
: ldx #<cI
 ldy #>cI
 jsr dkcmd
 jsr dkstat         ; nach I0: Diskette da?
 cmp #20
 bcc :+
 jmp dkfail
: lda dkop
 bne dkload
; ---- sichern: NFNEW schreiben, zuruecklesen, erst dann NFSAVE ersetzen
 ldx #<cSN
 ldy #>cSN
 jsr dkcmd
 jsr dkstat
 lda #nWe-nW
 ldx #<nW
 ldy #>nW
 jsr dkopen
 ldx #2
 jsr $ffc9
 bcs dkno1
 ldy #0
: lda svb,y
 jsr $ffd2
 lda $90
 bne dkwf
 iny
 cpy #SVN
 bne :-
dkwf: jsr $ffcc
 lda #2
 jsr $ffc3
 jsr dkstat
 cmp #20
 bcs dkfail
 lda #nN2e-nN2
 ldx #<nN2
 ldy #>nN2
 jsr dkread
 cmp #20
 bcs dkfail
 ldx #SVN-1
: lda dkbuf,x
 cmp svb,x
 bne dkbad
 dex
 bpl :-
 ldx #<cSS
 ldy #>cSS
 jsr dkcmd
 jsr dkstat
 cmp #20
 bcs dkfail
 ldx #<cR
 ldy #>cR
 jsr dkcmd
 jsr dkstat
 cmp #20
 bcs dkfail
 jmp dkend
dkno1: jmp dkno
; ---- laden: NFSAVE, sonst NFNEW (Abbruch zwischen Loeschen und Umbenennen)
dkload: lda #nR2-nR
 ldx #<nR
 ldy #>nR
 jsr dkread
 cmp #62
 bne :+
 lda #nN2e-nN2
 ldx #<nN2
 ldy #>nN2
 jsr dkread
: cmp #20
 bcs dkfail
 lda dkn
 cmp #SVN
 beq dkend
 cmp #32            ; Stand bis Version 1.4
 beq dkend
 cmp #52            ; Version 1.5
 beq dkend
dkbad: lda #4
 .byte $2c
dkfail: lda #2
 .byte $2c
dkno: lda #1
 sta dkerr
dkend: jsr $ffcc
 lda #2
 jsr $ffc3
 lda #15
 jsr $ffc3
 jsr $ffcc
dkout: sei
 lda #$7f
 sta $dd0d
 lda #0
 sta $dd0e
 sta $dd0f
 lda $dd0d
 lda #$35
 sta 1
 DKSWOUT             ; Seiten des Spiels zurueck
 ldx dksp
 txs
 DKRESUME            ; Turbo, Raster-IRQ
 lda dkerr
 cmp #1
 rts
dknmi: lda #$7f      ; Wachhund oder RESTORE: alles stehen lassen, Bus freigeben
 sta $dd0d
 lda $dd0d
 lda $dd00
 and #$07
 sta $dd00
 ldx #$ff
 txs
 lda #3
 sta dkerr
 jmp dkout
; Befehl X/Y (bis 0) an Kanal 15
dkcmd: stx $fb
 sty $fc
 ldx #15
 jsr $ffc9
 bcs dkab
 ldy #0
: lda ($fb),y
 beq :+
 jsr $ffd2
 iny
 bne :-
: jsr $ffcc
 lda $90
 bmi dkab
 rts
dkab: ldx #$ff         ; kein Geraet: ganz heraus
 txs
 jmp dkno
; Fehlerkanal nach dkst, A = Nummer
dkstat: lda #0
 sta $90
 ldx #15
 jsr $ffc6
 bcs dkab
 ldx #0
 stx dkn
: jsr $ffcf
 ldx dkn
 cmp #13
 beq :+
 sta dkst,x
 inc dkn
 cpx #30
 bcs :+
 lda $90
 beq :-
: ldx dkn
 lda #0
 sta dkst,x
 jsr $ffcc
 lda $90
 bmi dkab
 lda dkn
 cmp #2
 bcc dkab
 lda dkst
 and #15
 sta $fb
 asl
 asl
 adc $fb
 asl
 sta $fb
 lda dkst+1
 and #15
 clc
 adc $fb
 rts
; Datei 2 oeffnen: A Laenge, X/Y Name
dkopen: jsr $ffbd
 lda #2
 tay
 ldx dkdev
 jsr $ffba
 jsr $ffc0
 bcs dkab
 rts
; Datei lesen (hoechstens SVN Byte) -> dkbuf, dkn; A = Fehlernummer
dkread: jsr dkopen
 jsr dkstat
 cmp #20
 bcs dkrx
 ldx #2
 jsr $ffc6
 bcs dkab
 lda #0
 sta $90
 sta dkn
: jsr $ffcf
 ldx dkn
 sta dkbuf,x
 inc dkn
 lda $90
 bne :+
 cpx #SVN-1
 bne :-
: jsr $ffcc
 lda #2
 jsr $ffc3
 jmp dkstat2
dkrx: pha
 jsr $ffcc
 lda #2
 jsr $ffc3
 pla
 rts
dkstat2: lda dkn     ; Zahl der Bytes behalten
 pha
 jsr dkstat
 tax
 pla
 sta dkn
 txa
 rts
cI: .byte "I0",0
cSN: .byte "S0:NFNEW",0
cSS: .byte "S0:NFSAVE",0
cR: .byte "R0:NFSAVE=NFNEW",0
nW: .byte "0:NFNEW,P,W"
nWe:
nR: .byte "0:NFSAVE,P,R"
nR2:
nN2: .byte "0:NFNEW,P,R"
nN2e:
dkop: .byte 0
dksp: .byte 0
dkerr: .byte 0
dkdev: .byte 8
dkn: .byte 0
dkst: .res 40,0
dkbuf: .res SVN,0
