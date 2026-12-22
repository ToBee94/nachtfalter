.include "h.inc"
 sei
 lda #$35
 sta 1
 lda #$7f
 sta $dc0d
 lda #0
 sta $d011
 ldx #0
sp: stx $02
 txa
 ora #$80
 sta $d031
 lda #$ff
 sta $dc04
 sta $dc05
 lda #$11
 sta $dc0e
 ldy #0
 ldx #20
l: dey      ; 2+3 =5*256
 bne l
 dex
 bne l
 lda #0
 sta $dc0e
 lda $02
 asl
 tax
 sec
 lda #$ff
 sbc $dc04
 sta $3000,x
 lda #$ff
 sbc $dc05
 sta $3001,x
 ldx $02
 inx
 cpx #16
 bne sp
; 16 I/O reads at 48 MHz
 ldx #$ff
 stx $dc04
 stx $dc05
 ldx #$11
 stx $dc0e
.repeat 100
 lda $d020
.endrep
 lda #0
 sta $dc0e
 lda $dc04
 sta $3020
; REU: stash $1000 bytes chargen-ish code $0800, fetch to $4000, swap with $5000, verify
 lda #$ff
 sta $dc04
 sta $dc05
 lda #$11
 sta $dc0e
 ldx #8
c1: lda t1,x
 sta $df02,x
 dex
 bpl c1
 lda #$b0
 sta $df01
 lda #0
 sta $dc0e
 lda $dc04
 sta $3022
 lda $dc05
 sta $3023
 lda $df00
 sta $3024
 lda #$40
 sta $df03
 lda #$b1
 sta $df01
 lda #$b3
 sta $df01
 lda $df00
 sta $3025
 inc $4801
 lda #$93
 sta $df01
 lda $df00
 sta $3026
 lda $df02
 sta $3027
 lda $df03
 sta $3028
; fill via fixed REU address
 lda #0
 sta $df02
 sta $df04
 sta $df05
 sta $df07
 lda #$50
 sta $df03
 lda #$01
 sta $df08
 lda #$ff
 sta $df06
 lda #$90
 sta $df01      ; stash 256 bytes of $5000 to $ff0000
 lda #0
 sta $df02
 sta $df04
 sta $df07
 lda #1
 sta $df08
 lda #$60
 sta $df03
 lda #$40
 sta $df0a
 lda #$81       ; FF00 trigger
 sta $df01
 lda $6000
 sta $3029
 lda $ff00
 sta $ff00
 lda $6000
 sta $302a
idle: jmp idle
t1: .word $0800
 .byte 0,0,5
 .word $1000
 .byte 0,0
