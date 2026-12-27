; NACHTFALTER start loader: REU check, 1541 fast loader (raw GCR to the C64), KERNAL fallback. See API.md
.ifndef LD_ORG
LD_ORG=$c000       ; the code runs here: chunks end below
.endif
; test switches: LD_NOREU = no REU access, LD_ONLY = n loads only chunk n, LD_KERNAL = no fast loader, LD_SIM = drive speed with an ideal C64
.scope ldr
.ifdef BOOT
.include "ldinfo4.inc"
.else
.include "ldinfo.inc"
.endif
cur=$02            ; track/sector wanted
nxt=$04
dst=$06
gp=$08             ; raw pointer
op=$0a             ; decoded pointer
b0=$0c             ; 5 GCR bytes
q=$11
cn=$12             ; chunk
sa=$13
sc=$14
try=$15
fst=$16            ; fast loader usable
en=$17
bp=$18
bc=$19
bl=$1a
flp=$1b
miss=$1c
tmp=$1d
tmp2=$1e
gi=$1f
RAW=$e000
DCD=$e200
UNP=$e400
GHI=$e500
GLO=$e600
; ------------------------------------------------------------
boot: sei
 jsr slow
 lda #0
 sta $9d
 sta err
 sta cn
 sta fst
 sta miss
 sta flp
 lda #$37
 sta 1
 lda $ba
 cmp #8
 bcc :+
 cmp #31
 bcc :++
: lda #8
: sta dev
.ifndef LD_NOREU
 ; --- what is already there?
bck: jsr chk
 bcs :+
 ldx cn
 lda bitt,x
 ora miss
 sta miss
: inc cn
 lda cn
 cmp #LD_N
 bne bck
 lda miss
 eor #(1<<LD_N)-1
 sta miss          ; 1 = has to be loaded
 bne load
 jmp good
.else
 .ifdef LD_ONLY
 lda #1<<LD_ONLY
 .else
 lda #(1<<LD_N)-1
 .endif
 sta miss
.endif
load: jsr $ff84    ; CIAs, $01, VIC bank 0
 lda #$0b
 sta $d011
 lda #0
 sta $d020
 sta $d021
 sta $d015
 sta $d01a
 ldx #psv-pdt      ; $2000-$3FFF sichern, Bild holen
 ldy #$90
 jsr pdma
 ldx #ppi-pdt
 ldy #$91
 jsr pdma
 ldx #pmo-pdt
 jsr pdma
 lda #39           ; alle Spalten dunkel
 sta bp
: jsr dimcol
 dec bp
 bpl :-
 lda #0
 sta lcol
 sta flp
 sta mcol
 lda #$18          ; Schirm $0400, Bitmap $2000
 sta $d018
 lda #$d8
 sta $d016
 lda #$3f          ; YSCROLL 7: badlines on lines 7 mod 8
 sta $d011
 lda #0
 sta cn
 jsr bar
.ifndef LD_KERNAL
 jsr fopen         ; sets fst
.endif
 lda #0
 sta cn
ll: ldx cn
 lda bitt,x
 and miss
 beq ln
 lda fst
 beq lk
 jsr fload
 bcs lbad
 jsr vfy
 bcc lok
lbad: jsr fend     ; fast loader failed: once more with the KERNAL
lk: jsr kload
 bcs lno
 jsr vfy
 bcs lwr
lok:
.ifndef LD_NOREU
 ldy #$90
 jsr dma
 jsr putr
.endif
ln: inc cn
 lda cn
 cmp #LD_N
 bcc ll
 jsr fend
 lda #255
 sta bp
 jsr draw
 jsr shine
 jsr pback
good: lda #$0b
 sta $d011
 clc
 bcc out
lno: lda #1
 bne lerr
lwr: lda #2
lerr: sta err
 jsr fend
 jsr pback
 lda #$c8
 sta $d016
 lda #$15
 sta $d018
 lda #$1b
 sta $d011
 sec
out: php
 pla
 tax
 sei
 lda #$7f
 sta $dc0d
 sta $dd0d
 lda $dc0d
 lda $dd0d
 lda #$37
 sta 1
 jsr fast
 txa
 lsr               ; carry back
 rts
; ------------------------------------------------------------ speed
slow: lda #0
 sta $d031
 sta $d030
 rts
fast: lda #$8f
 sta $d031
 lda #1
 sta $d030
 rts
; ------------------------------------------------------------ REU
.ifndef LD_NOREU
dma: ldx cn        ; chunk cn <-> $4000, Y = command
 lda #0
 sta $df02
 sta $df09
 sta $df0a
 lda #$40
 sta $df03
 lda ta0,x
 sta $df04
 lda ta1,x
 sta $df05
 lda ta2,x
 sta $df06
 lda tl0,x
 sta $df07
 lda tl1,x
 sta $df08
dgo: lda #$35      ; RAM under BASIC
 sta 1
 sty $df01
 lda #$37
 sta 1
 rts
; record <-> rbuf, Y = command
rdma: lda #<rbuf
 sta $df02
 lda #>rbuf
 sta $df03
 lda cn
 asl
 asl
 asl
 asl
 sta $df04
 lda #$80
 sta $df05
 lda #$f2
 sta $df06
 lda #16
 sta $df07
 lda #0
 sta $df08
 sta $df09
 sta $df0a
 beq dgo
; build the expected record in rbuf (cmp: C=1 if different)
mkr: ldx cn
 ldy #0
: lda rfix,y
 sta rbuf,y
 iny
 cpy #6
 bne :-
: lda tl0,x        ; tables are LD_MAX=8 entries apart: length, sum, address
 sta rbuf,y
 txa
 clc
 adc #8
 tax
 iny
 cpy #13
 bne :-
 rts
putr: jsr mkr
 ldy #$90
 bne rdma
; chunk cn valid? C=1 no, C=0 yes ... returned inverted for the caller: C=1 = not valid
chk: ldy #$91
 jsr rdma
 ldy #12
: lda rbuf,y
 pha
 dey
 bpl :-
 jsr mkr
 ldy #0
 sty tmp
: pla
 eor rbuf,y
 ora tmp
 sta tmp
 iny
 cpy #13
 bne :-
 sec
 lda tmp
 bne :+
 ldy #$91
 jsr dma
 jsr vfy
: rts
rbuf: .res 16
rfix: .byte "NFDT"
 .word LD_VER
.endif
; checksum of $4000 against the table: C=0 fine
vfy:
fin: jsr fast
 lda #$35
 sta 1
 ldx cn
 lda #$ff
 eor tl0,x
 sta tmp
 lda #$ff
 eor tl1,x
 sta tmp2          ; -len-1
 lda #0
 sta dst
 tay
 lda #$40
 sta dst+1
 lda #$4e
 sta sa
 lda #$46
 sta sc
v1: inc tmp
 bne :+
 inc tmp2
 beq v2
: lda (dst),y
 clc
 adc sa
 sta sa
 clc
 adc sc
 sta sc
 iny
 bne v1
 inc dst+1
 bne v1
v2: lda #$37
 sta 1
 jsr slow
 lda sa
 cmp ts0,x
 bne :+
 lda sc
 cmp ts1,x
 bne :+
 clc
 rts
: sec
 rts
; ------------------------------------------------------------ KERNAL
kload: jsr slow
 lda #<kirq
 sta $0314
 lda #>kirq
 sta $0315
 lda #0
 sta $af
 lda cn
 clc
 adc #'1'
 sta fnam+6
 lda #7
 ldx #<fnam
 ldy #>fnam
 jsr $ffbd
 lda #1
 ldx dev
 tay
 jsr $ffba
 lda #0
 jsr $ffd5
 sei
 lda #$31          ; $EA31
 sta $0314
 lda #$ea
 sta $0315
 rts
kirq: lda $af
 sec
 sbc #$40
 cmp #$90
 bcs :+
 cmp klast          ; nur bei neuer Seite zeichnen
 beq :+
 sta klast
 jsr bar
: jmp $ea31
; ------------------------------------------------------------ open the fast loader
copen: lda #0      ; command channel, X/Y/A name
 jsr $ffbd
 lda #15
 ldx dev
 tay
 jsr $ffba
 jmp $ffc0
cls15: jsr $ffcc
 lda #15
 jmp $ffc3
send: ldx #15      ; start a command
 jsr $ffc9
 bcs :+
 lda #'M'
 jsr $ffd2
 lda #'-'
 jsr $ffd2
 lda tmp
 jsr $ffd2
 clc
: rts
fopen: ldx #3
 lda #0
: sta ft,x
 dex
 bpl :-
 jsr copen
 bcs fox
 ; --- compare the ROM: $F50A = JSR $F510, JMP $F556
 lda #'R'
 sta tmp
 jsr send
 bcs fox
 lda #$0a
 jsr $ffd2
 lda #$f5
 jsr $ffd2
 lda #6
 jsr $ffd2
 lda #13
 jsr $ffd2
 jsr $ffcc
 lda $90
 bne fox
 ldx #15
 jsr $ffc6
 bcs fox
 ldy #0
 sty sa
: jsr $ffcf
 eor sig,y
 ora sa
 sta sa
 iny
 cpy #6
 bne :-
 jsr $ffcc
 lda sa
 beq fo2
fox: jsr cls15
 sei
 rts
fo2: ldx #15       ; "I0": sets the disk ID
 jsr $ffc9
 lda #'I'
 jsr $ffd2
 lda #'0'
 jsr $ffd2
 jsr $ffcc
 ldx #15
 jsr $ffc6
 jsr $ffcf
 sta sa
: jsr $ffcf        ; whole status line
 cmp #13
 beq :+
 lda $90
 beq :-
: jsr $ffcc
 lda sa
 cmp #'0'
 bne fox
 ; --- drive code, 32 bytes per M-W
 lda #'W'
 sta tmp
 lda #0
 sta sc
mw: jsr send
 lda sc
 jsr $ffd2
 lda #5
 jsr $ffd2
 lda #32
 jsr $ffd2
: ldy sc
 lda drv,y
 jsr $ffd2
 inc sc
 lda sc
 and #31
 bne :-
 jsr $ffcc
 lda sc
 bne mw
 lda #'E'
 sta tmp
 jsr send
 lda #3
 jsr $ffd2
 lda #5
 jsr $ffd2
 jsr $ffcc
 sei
 lda #$80
 sta pend
 ; --- handshake: drive pulls CLK, then we pull DATA
 ldy #0
 ldx #0
: bit $dd00
 bvc :+
 dex
 bne :-
 dey
 bne :-
 beq foj
: lda #$23
 sta $dd00
 jsr wclk
 bcs foj
 jsr tabs
 inc fst
 lda #0
 sta pend
 ; --- directory -> $4000
 lda #18
 sta cur
 lda #1
 sta cur+1
 lda #$40
 ldx #0
 jsr chain
 bcc :+
foj: jmp foa
: lda dst+1
 sta en
 ; --- find all chunks
 lda #0
 sta cn
 sta sa
fs: lda #0
 sta dst
 lda #$40
 sta dst+1
 lda cn
 clc
 adc #'1'
 sta fnam+6
f1: ldy #3
 ldx #0
: lda (dst),y
 cmp fnam,x
 bne f2
 iny
 inx
 cpx #8
 bne :-
 ldy #0
 lda (dst),y
 and #$87
 cmp #$82
 bne f2
 ldx cn
 iny
 lda (dst),y
 sta ft,x
 iny
 lda (dst),y
 sta fs0,x
 jmp f3
f2: lda dst        ; next entry: +32, after 8 of them 254 bytes
 clc
 adc #32
 sta dst
 bcc :+
 inc dst+1
: inc sa
 lda sa
 and #7
 bne :+
 lda dst
 sec
 sbc #2
 sta dst
 bcs :+
 dec dst+1
: lda dst+1
 cmp en
 bcc f1
 beq f1
f3: lda #0
 sta sa
 inc cn
 lda cn
 cmp #LD_N
 bne fs
 rts
foa: inc fst
; ------------------------------------------------------------ close / give up
fend: lda fst
 beq fe9
 lda #0
 sta fst
 sta cur
 sta cur+1
 bit pend          ; block on its way? then abort with ATN
 bmi :+
 jsr req           ; track 0 = end
 jmp fe5
: lda #$0b
 sta $dd00         ; ATN low for 1 s
 ldy #0
 ldx #0
: jsr dly
 jsr dly
 jsr dly
 dey
 bne :-
fe5: lda #$03
 sta $dd00
 ldx #0
 jsr dly
 jsr cls15
 sei
fe9: rts
; ------------------------------------------------------------ load chunk cn
fload:
go: ldx cn
 lda ft,x
 sec
 beq flx
 sta cur
 lda fs0,x
 sta cur+1
 lda $3ffe         ; the load address lands here
 pha
 lda $3fff
 pha
 lda #$3f
 ldx #$fe
 jsr chain
 pla
 sta $3fff
 pla
 sta $3ffe
flx: rts
; ------------------------------------------------------------ chain cur -> A/X
chain: sta dst+1
 stx dst
 lda #$35
 sta 1
rt0: lda #6
 sta try
rt1: jsr req
c1: jsr rxb
 bcs cerj
 jsr fast
.ifdef LD_SIM      ; drive speed only: known sector chain, nothing decoded
 lda cur
 cmp #18
 beq simx
 ldx simi
 lda simt+2,x
 sta DCD+1
 sta cur
 lda sims+2,x
 sta cur+1
 inc simi
 lda #0
 sta DCD+3
 lda DCD+1
 beq :+
 jsr req
: jmp c3
simx:
.endif
 lda #0
 sta gp
 sta gi
 lda #>RAW
 sta gp+1
 lda #<DCD
 sta op
 lda #>DCD
 sta op+1
 jsr grp           ; first group: $07, track, sector, byte
 lda RAW+$1ff      ; status 0 on the wire
 cmp #$fc
 bne badj
 lda DCD
 cmp #7
 bne badj
 lda DCD+1
 sta nxt
 beq c2
 cmp #36
 bcs bad
 lda DCD+2
 sta nxt+1
 cmp #21
 bcs bad
 ldx cur           ; request the next sector right now
 ldy cur+1
 lda nxt
 sta cur
 lda nxt+1
 sta cur+1
 stx nxt
 sty nxt+1         ; nxt = sector being decoded
 jsr req
 jmp c2
badj: jmp bad
cerj: jmp cerr
c2: jsr fast
 lda #64
 sta q
: jsr grp
 dec q
 bne :-
 ldx #0
 txa
: eor DCD+1,x
 inx
 bne :-
 cmp DCD+257
 beq c3
 lda DCD+1         ; damaged: drop the block on its way and ask again
 beq bad
 jsr rxb
 bcs cerr
 lda nxt
 sta cur
 lda nxt+1
 sta cur+1
bad: jsr slow
 dec try
 beq cerr
 jmp rt1
cerr: jsr slow
 lda #$37
 sta 1
 sec
 rts
c3: lda dst+1
 cmp #>LD_ORG     ; never over this code
 bcs cerr
 lda #6
 sta try
 ldx #254
 lda DCD+1
 bne :+
 ldx DCD+2         ; last sector: index of the last byte
 dex
: stx tmp
 ldy #0
: lda DCD+3,y
 sta (dst),y
 iny
 cpy tmp
 bne :-
 tya
 clc
 adc dst
 sta dst
 bcc :+
 inc dst+1
: lda dst+1
 sec
 sbc #$40
 bcc :+
 jsr bar
: jsr slow
 lda DCD+1
 beq :+
 jmp c1
: lda #$37
 sta 1
 clc
 rts
; ------------------------------------------------------------ send track/sector (always 1 MHz)
req: jsr slow
 lda #$80
 sta pend
 ldx #40
 jsr dly
 lda cur
 sta b0
 lda cur+1
 sta b0+1
 ldy #16
r1: asl b0+1
 rol b0
 lda #$03
 bcc :+
 lda #$23
: sta tmp
 tya               ; CLK state before the edge
 lsr
 bcc :+
 lda tmp
 ora #$10
 sta tmp
: lda tmp
 sta $dd00
 eor #$10
 pha
 pla
 sta $dd00         ; edge
 ldx #12
 jsr dly
 dey
 bne r1
 lda #$23
 sta $dd00
 ldx #30
 lda cur
 bne dly
 sty pend          ; track 0 ends the drive code
dly: dex
 bne dly
 rts
; wait for CLK free, C=1 after about 5 s
wclk: lda #8
 sta tmp
 ldx #0
 ldy #0
: bit $dd00
 bvs :+
 dex
 bne :-
 dey
 bne :-
 dec tmp
 bne :-
 sec
 rts
: clc
 rts
; ------------------------------------------------------------ receive 326 bytes -> RAW
rxb: jsr slow
 jsr wclk
 bcs rx9
 lda #>RAW
 sta rx7+2
 ldx #12
 jsr dly
 ldy #0
rx1: ldx #3
rx2: lda $d012     ; no badline in this and the next line
 and #7
 cmp #6
 bcs rx2
 stx $dd00         ; go (tested window of the sample point: -3..+1 cycles around this)
 nop
 nop
 nop
 nop
 nop
 nop
 lda $dd00
 lsr
 lsr
 nop
 nop
 nop
 eor $dd00
 lsr
 lsr
 nop
 nop
 nop
 eor $dd00
 lsr
 lsr
 nop
 nop
 nop
 eor $dd00
 ldx #$23
 stx $dd00
rx7: sta RAW,y
 nop
 nop
 nop
 iny
 bne rx1
 ldx rx7+2
 cpx #>RAW
 bne rx8
 inc rx7+2
 ldx #10
 jsr dly
 ldy #$ba
 bne rx1
rx8: lda #0        ; the drive waits for a command now
 sta pend
 clc
rx9: rts
; ------------------------------------------------------------ 5 GCR bytes -> 4 bytes
grp: ldy gi
 ldx #0
: sty tmp
 lda (gp),y
 tay
 lda UNP,y
 sta b0,x
 ldy tmp
 iny
 bne :+
 inc gp+1
 ldy #$ba
: inx
 cpx #5
 bne :--
 sty gi
 ldy #0
 lda b0
 lsr
 lsr
 lsr
 tax
 lda GHI,x
 sta tmp
 lda b0+1
 asl
 rol b0
 asl
 rol b0
 lda b0
 tax
 lda GLO,x
 ora tmp
 sta (op),y
 iny
 lda b0+1
 lsr
 tax
 lda GHI,x
 sta tmp
 lda b0+1
 lsr
 lda b0+2
 ror
 lsr
 lsr
 lsr
 tax
 lda GLO,x
 ora tmp
 sta (op),y
 iny
 lda b0+3
 asl
 lda b0+2
 rol
 tax
 lda GHI,x
 sta tmp
 lda b0+3
 lsr
 lsr
 tax
 lda GLO,x
 ora tmp
 sta (op),y
 iny
 lda b0+4
 asl
 rol b0+3
 asl
 rol b0+3
 asl
 lda b0+3
 rol
 tax
 lda GHI,x
 sta tmp
 lda b0+4
 tax
 lda GLO,x
 ora tmp
 sta (op),y
 iny
 tya
 clc
 adc op
 sta op
 bcc :+
 inc op+1
: rts
; ------------------------------------------------------------ tables
tabs: lda #$35     ; RAM (chain sets it back)
 sta 1
 ldx #0
t1: stx tmp
 ldy #7
: lda tmp          ; undo the line order and inversion
 eor #$fc
 and ubit,y
 cmp #1
 rol UNP,x
 dey
 bpl :-
 inx
 bne t1
 ldy #15
: ldx gcr,y
 tya
 sta GLO,x
 asl
 asl
 asl
 asl
 sta GHI,x
 dey
 bpl :-
 ldx #0            ; mirrored 8 times: saves AND #31
: lda GHI,x
 sta GHI+32,x
 lda GLO,x
 sta GLO+32,x
 inx
 cpx #224
 bne :-
 lda #<nmi
 sta $fffa
 lda #>nmi
 sta $fffb
 rts
nmi: rti
; ------------------------------------------------------------ progress: A = pages of chunk cn
bar: sta bp
 lda #0
 sta bl
 ldx #8
 lda #0            ; bp*LD_STEP/128
: asl bl
 rol
 asl bp
 bcc :+
 pha
 lda bl
 clc
 adc #LD_STEP
 sta bl
 pla
 adc #0
: dex
 bne :--
 asl bl
 rol
 ldx cn
 clc
 adc tp,x
 bcc :+
 lda #255
: sta bp
; ------------------------------------------------------------ Ladebild: bp = Fortschritt 0-255
; Der Falter fliegt in den Zeilen 20-22, hinter ihm bekommt jede Spalte ihre echten Farben
PIC=$97f0          ; Bank $F0: Bitmap 8000, 40 Spalten zu 25 Schirm + 25 Farbe, 4 Falter zu 64
MB=$2000+20*320
draw: lda bp
 lsr
 sta bl
 lsr
 lsr
 lsr
 clc
 adc bl            ; bp*9/16 = 0-143 Doppelpunkte
 sta bl
 lsr
 lsr
 pha               ; Zellspalte
 clc
 adc #4
 ldx bp
 cpx #255
 bne :+
 lda #40
: cmp #41
 bcc :+
 lda #40
: sta bc
d1: lda lcol
 cmp bc
 bcs d2
 sta bp
 jsr litcol
 inc lcol
 bne d1
d2: ldx #0           ; alten Falter loeschen
 lda mcol
 jsr maddr
: lda #0
 jsr mput
 inx
 cpx #96
 bne :-
 ldx #95
 lda #0
: sta mbuf,x
 dex
 bpl :-
 inc flp
 lda flp           ; Bild: 4 Fluegelstellungen
 and #3
 tax
 lda mfr,x
 sta bc            ; Zeiger ins Falterbild
 lda flp           ; schwebt leicht auf und ab
 lsr
 and #3
 tax
 lda mbo,x
 sta mrow
 lda #21
 sta mlin
d3: ldy bc
 lda mpic,y
 sta mb
 lda mpic+1,y
 sta mb+1
 lda mpic+2,y
 sta mb+2
 iny
 iny
 iny
 sty bc
 lda #0
 sta mb+3
 lda bl
 and #3
 beq d5
 asl
 tax
d4: lsr mb
 ror mb+1
 ror mb+2
 ror mb+3
 dex
 bne d4
d5: lda mrow         ; Platz im Puffer: Reihe*32 + Zeile&7, dann +8
 and #$f8
 asl
 asl
 sta mt
 lda mrow
 and #7
 ora mt
 tay
 lda mb
 sta mbuf,y
 lda mb+1
 sta mbuf+8,y
 lda mb+2
 sta mbuf+16,y
 lda mb+3
 sta mbuf+24,y
 inc mrow
 dec mlin
 bne d3
 pla
 sta mcol
 jsr maddr
 ldx #0
: lda mbuf,x
 jsr mput
 inx
 cpx #96
 bne :-
 ; Sterne funkeln
 lda flp
 and #7
 tay
 ldx #PICTW-1
: lda twl,x
 sta tw1+1
 lda twh,x
 clc
 adc #$d8
 sta tw1+2
 lda scol,y
tw1: sta $d800
 iny
 tya
 and #7
 tay
 dex
 bpl :-
 rts
; Zieladresse der Falterzellen, Spalte A
maddr: ldy #0
 sty mt
 asl
 asl
 rol mt
 asl
 rol mt
 clc
 adc #<MB
 sta mp+1
 lda mt
 adc #>MB
 sta mp+2
 rts
mput:                 ; Byte A an Platz X (0-95) des Falterfelds
mp: sta MB
 inc mp+1
 bne :+
 inc mp+2
: cpx #31
 beq mpn
 cpx #63
 beq mpn
 rts
mpn: lda mp+1       ; naechste Zellreihe: +320-32
 clc
 adc #<288
 sta mp+1
 lda mp+2
 adc #>288
 sta mp+2
 rts
; Spalte bp: echte Farben / abgedunkelt
litcol: jsr getcol
 jmp putcol
dimcol: jsr getcol
 ldx #49
: lda cbuf,x
 pha
 and #15
 tay
 lda dimt,y
 sta mt
 pla
 lsr
 lsr
 lsr
 lsr
 tay
 lda dimt,y
 asl
 asl
 asl
 asl
 ora mt
 sta cbuf,x
 dex
 bpl :-
putcol: lda bp
 sta pc1+1
 sta pc2+1
 lda #$04
 sta pc1+2
 lda #$d8
 sta pc2+2
 ldx #0
pc: lda cbuf,x
pc1: sta $0400
 lda cbuf+25,x
pc2: sta $d800
 lda pc1+1
 clc
 adc #40
 sta pc1+1
 sta pc2+1
 bcc :+
 inc pc1+2
 inc pc2+2
: inx
 cpx #25
 bne pc
 rts
getcol: lda #0         ; PIC+8000 + bp*50
 sta mt
 ldx bp
 beq gc2
gc1: clc
 adc #50
 bcc :+
 inc mt
: dex
 bne gc1
gc2: sta mb
 lda mb
 clc
 adc #<(PIC+8000)
 sta pco+2
 lda mt
 adc #>(PIC+8000)
 sta pco+3
 ldx #pco-pdt
 ldy #$91
; REU-Auftrag aus Tabelle, Y = Befehl
pdma: sty mt
 ldy #0
: lda pdt,x
 sta $df02,y
 inx
 iny
 cpy #7
 bne :-
 lda #0
 sta $df09
 sta $df0a
 ldy mt
 sty $df01
 rts
pback: ldx #psv-pdt
 ldy #$91
 jmp pdma
shine: ldx #60         ; kurz im vollen Licht stehen lassen
s1: lda $d012
 cmp #200
 bne s1
s2: lda $d012
 cmp #201
 beq s2
 txa
 pha
 and #7
 bne :+
 lda #255
 sta bp
 jsr draw
: pla
 tax
 dex
 bne s1
 rts
pdt:
psv: .word $2000,$4000
 .byte $f1
 .word $2000
ppi: .word $2000,PIC
 .byte $f0
 .word 8000
pmo: .word mpic,PIC+10000
 .byte $f0
 .word 256
pco: .word cbuf,0
 .byte $f0
 .word 50
mfr: .byte 0,64,128,192
mbo: .byte 1,2,3,2
dimt: .byte 0,11,9,6,6,9,0,8,9,0,2,0,11,11,6,11
klast: .byte 0
lcol: .byte 0
mcol: .byte 0
mrow: .byte 0
mlin: .byte 0
mt: .byte 0
mb: .res 4
cbuf: .res 50
mbuf: .res 96
mpic: .res 256
.include "loadpic.inc"
 PICTAB
; ------------------------------------------------------------ data
scol: .byte 0,11,12,15,1,15,12,11
gcr: .byte $0a,$0b,$12,$13,$0e,$0f,$16,$17,$09,$19,$1a,$1b,$0d,$1d,$1e,$15
ubit: .byte $80,$20,$40,$10,$08,$02,$04,$01   ; line position of bit 0..7
sig: .byte $20,$10,$f5,$4c,$56,$f5
bitt: .byte 1,2,4,8,16,32,64,128
fnam: .byte "NFDATA1",$a0
 LDTABLES          ; tl0 tl1 ts0 ts1 ta0 ta1 ta2 (8 bytes each), tp
dev: .res 1
err: .res 1
pend: .res 1
ft: .res 8
fs0: .res 8
drv: .incbin "lddrv.bin"
.ifdef LD_SIM
simi: .byte 0
.pushseg
.code
.include "sim.inc"
.popseg
.endif
end:
.endscope
ld_boot=ldr::boot
ld_err=ldr::err
