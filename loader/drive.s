; 1541 drive code, runs at $0500 (buffer 2). Raw GCR sector: $0300-$03FF + $04BA-$04FE, status $04FF
.setcpu "6502"
trk=$0a
sct=$0b
prev=$14
bt=$15
bu=$1b
rty=$1f
.org $0500
 jmp job
main: sei
 lda #8            ; CLK low = alive
 sta $1800
 lda #$19
 sta $1c07         ; faster stepping (6.5 ms per half track)
m1: lda $1800      ; C64 answers with DATA low
 lsr
 bcc m1
 jsr gcmd
m3: lda trk
 beq exit
 sta rty           ; any small number of tries
m4: lda #$e0       ; run job in buffer 2 with the head on the track
 sta $02
 cli
m5: lda $02
 bmi m5
 sei
 cmp #2
 bcc m3            ; 1 = left because the track changes
 dec rty
 bne m4
 sta $04ff         ; read error: send a block with bad status
 jsr send          ; ends with gcmd: A=8, or 0 = given up
 bne m3
exit: lda #$3a
 sta $1c07
 lda #0
 sta $1800
 cli
 rts
; --- job
job: jsr $f50a     ; find header (T/S from $0A/$0B), wait for data sync, Y=0
r1: bvc r1
 clv
 lda $1c01
 sta $0300,y
 iny
 bne r1
 ldy #$ba
r2: bvc r2
 clv
 lda $1c01
 sta $0400,y
 iny
 cpy #$ff
 bne r2
 iny
 sty $04ff         ; status 0
 lda #6
 sta rty
 jsr send
 lda trk
 cmp $22           ; same track: stay in the job
 beq job
 lda #1
 jmp $f969
; --- 326 bytes, 2 bits per 14 cycles, each byte started by the C64 (DATA released)
send: ldy #0
 sty $1800         ; CLK free = block ready
 nop
 ldx $1800         ; value while only the C64 holds DATA
sb: lda $0300,y
 sta bt
 lsr
 lsr
 lsr
 sta bu
 lsr
 and #$0a
sw: cpx $1800
 beq sw
 sta $1800         ; bits 5,7
 nop
 lda $00
 lda bu
 and #$0a
 sta $1800         ; bits 4,6
 nop
 lda $00
 lda bt
 and #$0a
 sta $1800         ; bits 1,3
 lda $00
 lda bt
 asl
 and #$0a
 sta $1800         ; bits 0,2 (+14)
 lda #0
 iny
 nop
 nop
 nop
 sta $1800
 bne sb
 lda sb+2
 lsr
 bcc sx
 inc sb+2
 ldy #$ba
 bne sb
; --- 16 bits, MSB first, track then sector; DATA low = 1, every CLK edge is a bit
sx: dec sb+2
gcmd: ldy #16
 lda #0
 sta $1800         ; both lines free = ready
 sta prev
g1: lda $1800
 bmi gab           ; ATN: C64 gave up
 tax
 eor prev
 and #4
 beq g1
 stx prev
 txa
 lsr
 rol sct
 rol trk
 dey
 bne g1
 lda #8            ; busy
 sta $1800
 rts
gab: lda #0
 sta trk
 rts
 .assert * <= $0600, error, "drive code too long"
