from PIL import Image, ImageDraw
import math, random
PAL=[0,0xffffff,0x813338,0x75cec8,0x8e3c97,0x56ac4d,0x2e2c9b,0xedf171,0x8e5029,0x553800,0xc46c71,0x4a4a4a,0x7b7b7b,0xa9ff9f,0x706deb,0xb2b2b2]
rgb=lambda c:(PAL[c]>>16,PAL[c]>>8&255,PAL[c]&255)
S=4
K,C,W=1,2,3   # schwarz / eigen / weiss  (bitpaare 01,10,11)
class Cv:
    def __init__(s,w=24,h=21): s.w,s.h=w,h; s.im=Image.new('L',(w*S,h*S),0); s.d=ImageDraw.Draw(s.im)
    def p(s,pts,c): s.d.polygon([(x*S,y*S) for x,y in pts],fill=c); return s
    def e(s,x,y,rx,ry,c): s.d.ellipse([(x-rx)*S,(y-ry)*S,(x+rx)*S-1,(y+ry)*S-1],fill=c); return s
    def l(s,pts,c,w=2): s.d.line([(x*S,y*S) for x,y in pts],fill=c,width=int(w*S)); return s
    def mir(s):
        l=s.im.crop((0,0,s.w*S//2,s.h*S)); s.im.paste(l.transpose(Image.FLIP_LEFT_RIGHT),(s.w*S//2,0)); s.d=ImageDraw.Draw(s.im); return s
    def grid(s,outline=True):
        g=[]
        px=s.im.load()
        for y in range(s.h):
            r=[]
            for x in range(s.w//2):
                n=[0]*4
                for j in range(S):
                    for i in range(2*S): n[px[x*2*S+i,y*S+j]]+=1
                r.append(0 if n[0]>S*S*2*.55 else max((1,2,3),key=lambda k:n[k]*(1.25 if k==3 else 1)))
            g.append(r)
        if outline:
            o=[r[:] for r in g]
            for y in range(s.h):
                for x in range(s.w//2):
                    if g[y][x]==0 and any(0<=y+b<s.h and 0<=x+a<s.w//2 and g[y+b][x+a]>1 for a,b in((1,0),(-1,0),(0,1),(0,-1))): o[y][x]=1
            g=o
        return g
def split(g):
    out=[]
    for sy in range(0,len(g),21):
        for sx in range(0,len(g[0]),12):
            b=[]
            for y in range(21):
                r=g[sy+y][sx:sx+12]
                for k in range(0,12,4): b.append(r[k]<<6|r[k+1]<<4|r[k+2]<<2|r[k+3])
            out.append(bytes(b+[0]))
    return out
spr=[];names={}
def add(name,g):
    names.setdefault(name,len(spr)); spr.extend(split(g))
# --- Falter
for up in (0,1,2,3):
    c=Cv(); w=[1,.72,.42,.72][up]; q=lambda x:12-(12-x)*w
    P=lambda pts:[(q(x),y) for x,y in pts]
    c.p(P([(11,11),(7,3),(1,0),(-1,3),(1,10),(6,13),(11,13)]),C)
    c.p(P([(11,12),(4,13),(2,17),(5,20.5),(9,18),(11,15)]),C)
    c.l(P([(2,2.5),(1.5,8.5)]),W,2.4); c.l(P([(4,16),(6,18.5)]),W,1.6)
    if up<2 or up==3: c.e(q(6),7,1.9*w,1.7,K)
    c.mir(); c.e(12,12,2.2,7,W); c.e(12,6.5,2.4,2.4,C); c.l([(10,4),(7.5,.8)],W,1.5); c.l([(14,4),(16.5,.8)],W,1.5)
    c.l([(10,12.5),(14,12.5)],K,1.2); c.l([(10,15.5),(14,15.5)],K,1.2)
    add('MOTH',c.grid())
for i in range(2):
    c=Cv(); c.e(14,10.5,7-i,2,C); c.e(16+i,10.5,5,1.2,W); add('SHOT',c.grid(False))
for i in range(2):
    c=Cv(); c.e(12,10.5,5,4,C); c.e(12,10.5,2.6-i*.6+0.4,2,W); add('EBUL',c.grid())
for r in (3,4,5,4):
    c=Cv(); 
    c.l([(12,10.5-r-3),(12,10.5+r+3)],C,2); c.l([(12-r*1.6-2,10.5),(12+r*1.6+2,10.5)],C,1.2)
    c.e(12,10.5,r+1.5,r,C); c.e(12,10.5,r-.5,r-1.5,W); add('ORB',c.grid())
# --- Muecke
for i in range(2):
    c=Cv(); y=[4,8][i]
    c.p([(13,11),(8,y-2),(19,y-3)],W); c.e(14,12,6,1.8,C); c.e(7,12,2.6,2.2,C); c.e(6,11.6,1,.8,W)
    c.l([(5,13),(1,17)],K,1.3); c.l([(12,13),(10,18)],K,1.3); c.l([(17,13),(18,18)],K,1.3); add('GNAT',c.grid())
# --- Leuchtkaefer
for i in range(2):
    c=Cv(); y=[3,7][i]; c.p([(12,10),(9,y),(17,y)],W); c.e(8,11,4,2.6,C); c.e(16,12,4.6,4,W); c.e(16,12,2.6,2.2,C); c.e(6,10.6,1,.8,K); add('GLOW',c.grid())
# --- Fledermaus
for i in range(4):
    a=[-7,-2,5,-2][i]; c=Cv()
    c.p([(11,8),(6,8+a),(0,10+a*1.1),(3,13+a*.6),(5,12+a*.4),(8,15),(11,14)],C)
    c.l([(11,9),(6,8.5+a),(1,10+a)],W,1)
    c.e(12,11,3.4,4.6,C); c.p([(9,8),(9,3),(12,7)],C)
    c.mir(); c.e(10.2,9.5,1.1,1,W); c.e(14.2,9.5,1.1,1,W); c.p([(10,13),(14,13),(12,16)],W); add('BAT',c.grid())
# --- Wespe
for i in range(2):
    c=Cv(); y=[1,5][i]
    c.p([(11,9),(12,y),(19,y+1),(15,10)],W); c.e(16,12,7,3.6,C)
    for x in (13,17,20.6): c.l([(x,8.5),(x,15.5)],K,1.7)
    c.e(7.5,11,3.6,3.2,C); c.e(6,10.4,1.6,1.4,W); c.p([(22,11),(24,14),(20,14)],W); c.l([(6,8),(3,4)],K,1.2); add('WASP',c.grid())
# --- Irrlicht
for i in range(3):
    c=Cv(); c.e(12,8,8,7,C); c.p([(4,8),(20,8),(20,13),(4,13)],C); c.e(9,5.5,3,2,W)
    for k in range(4): 
        x=6+k*4; c.p([(x-2,12),(x+2,12),(x+(i-1)*1.5,17+((k+i)&1)*3)],C)
    c.e(8.5,9.5,1.6,2,K); c.e(15.5,9.5,1.6,2,K); add('WISP',c.grid())
# --- Kaefer
for i in range(2):
    c=Cv(); c.e(14,10,9.5,7.5,C); c.e(12,6.5,5,2,W); c.l([(5,12),(23,12)],K,1.2); c.l([(14,3),(16,12)],K,1.4)
    c.e(4.5,11.5,4,3.6,C); c.e(3.4,10.5,1.4,1.2,W); c.l([(2,8),(1,4)],K,1.4)
    for x in(8,14,19): c.l([(x,16),(x+(-2 if (i+x)%2 else 2),20)],K,1.6)
    add('BEET',c.grid())
# --- Explosion
random.seed(4)
for i in range(6):
    c=Cv(); r=[4,7,9.5,10,10,10][i]
    if i<3: c.e(12,10.5,r,r*.95,C); c.e(12,10.5,r*.65,r*.6,W)
    if i==2: c.e(12,10.5,3.4,3,0)
    if i>2:
        for k in range(14-i):
            a=k*6.283/(14-i)+i*.3; rr=[0,0,0,7,8.6,9.6][i]; q=[0,0,0,2.7,1.9,1.1][i]
            c.e(12+math.cos(a)*rr,10.5+math.sin(a)*rr*.93,q*1.2,q,W if k%3==0 else C)
    add('EXPL',c.grid(i<3))
# --- Eulenaugen (Intro)
for op in (9.5,6,3,0.7):
    c=Cv(); 
    if op>1: c.e(12,10.5,10.5,op,C); c.e(12,10.5,5.5,min(op,6),K); c.e(9.5,8.5 if op>5 else 10,1.6,1.4,W)
    else: c.e(12,10.5,10.5,1,C)
    add('EYE',c.grid(False))
# --- Bosse 72x42
def boss(name,fn,n):
    for i in range(n):
        c=Cv(72,42); fn(c,i); add(name,c.grid())
def spider(c,i):
    j=[0,2.5][i]
    for k,(kx,ky,fx,fy) in enumerate([(20,4,7,16),(16,12,1,27),(17,24,3,38),(22,30,14,41)]):
        d=j if k%2 else -j
        c.l([(32,20),(kx,ky+d),(fx,fy+d*.6)],C,3.4); c.l([(30,18),(kx,ky-1+d)],W,1)
    c.e(36,17,14,13,C); c.p([(36,8),(29,17),(36,26)],W); c.p([(36,12),(32,17),(36,22)],K); c.e(36,33,8,7,C); c.mir()
    for x in(31,41): c.e(x,32,2.4,2,W)
    for x in(34.6,38): c.e(x,35.5,1.2,1.1,W)
    c.p([(31,38),(35,38),(33,42)],W); c.p([(38,38),(42,38),(40,42)],W)
def bat(c,i):
    a=[-9,0,9][i]
    c.p([(33,12),(22,8+a),(8,7+a),(0,17+a),(6,20+a*.7),(9,28+a*.5),(15,23+a*.4),(20,31+a*.2),(25,27),(33,33)],C)
    c.l([(32,14),(20,9+a),(3,16+a)],W,1.6); c.l([(20,9+a),(9,27+a*.5)],K,1.4); c.l([(21,9+a),(20,30+a*.2)],K,1.4)
    c.e(36,22,8,15,C); c.p([(28,12),(26,0),(35,8)],C); c.p([(29.5,9),(28,4),(33,8)],W); c.mir()
    for x in(32,40): c.e(x,14,2.8,2.4,W); c.e(x+(.8 if x<36 else -.8),14.6,1.1,1.1,K)
    c.p([(30,21),(42,21),(39,27),(33,27)],K); c.p([(31,21),(34.5,21),(33,26)],W); c.p([(37.5,21),(41,21),(39,26)],W)
def owl(c,i):
    a=[-8,0,7][i]
    c.p([(28,14),(14,8+a),(1,12+a),(4,18+a),(3,23+a),(9,24+a*.8),(9,30+a*.5),(17,30+a*.3),(20,35),(30,34)],C)
    for k in range(3): c.l([(26-k*1,18+k*5),(8+k*3,14+a+k*6)],W if k==0 else K,1.4)
    c.e(36,24,13,17,C); c.p([(24,12),(23,0),(35,8)],C)
    for r in range(3): c.l([(28+r,27+r*4),(32,30+r*4),(36,27+r*4)],W,1.4)
    c.e(30,13,6.5,6,W); c.e(30.5,13,3.6,3.6,K); c.mir()
    c.e(29.5,12,1.4,1.2,C); c.e(40.5,12,1.4,1.2,C); c.p([(33,16),(39,16),(36,23)],K); c.l([(28,41),(33,41)],W,2); c.l([(39,41),(44,41)],W,2)
def dark(c,i):
    a=[0,5,10][i]
    c.p([(34,18),(24,2+a*.6),(3+a,0+a*.4),(1+a,12),(12+a*.6,22),(34,24)],C); c.p([(34,22),(14+a*.7,24),(9+a,36),(20+a*.3,42),(33,30)],C)
    c.l([(33,18),(4+a,2+a*.4)],W,1.4)
    c.e(16+a*.7,11+a*.2,5-a*.25,4.4,W); c.e(16+a*.7,11+a*.2,2.8-a*.12,2.4,K); c.e(20+a*.5,32,3,3,W); c.e(20+a*.5,32,1.4,1.4,K)
    c.e(36,22,4.4,15,C); c.l([(35,9),(30,2),(26,1)],W,1.4); c.mir()
    for y in(20,25,30): c.l([(32,y),(40,y)],K,1.3)
    c.e(33.6,11,1.7,1.7,W); c.e(38.6,11,1.7,1.7,W)
boss('SPID',spider,2);boss('KBAT',bat,3);boss('OWL',owl,3);boss('DARK',dark,3)
print('sprites',len(spr),names)
# ---------------- Zeichensaetze
def mcchar(g): return bytes(r[0]<<6|r[1]<<4|r[2]<<2|r[3] for r in g)
def tiles(img,W_,H_,cs,limit=256):
    m=[]
    for r in range(H_):
        for c in range(W_):
            b=mcchar([img[r*8+y][c*4:c*4+4] for y in range(8)])
            if b not in cs: cs.append(b)
            m.append(cs.index(b))
    assert len(cs)<=limit,len(cs)
    return bytes(m)
random.seed(11)
PW=256 # 64 Spalten x 4 mc-pixel
def blank(h): return [[0]*PW for _ in range(h)]
def put(im,x,y,v):
    if 1<=y<len(im): im[y][x%PW]=v
def per(x,seedamps): return sum(a*math.sin(2*math.pi*(x*f/PW)+p) for f,a,p in seedamps)
# Berge: 5 Reihen
M=blank(40)
def ridge(x):
    best=99
    for cx,h,s in PEAKS:
        d=min(abs(x-cx),PW-abs(x-cx)); best=min(best,h+d*s)
    return best+per(x,[(23,1.2,0),(41,.8,1),(67,.6,2)])
PEAKS=[(16,8,.62),(46,17,.5),(80,3,.7),(104,14,.6),(140,9,.55),(172,20,.5),(200,5,.66),(230,15,.55)]
for x in range(PW):
    h=int(max(2,min(34,ridge(x)))); cx=min(PEAKS,key=lambda p:p[1]+min(abs(x-p[0]),PW-abs(x-p[0]))*p[2])
    dx=(x-cx[0]+PW//2)%PW-PW//2
    for y in range(h,40):
        v=1; dp=y-h
        if -15<dx<0+math.sin(y*.9)*2 and dp<13 and (dp<5 or (x+y)&1): v=2
        if dp<4 and cx[1]<12 and h<17 and (dx<=0 or dp<2): v=3
        if y>36: v=1
        put(M,x,y,v)
# Wald: 6 Reihen
F=blank(48)
def pine(im,cx,top,bot,w,hl=2):
    for y in range(top,bot):
        t=(y-top)/(bot-top); tier=((y-top)%7)/7
        ww=int((.05+t*.95)*w*(.55+.45*tier)+.5)
        for x in range(cx-ww,cx+ww+1): put(im,x,y,hl if x==cx-ww and tier>.3 else 1)
for x in range(PW):
    h=int(34+per(x,[(3,3,0),(7,2,1),(29,1,2)]))
    for y in range(h,48): put(F,x,y,1)
x=4
while x<PW-3:
    pine(F,x,random.randint(3,20),44,random.randint(4,7)); x+=random.choice([7,9,11,14,18])
def dead(im,cx,top):
    for y in range(top,46):
        put(im,cx,y,1);put(im,cx+1,y,1)
        if y%2: put(im,cx-1,y,2) if y>30 else None
    for (sy,dx,n) in((top+4,1,8),(top+9,-1,9),(top+15,1,6)):
        for k in range(n): put(im,cx+dx*k,sy-k*2//3,1); put(im,cx+dx*k,sy-k*2//3+1,1)
for cx in (58,150,214): dead(F,cx,4)
# Huette mit Fenstern
for x in range(178,192):
    for y in range(26,46): put(F,x,y,1)
for k in range(11):
    for x in range(185-k,186+k): put(F,x,16+k,1 if x>185-k else 2)
for y in range(30,35):
    for x in(181,182,187,188): put(F,x,y,3)
for (a,b) in((12,37),(13,37),(98,39),(99,39),(130,40),(240,38),(241,38)): put(F,a,b,3)
# Boden: 5 Reihen
G=blank(40)
gh=[int(22+per(x,[(2,4,0),(5,2.5,1),(11,1,2)])) for x in range(PW)]
for x in range(PW):
    for y in range(gh[x],40):
        dp=y-gh[x]; v=1
        if dp==0 or (dp<3 and (x*7+y*3)%5<2): v=2
        if dp>5 and (x*13+y*29)%37==0: v=2
        put(G,x,y,v)
for x in range(0,PW):
    n=random.choice([0,0,2,3,5,7]); 
    for k in range(n): put(G,x+(k//4 if x%2 else -(k//4)),gh[x]-k,2 if k>1 else 1)
def shroom(cx,s):
    b=gh[cx%PW]
    for y in range(b-s*2,b+1): put(G,cx,y,2);put(G,cx+1,y,2)
    for k in range(s+1):
        w=int((s+1)*math.sqrt(max(0,1-((s-k)/(s+1))**2))+.6)
        for x in range(cx-w,cx+w+2): put(G,x,b-s*3+k,3 if (x+k)%4 else 1)
for cx,s in((10,3),(16,2),(72,4),(80,2),(125,3),(168,2),(173,4),(236,3)): shroom(cx,s)
def fern(cx,L):
    b=gh[cx%PW]
    for sgn in(-1,1):
        for k in range(L):
            yy=b-int(k*1.5-k*k*.07); put(G,cx+sgn*k,yy,1); put(G,cx+sgn*k,yy+1,1)
            if k%2: put(G,cx+sgn*k,yy+2,2);put(G,cx+sgn*k,yy-1,2)
for cx in(34,52,100,146,196,216): fern(cx,random.randint(9,13))
for px in range(88,120,8):  # Zaun
    b=gh[px]
    for y in range(b-13,b+2): put(G,px,y,1);put(G,px+1,y,1)
for x in range(86,116): put(G,x,gh[x]-10,1);put(G,x,gh[x]-5,1)
csB=[bytes(8),b"\x55"*8]; mapM=tiles(M,64,5,csB); csF=[bytes(8),b"\x55"*8]; mapF=tiles(F,64,6,csF)
csC=[bytes(8),b"\x55"*8]; mapG=tiles(G,64,5,csC)
print('charset B',len(csB),'C',len(csC),'F',len(csF))
# Font 5x7 -> 7x7 fett
FT={'A':"01110 10001 10001 11111 10001 10001 10001",'B':"11110 10001 10001 11110 10001 10001 11110",'C':"01111 10000 10000 10000 10000 10000 01111",'D':"11110 10001 10001 10001 10001 10001 11110",'E':"11111 10000 10000 11110 10000 10000 11111",'F':"11111 10000 10000 11110 10000 10000 10000",'G':"01111 10000 10000 10011 10001 10001 01111",'H':"10001 10001 10001 11111 10001 10001 10001",'I':"01110 00100 00100 00100 00100 00100 01110",'J':"00111 00010 00010 00010 00010 10010 01100",'K':"10001 10010 10100 11000 10100 10010 10001",'L':"10000 10000 10000 10000 10000 10000 11111",'M':"10001 11011 10101 10101 10001 10001 10001",'N':"10001 11001 10101 10011 10001 10001 10001",'O':"01110 10001 10001 10001 10001 10001 01110",'P':"11110 10001 10001 11110 10000 10000 10000",'Q':"01110 10001 10001 10001 10101 10010 01101",'R':"11110 10001 10001 11110 10100 10010 10001",'S':"01111 10000 10000 01110 00001 00001 11110",'T':"11111 00100 00100 00100 00100 00100 00100",'U':"10001 10001 10001 10001 10001 10001 01110",'V':"10001 10001 10001 10001 01010 01010 00100",'W':"10001 10001 10001 10101 10101 11011 10001",'X':"10001 01010 00100 00100 00100 01010 10001",'Y':"10001 10001 01010 00100 00100 00100 00100",'Z':"11111 00001 00010 00100 01000 10000 11111",
'0':"01110 10001 10011 10101 11001 10001 01110",'1':"00100 01100 00100 00100 00100 00100 01110",'2':"01110 10001 00001 00110 01000 10000 11111",'3':"11110 00001 00001 01110 00001 00001 11110",'4':"00010 00110 01010 10010 11111 00010 00010",'5':"11111 10000 11110 00001 00001 10001 01110",'6':"01110 10000 10000 11110 10001 10001 01110",'7':"11111 00001 00010 00100 00100 01000 01000",'8':"01110 10001 10001 01110 10001 10001 01110",'9':"01110 10001 10001 01111 00001 00001 01110",
'.':"0 0 0 0 0 01100 01100",',':"0 0 0 0 0 00100 01000",'!':"00100 00100 00100 00100 00100 0 00100",'-':"0 0 0 01110 0 0 0",':':"0 00100 0 0 0 00100 0",'?':"01110 10001 00010 00100 00100 0 00100",'=':"0 0 01110 0 01110 0 0",'+':"0 00100 00100 11111 00100 00100 0"}
ORDER=" ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,!-:?=+"
csA=[]
for ch in ORDER:
    b=[]
    if ch==' ': csA.append(bytes(8)); continue
    for r in FT[ch].split():
        v=int(r,2)<<2; b.append((v|v>>1)&0xff)
    csA.append(bytes(b+[0]))
def addA(b): csA.append(bytes(b)); return len(csA)-1
STAR=addA([0,0,0,8,0,0,0,0]); addA([0,0,16,56,16,0,0,0]); addA([0,2,0,0,0,0,32,0])
BAR=addA([0,0x7e,0x7e,0x7e,0x7e,0x7e,0x7e,0]); addA([0,0x7e,0x42,0x42,0x42,0x42,0x7e,0]); LIFE=addA([0,0x66,0xff,0xdb,0x7e,0x3c,0x66,0])
MOON=len(csA); csA+= [bytes(8)]*25
# Mondphasen 5x5
moons=b''
random.seed(3); craters=[(6,12,2.2),(13,8,1.6),(11,22,3),(5,26,1.6),(14,30,1.8),(8,33,1.2)]
for ph in range(5):
    im=[[0]*20 for _ in range(40)]
    for y in range(40):
        for x in range(20):
            X=(x+.5-10)/9.6; Y=(y+.5-20)/19.2
            if X*X+Y*Y<=1:
                edge=math.sqrt(1-Y*Y); lit = X > edge*(1-2*ph/4) if ph else False
                v=3 if lit else (2 if (x+y)&1 else 0)
                if lit:
                    for cx,cy,r in craters:
                        if (x-cx)**2*4+(y-cy)**2<(r*2)**2: v=1
                    if X*X+Y*Y>.86 and (x+y)&1: v=1
                im[y][x]=v
    for r in range(5):
        for c in range(5): moons+=mcchar([im[r*8+y][c*4:c*4+4] for y in range(8)])
# Logo NACHTFALTER 11 Buchstaben, je 12 hires-px -> 3 Zeichen, 4 Reihen
LW=33
from PIL import ImageFilter
def glyph(ch):
    # Strichmodell auf 12x32 (hires), Strichstaerke gross
    c=Cv(12,32); T=3.2
    P={'N':[[(2,31),(2,1)],[(2,2),(9,30)],[(9.4,31),(9.4,1)]],'A':[[(2,31),(2,12),(5.7,2),(9.4,12),(9.4,31)],[(2,20),(9,20)]],'C':[[(9.6,3),(4,3),(2,7),(2,25),(4,29),(9.6,29)]],'H':[[(2,1),(2,31)],[(9.4,1),(9.4,31)],[(2,16),(9,16)]],'T':[[(0,3),(11.4,3)],[(5.7,3),(5.7,31)]],'F':[[(2,31),(2,3),(10.5,3)],[(2,15),(8.5,15)]],'L':[[(2,1),(2,29),(10.5,29)]],'E':[[(10.5,3),(2,3),(2,29),(10.5,29)],[(2,16),(8.5,16)]],'R':[[(2,31),(2,3),(7.5,3),(9.4,6),(9.4,13),(7.5,16),(2,16)],[(5,16),(9.6,31)]]}
    for l in P[ch]: c.l(l,1,T)
    px=c.im.load()
    return [[1 if sum(px[x*S+i,y*S+j] for i in range(S) for j in range(S))>S*S*.45 else 0 for x in range(12)] for y in range(32)]
big=[[0]*(12*11) for _ in range(32)]
for i,ch in enumerate("NACHTFALTER"):
    g=glyph(ch)
    for y in range(32):
        for x in range(12): big[y][i*12+x]=g[y][x]
logo=[]
for r in range(4):
    row=[]
    while len(big[0])<33*8: [q.append(0) for q in big]
    for c in range(17):
        b=bytes(int(''.join(map(str,big[r*8+y][c*8:c*8+8])),2) for y in range(8))
        if b not in csA[STAR:] and any(b): csA.append(b)
        row.append((len(csA)-1-csA[::-1].index(b)) if any(b) else 0)
    logo.append(row)
print('charset A',len(csA),'logo',len(logo[0]))
if __name__=='__main__':
    open('sprA.bin','wb').write(b''.join(spr[:16])); open('sprB.bin','wb').write(b''.join(spr[16:]))
    pad=lambda cs:b''.join(cs).ljust(2048,b'\0')
    open('csA.bin','wb').write(pad(csA));open('csB.bin','wb').write(pad(csB));open('csC.bin','wb').write(pad(csC))
    open("csF.bin","wb").write(pad(csF))
    open('mapM.bin','wb').write(mapM);open('mapF.bin','wb').write(mapF);open('mapG.bin','wb').write(mapG);open('moon.bin','wb').write(moons)
    open('logo.bin','wb').write(bytes(sum(logo,[])))
    f=open('gfx.inc','w')
    for n,i in names.items(): f.write(f'P_{n} = {16+i if i<16 else 160+i-16}\n')
    f.write(f'C_STAR={STAR}\nC_BAR={BAR}\nC_LIFE={LIFE}\nC_MOON={MOON}\nLOGOW={len(logo[0])}\n')
    for i,ch in enumerate(ORDER): f.write(f'.charmap {ord(ch)}, {i}\n')
    assert len(spr)<=112
    # Vorschau
    N=len(spr);im=Image.new('RGB',(24*24,21*((N+23)//24)),(70,60,120));px=im.load()
    for n,b in enumerate(spr):
        for y in range(21):
            for x in range(12):
                v=b[y*3+x//4]>>(6-2*(x%4))&3
                if v:
                    for k in(0,1): px[(n%24)*24+x*2+k,n//24*21+y]=rgb({1:0,2:7 if n<16 else 10,3:1}[v])
    im.resize((im.width*3,im.height*3),0).save('sprites.png')
    pals=[(7,4,10,1),(4,6,14,7),(6,0,11,13)]
    im=Image.new('RGB',(512,128));px=im.load();o=0
    for I,pl in zip((M,F,G),pals):
        for y in range(len(I)):
            for x in range(PW):
                for k in(0,1): px[x*2+k,o+y]=rgb(pl[I[y][x]])
        o+=len(I)
    im.resize((1536,384),0).save('bg.png')
