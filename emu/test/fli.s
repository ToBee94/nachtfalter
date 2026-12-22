; 1 MHz FLI, badline on every line, open top/bottom border, expanded + multicolour sprites, 38 columns split
.include "h.inc"
 sei
 lda #$35
 sta 1
 lda #$7f
 sta $dc0d
 lda $dc0d
 ldx #0
c: txa
 sta $4000,x
 sta $4100,x
 .repeat 8,I
 txa
 and #$0f
 ora #(I*32) & $f0
 sta $4000+I*$400,x
 sta $4100+I*$400,x
 sta $4200+I*$400,x
 sta $42e8+I*$400,x
 .endrep
 lda #5
 sta $d800,x
 lda #$f0
 inx
 beq c9
 jmp c
c9:
 lda #$60
 sta ff+2
 ldy #$20
 lda #$0f
ff: sta $6000,x
 inx
 bne ff
 inc ff+2
 dey
 bne ff
 ldx #62
 lda #%11100100
s: sta $5fc0-$0000,x      ; block $7f
 dex
 bpl s
 .repeat 8,I
 lda #$7f
 sta $43f8+I*$400
 sta $43f9+I*$400
 .endrep
 ldx #0
t: txa
 and #7
 asl
 asl
 asl
 asl
 ora #8
 sta t18,x
 txa
 clc
 adc #1
 and #7
 ora #$38
 sta t11,x
 inx
 bne t
 lda #$02
 sta $dd00
 lda #100
 sta $d000
 sta $d002
 lda #20
 sta $d001
 lda #252
 sta $d003
 lda #3
 sta $d015
 sta $d01d
 lda #1
 sta $d017
 sta $d01c
 lda #0
 sta $7fff
irqs: lda #<irq
 sta $fffe
 lda #>irq
 sta $ffff
 lda #$38
 sta $d011
 lda #49
 sta $d012
 lda #1
 sta $d01a
 sta $d019
 cli
idle: jmp idle
irq: inc $d019
 lda #$08
 sta $d018
 ldx #0
 ldy #0
l: lda t18,x
 sta $d018
 lda t11,x
 sta $d011
 inx
 cpx #198
 bne l
 lda #$fa
w: cmp $d012
 bne w
 lda #$30
 sta $d011
w2: lda $d011
 bpl w2
 lda #$38
 sta $d011
 rti
 .align 256
t18: .res 256
t11: .res 256
