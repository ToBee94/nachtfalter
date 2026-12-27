# Laternen der Karte -> lampen.bin: 0 dunkel, 1-2 brennt, 3 Boss dunkel, 4-5 Boss brennt, 6-7 Mond (Endkampf)
from spr import *
import os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
def lampe(c,an,i,boss):
    c.l([(12,-1),(12,2)],W,1.2);c.p([(6,5.6),(9,2),(15,2),(18,5.6)],C);c.p([(4.6,5.4),(19.4,5.4),(19.4,7),(4.6,7)],C)
    c.p([(6,7),(18,7),(19,17),(5,17)],W if an else K);c.p([(4.4,17),(19.6,17),(18,19.6),(6,19.6)],C)
    if boss:
        q=K if an else C
        c.e(12,11,4.6,3.8,C if an else C);c.p([(9.6,13),(14.4,13),(14,16.4),(10,16.4)],C)
        for x in(10.2,13.8):c.e(x,11.2,1.3,1.4,K)
        c.l([(12,14.6),(12,16.4)],K,.8)
    elif an:
        d=[-.8,.8][i];c.p([(12+d,7.8),(15,13),(13.6,16.4),(10.4,16.4),(9,13)],C);c.e(12,14.2,1.6,1.6,W)
    else: c.l([(12,13),(12,16)],C,1.2);c.l([(8,9),(7.4,14)],C,1)
    if not boss or an: c.l([(6.4,7),(5.6,17)],C,1.1);c.l([(17.6,7),(18.4,17)],C,1.1)
def mond(c,i):
    r=[8.6,9.4][i];c.e(12,10.5,r+1.6,r+.4,C);c.e(12,10.5,r,r-1,W);c.e(9,8,2,1.6,C);c.e(14.6,12.6,2.4,2,C);c.e(9.6,14,1.2,1,C)
    c.l([(13,2),(11,7),(14,10),(11,15),(13,19)],K,1.1)
o=[]
for a in((0,0,0),(1,0,0),(1,1,0),(0,0,1),(1,0,1),(1,1,1)): c=Cv();lampe(c,*a);o+=split(c.grid())
for i in(0,1): c=Cv();mond(c,i);o+=split(c.grid())
assert len(o)==8;open('lampen.bin','wb').write(b''.join(o))
