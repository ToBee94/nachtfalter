.segment "LOAD"
.word $0801
.code
.word nxt
.word 10
.byte $9e,"2061",0
nxt: .word 0
