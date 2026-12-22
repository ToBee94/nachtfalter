# test harness: takes the needed routines from the engine source
import re
m=open('../src/main.s').read(); p=open('../src/old_game.s').read(); q=open('../src/play.in').read()
def g(o,a,b): i=o.index(a); return o[i:o.index(b,i+1)]
s=open('h_head.inc').read()
s+=g(m,"irq: sta ia\n","irqy: lda bY")
s+="irqs=irqx\nirqy=irqx\nirqp=irqx\n"+g(m,"irqb: lda #0","nbit:").replace("lda #30","lda #50")
s+=g(m,"plot: ldy py","; ---- Funken\n").replace(" sbc sc2,y\n"," sbc sc2,y\n")
s+=g(m,"parts: ldx #NP-1","; ---- Wetter")
s+=g(m,"swobj: ldx #29","; ------------------------------------------------------------ Licht")
s+=g(m,"input: lda joy","fired: lda")
s+=g(m,"random: lda rnd",".include \"play.s\"")
s+=g(p,"; Richtung von t0,t1 zum Falter","; Kugel ab t0,t1")
s+=g(p,"; Kugel ab t0,t1","boom: lda #3").replace("#P_EBUL","#0").replace("sta oUl,y","sta oUl,y")
s+=open('../src/sintab.inc').read()
open('harness.s','w').write(s)
