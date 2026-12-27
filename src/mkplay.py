import re
o=open('old_game.s').read()
def g(a,b,frm=0):
    i=o.index(a,frm);return o[i:o.index(b,i+1)]
P={}
P['ADDSC']=g("addsc: sta t0","; ------------------------------------------------------------ Spiel")
P['ENEMY']=g("; vy = sin(A)<<t2","; Gegnerschuss von Objekt x")
P['AIM']=g("; Gegnerschuss von Objekt x","; Kugel ab t0,t1")
P['EFIRE']=g("; Kugel ab t0,t1","boom: lda #3").replace("#P_EBUL","#0")
P['BOOM']=g("boom: lda #3","; Lichtkugel bei").replace("boom: lda #3","boom0: lda #3")
P['ORB']=g("; Lichtkugel bei","; Schaden t2 an")
P['HURT']=g("; Schaden t2 an","eSc: .byte").rsplit("\n;",1)[0]+"\n"
P['SPAWN']=g("spawner: lda state","; Typ, Anzahl")
P['SPAWN']=P['SPAWN'].replace(" lda wPass\n beq :+\n lda #0"," lda #0\n beq :+\n lda #0").replace(" inc wPass\n ldx stage\n lda wavS,x\n sta wtp\n rts\n"," rts\n").replace("waves","lvl").replace(" adc loopN\n"," adc lvl+11\n").replace(" inc wDone\n jmp bossini",""" inc wDone
 lda lvl+3
 and #8
 beq :+
 jmp finini
: lda lvl+3
 lsr
 bcc :+
 jmp bossini
: lda #2            ; Level ohne Boss geschafft
 sta state
 lda #40
 sta dead
 rts""")
i=P['SPAWN'].index(": lda t1\n clc\n adc #10");j=P['SPAWN'].index(" dec wCnt\n",i)
P['SPAWN']=P['SPAWN'][:i]+""": lda wY
 sta wYs
 clc
 adc wDy
 sta wY
 lda lvl+5,y
 sta t2
 lda t1
 jsr mkfoe
 lda lvl+4         ; Traumlevel: Gluehkaefer sind Lichtkugeln
 cmp #6
 bne :+
 lda #0
 sta oT,x
 jsr orbat
:"""+P['SPAWN'][j:]
P['HURT']=P['HURT'].replace("hu6: jsr boom","hu6: jsr pwkill\n jsr boom");assert 'pwkill' in P['HURT']
P['BOSS']=g("boss: inc bAg","bdraw: ; 6 Teile").replace(" inc bAh\n"," nop\n")
for a,b in ((" cmp #2\n beq ba2\n"," cmp #2\n beq ba2\n cmp #3\n beq *+5\n jmp bneu\n"),("bs2: lda bAg\n","bs2: lda stage\n cmp #7           ; Spiegelbild bewegt sich selbst\n beq bs4\n lda bAg\n"),(" sta bY\n ; Angriffe"," sta bY\nbs4: ; Angriffe")):
    assert a in P['BOSS'],a;P['BOSS']=P['BOSS'].replace(a,b,1)
P['BHIT']=g("bosshit: sta t2","bdie: ; Boss")
P['BHIT']=P['BHIT'].replace(' sta bHP\n lda #2\n sta state\n',' sta bHP\n lda bM\n cmp #1\n bne bh8\n jmp mdie\nbh8: lda #2\n sta state\n');assert 'mdie' in P['BHIT']
P['HITS']=(lambda h:h.replace(' lda #3\n jsr sfx\n',' inc orbC\n lda #3\n jsr sfx\n',1))(g("hits: ldx #9","ouch: lda #1"))
P['HITS']=P['HITS'].replace("hits: ldx #9 ","hits: ldx #NOBJ-1 ").replace("hi1n: dex\n bne hi1\n","hi1n: jsr nxsh\n bne hi1\n").replace("jsr bosshit","jsr xbhit").replace(" inc orbC\n"," inc orbC\n jsr orbtim\n",1);assert 'nxsh' in P['HITS'] and 'orbtim' in P['HITS'] and 'NOBJ-1' in P['HITS']
P['HURT']=P['HURT'].replace("hurt: lda oH,x","hurt: lda oT,x\n cmp #22          ; Hindernis haelt alles aus\n bne hur1\n lda #1\n jmp sfx\nhur1: lda oH,x",1);assert 'hur1' in P['HURT']
P['HITS']=P['HITS'].replace(" cmp #5\n beq hiorb\n"," cmp #5\n beq hiorb\n cmp #6\n beq hipow\n").replace("hiorb: lda #0","hipow: lda #0\n sta oT,x\n txa\n pha\n jsr powget\n pla\n tax\n jmp hi7\nhiorb: lda #0",1);assert 'hipow: ' in P['HITS']
s=open('play.in').read()
for k,v in P.items(): s=s.replace('@'+k+'@',v)
s=s.replace("lda #37\n","lda #37\n")
open('play.s','w').write(s)
e=open('ext.in').read()
for k,v in P.items(): e=e.replace('@'+k+'@',v)
open('ext.s','w').write(e)
