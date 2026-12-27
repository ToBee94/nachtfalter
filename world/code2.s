; ============================================================ code2.s - heutiger Code (9 Zeichen, ganz unten) und der von 1.5 (8 bis 24 Zeichen)
; Bits: 14 Pruefsumme, 6 geschaffte Level n (0-41), 20 Rekord (binaer), je geschafftem Level 2 Bit Sterne; 5 Bit je Zeichen.
; Alles hinter der Pruefsumme ist mit einem Strom aus ihr verwuerfelt.
cdV: .res 3,0          ; Rekord binaer
cdW: .res 3,0
cdM: .byte 0           ; n
cdL: .byte 0           ; Laenge des Codes
cdP: .byte 0           ; Zeichen
cdB: .byte 0           ; Bit im Zeichen
cdR: .byte 0           ; 0 = nur pruefen, 1 = ausgeben
cdC: .res 2,0
cdT2: .byte 0
bitm: .byte 1,2,4,8,16,32,64,128
; ein Bit (C) in die Pruefsumme k0/k1
cdst: lda #0
 ror
 eor k1
 sta cdT2
 asl k0
 rol k1
 lda cdT2
 bpl :+
 lda k0
 eor #$21
 sta k0
 lda k1
 eor #$10
 sta k1
: rts
; Schluesselstrom: naechstes Bit in C
cdks: clc
 jsr cdst
 lda k1
 asl
 rts
cdseed: lda cdC
 sta k0
 lda cdC+1
 ora #$40
 sta k1
 rts
; Bit C an den Code haengen
cdout: ldx cdP
 ldy cdB
 lda #0
 bcc :+
 lda bitm,y
: ora cdS,x
 sta cdS,x
cdadv: inc cdB
 lda cdB
 cmp #5
 bne :+
 lda #0
 sta cdB
 inc cdP
: rts
; Nutzbit C: pruefen oder verwuerfelt ausgeben
cdbit: lda cdR
 bne :+
 jmp cdst
: lda #0
 rol
 pha
 jsr cdks
 pla
 bcc :+
 eor #1
: lsr
 jmp cdout
cdpay: ldx #5            ; n
 stx k2
 lda cdM
 sta k3
: lsr k3
 jsr cdbit
 dec k2
 bpl :-
 jsr cdhi
 lda #0
 sta k2
: lda k2
 cmp cdM
 bcs :+
 cmp #40
 bcs :+
 tax
 lda svF,x
 sta k3
 lsr k3
 jsr cdbit
 lsr k3
 jsr cdbit
 inc k2
 bne :-
: rts
cd_enc: ldx #0           ; n = lueckenlos geschafft
: lda svF,x
 bpl :+
 inx
 cpx #41
 bne :-
: stx cdM
 jsr cdbin
 ldx #23
 lda #0
: sta cdS,x
 dex
 bpl :-
 sta cdP
 sta cdB
 sta cdR
 lda #$ff
 sta k0
 sta k1
 jsr cdpay
 lda k0
 sta cdC
 lda k1
 and #$3f
 sta cdC+1
 lda cdC
 sta k3
 lda cdC+1
 sta k4
 lda #14
 sta k2
: lsr k4
 ror k3
 jsr cdout
 dec k2
 bne :-
 jsr cdseed
 inc cdR
 jsr cdpay
 jmp cdlen
; Laenge aus n: (40+2*min(n,40)+4)/5
cdlen: lda cdM
 cmp #40
 bcc :+
 lda #40
: asl
 adc #44
 ldx #0
: sec
 sbc #5
 bcc :+
 inx
 bne :-
: stx cdL
 rts
; cdV = cdV*10 + A
cdm10: sta k2
 ldy #2
: lda cdV,y
 sta cdW,y
 dey
 bpl :-
 ldy #2                 ; *4
: asl cdV
 rol cdV+1
 rol cdV+2
 dey
 bne :-
 clc                    ; +1 = *5
 lda cdV
 adc cdW
 sta cdV
 lda cdV+1
 adc cdW+1
 sta cdV+1
 lda cdV+2
 adc cdW+2
 sta cdV+2
 asl cdV
 rol cdV+1
 rol cdV+2
 lda cdV
 clc
 adc k2
 sta cdV
 bcc :+
 inc cdV+1
 bne :+
 inc cdV+2
: rts
; naechstes Codebit in C
cdin: ldx cdP
 ldy cdB
 lda cdS,x
 and bitm,y
 cmp #1
 php
 jsr cdadv
 plp
 rts
; naechstes Nutzbit (entwuerfelt) in C
cdget: jsr cdin
 lda #0
 rol
 pha
 jsr cdks
 pla
 bcc :+
 eor #1
: lsr
 rts
; Kopf lesen (ab 4 Zeichen moeglich): cdM, cdL. C=1 wenn n sinnlos
cdhead: jsr cdh14
 lda #6
 sta k2
 lda #0
 sta cdM
: jsr cdget
 ror cdM
 dec k2
 bne :-
 lsr cdM
 lsr cdM
 lda cdM
 cmp #42
 bcs :+
 jsr cdlen
 clc
: rts
; ganzen Code pruefen und uebernehmen. C=1 gueltig
cd_dec2: jsr cdhead
 bcc *+5
 jmp cd2no
 ldx #40
 lda #0
: sta cdD,x
 dex
 bpl :-
 jsr cdh20
 lda #0
 sta k2
cd21: lda k2
 cmp cdM
 bcs cd23
 lda #$80
 sta k3
 lda k2
 cmp #40
 beq cd22
 jsr cdget
 bcc :+
 inc k3
: jsr cdget
 bcc cd22
 inc k3
 inc k3
cd22: ldx k2
 lda k3
 sta cdD,x
 inc k2
 bne cd21
cd23: ldx #40            ; gegenrechnen: Stand einsetzen, neu kodieren, vergleichen
: lda svF,x
 sta cdO,x
 lda cdD,x
 sta svF,x
 dex
 bpl :-
 ldx #2
: lda svHi,x
 sta cdH,x
 lda cdV,x
 sta svHi,x
 dex
 bpl :-
 ldx #23
: lda cdS,x
 sta cdQ,x
 dex
 bpl :-
 jsr cd_enc
 ldx cdL
 dex
 ldy #1
: lda cdS,x
 cmp cdQ,x
 beq :+
 ldy #0
: dex
 bpl :--
 sty k5
 ldx #40                ; Besseres behalten, bei falschem Code alles zurueck
cd24: lda cdO,x
 cpx #40             ; das alte Finale zaehlt nicht
 bcs cd26
 ldy k5
 beq cd26
 cmp svF,x
 bcc :+
cd26: sta svF,x
: dex
 bpl cd24
 lda k5
 beq cd25
 lda svHi
 cmp cdH
 lda svHi+1
 sbc cdH+1
 lda svHi+2
 sbc cdH+2
 bcs cd2ja
cd25: ldx #2
: lda cdH,x
 sta svHi,x
 dex
 bpl :-
 lda k5
 beq cd2no
cd2ja: sec
 rts
cd2no: clc
 rts
cdO: .res 41,0
cdH: .res 3,0
cdQ: .res 24,0
cdbin: lda #0
 sta cdV
 sta cdV+1
 sta cdV+2
 ldx #2                 ; BCD -> binaer
: lda svHi,x
 lsr
 lsr
 lsr
 lsr
 jsr cdm10
 lda svHi,x
 and #15
 jsr cdm10
 dex
 bpl :-
 rts
cdhi: ldx #2
: lda cdV,x
 sta cdW,x
 dex
 bpl :-
 lda #20              ; Rekord, hoechstes Bit zuerst
 sta k2
 ldx #4
: asl cdW
 rol cdW+1
 rol cdW+2
 dex
 bne :-
: asl cdW
 rol cdW+1
 rol cdW+2
 jsr cdbit
 dec k2
 bne :-
 rts
cdh14: lda #0
 sta cdP
 sta cdB
 ldx #14
 stx k2
: jsr cdin
 ror cdC+1
 ror cdC
 dec k2
 bne :-
 lsr cdC+1
 ror cdC
 lsr cdC+1
 ror cdC
 jsr cdseed
 rts
cdh20: lda #0
 sta cdV
 sta cdV+1
 sta cdV+2
 lda #20                ; binaer -> BCD
 sta k2
: jsr cdget
 sed
 lda cdV
 adc cdV
 sta cdV
 lda cdV+1
 adc cdV+1
 sta cdV+1
 lda cdV+2
 adc cdV+2
 sta cdV+2
 cld
 dec k2
 bne :-
 rts
; ============================================================ Code ab 2.0: 45 Bit in 9 Zeichen
; 14 Pruefsumme, 7 Zahl der geschafften Level, 20 Rekord, 4 Nullen. Sterne stehen nur im Spielstand
c3pay: lda cdM
 asl
 sta k3
 lda #7
 sta k2
: asl k3
 jsr cdbit
 dec k2
 bne :-
 jsr cdhi
 lda #4
 sta k2
: clc
 jsr cdbit
 dec k2
 bne :-
 rts
c3crc: lda #0            ; Pruefsumme ueber cdM/cdV
 sta cdR
 lda #$a5
 sta k0
 lda #$3c
 sta k1
 jsr c3pay
 lda k1
 and #$3f
 sta k1
 rts
c3_enc: ldx #0
: lda svF,x
 bpl :+
 inx
 cpx #88
 bne :-
: stx cdM
 jsr cdbin
 ldx #23
 lda #0
: sta cdS,x
 dex
 bpl :-
 sta cdP
 sta cdB
 jsr c3crc
 lda k0
 sta cdC
 sta k3
 lda k1
 sta cdC+1
 sta k4
 lda #14
 sta k2
: lsr k4
 ror k3
 jsr cdout
 dec k2
 bne :-
 jsr cdseed
 inc cdR
 jmp c3pay
c3_dec: jsr cdh14
 lda #7
 sta k2
 lda #0
 sta cdM
: jsr cdget
 rol cdM
 dec k2
 bne :-
 lda cdM
 cmp #89
 bcs c3no
 jsr cdh20
 lda #4
 sta k2
: jsr cdget
 bcs c3no
 dec k2
 bne :-
 ldx #2                 ; Rekord kurz einsetzen, um die Pruefsumme nachzurechnen
: lda svHi,x
 sta cdH,x
 lda cdV,x
 sta svHi,x
 dex
 bpl :-
 jsr cdbin
 jsr c3crc
 lda k0
 cmp cdC
 bne c3zu
 lda k1
 cmp cdC+1
 bne c3zu
 ldx #0
: cpx cdM
 beq :+
 lda svF,x
 bmi *+7
 lda #$81
 sta svF,x
 inx
 bne :-
: lda svHi               ; besseren Rekord behalten
 cmp cdH
 lda svHi+1
 sbc cdH+1
 lda svHi+2
 sbc cdH+2
 bcs :+
 jsr c3zu
: sec
 rts
c3zu: ldx #2
: lda cdH,x
 sta svHi,x
 dex
 bpl :-
c3no: clc
 rts
