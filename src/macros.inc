.macro TXT row,col,adr
 lda #<adr
 sta sp2
 lda #>adr
 sta sp2+1
 ldx #row
 ldy #col
 jsr textat
.endmacro
.repeat 64,i
.charmap 32+i,i
.endrepeat
