; ============================================================ save.s - Spielstand, residenter Teil (in main einbinden)
; svb: Kennung 4, svF 88 (Bit 7 geschafft, Bit 0-1 Sterne), svHi 3 (BCD), svOpt Sprache, svNode, Pruefsumme 2 = 99 Byte
; (NFU1 bis 1.4: 21 Level, 32 Byte; NFU2 in 1.5: 41 Level, 52 Byte; menu.s wandelt um)
SVN=99
svb: .byte "NFU3"
svF: .res 88,0
svHi: .byte 0,$50,0
svOpt: .byte 0
svNode: .byte 0
svC: .byte 0,0
; Seiten 0-7 des Starts nach $F1:0000 (Aufruf ganz am Anfang, $01=$37)
sv_keep: ldx #7
: lda svk,x
 sta $df02,x
 dex
 bpl :-
 lda #0
 sta $df0a
 lda #$90
 sta $df01
 rts
svk: .word 0,0          ; C64-Adresse, REU-Adresse
 .byte $f1
 .word $0800
 .byte 0
; svb <-> $F2:0000, A = Befehl ($90 sichern, $91 holen)
svdma: pha
 ldx #7
: lda svt,x
 sta $df02,x
 dex
 bpl :-
 lda #0
 sta $df0a
 pla
 sta $df01
 rts
svt: .word svb,0
 .byte $f2
 .word SVN
 .byte 0
; Pruefsumme ueber die ersten SVN-2 Byte (sv_sumx: X+1 Byte) -> A (lo), Y (hi)
sv_sum: ldx #SVN-3
sv_sumx: lda #$5a
 sta t0
 lda #$c3
 sta t1
: lda svb,x
 clc
 adc t0
 rol
 sta t0
 eor t1
 adc #$1d
 sta t1
 dex
 bpl :-
 ldy t1
 lda t0
 rts
; svb gueltig? C=1 ja
sv_chk: ldx #3
: lda svb,x
 cmp svm,x
 bne svno
 dex
 bpl :-
 jsr sv_sum
 cmp svC
 bne svno
 cpy svC+1
 bne svno
 sec
 rts
svno: clc
 rts
svm: .byte "NFU3"
; beim Start: Stand holen oder neu anlegen
sv_boot: lda #$91
 jsr svdma
 jsr sv_chk
 bcs svr
sv_new: ldx #SVN-1
 lda #0
: sta svb,x
 dex
 bpl :-
 lda #$50
 sta svHi+1
 ldx #3
: lda svm,x
 sta svb,x
 dex
 bpl :-
; Pruefsumme setzen und sichern
sv_store: jsr sv_sum
 sta svC
 sty svC+1
 lda #$90
 jmp svdma
; Level X geschafft mit A Sternen (0-3): besseren Wert behalten
sv_done: ora #$80
 cmp svF,x
 bcc :+
 sta svF,x
: jmp sv_store
; score (BCD, 3 Byte) als neuer Rekord?
sv_hi: lda score
 cmp svHi
 lda score+1
 sbc svHi+1
 lda score+2
 sbc svHi+2
 bcc svr
 ldx #2
: lda score,x
 sta svHi,x
 dex
 bpl :-
 jmp sv_store
svr: rts
