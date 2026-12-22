# sprites: 1 = black ($D025), 2 = own colour, 3 = white ($D026)
from PIL import Image, ImageDraw
import math, random
S=8
K,C,W=1,2,3
BAY=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
class Cv:
    def __init__(s,w=24,h=21): s.w,s.h=w,h; s.im=Image.new('L',(w*S,h*S),0); s.d=ImageDraw.Draw(s.im)
    def p(s,pts,c): s.d.polygon([(x*S,y*S) for x,y in pts],fill=c); return s
    def e(s,x,y,rx,ry,c): s.d.ellipse([(x-rx)*S,(y-ry)*S,(x+rx)*S-1,(y+ry)*S-1],fill=c); return s
    def l(s,pts,c,w=2):
        s.d.line([(x*S,y*S) for x,y in pts],fill=c,width=max(1,int(w*S)))
        if w>1.5:
            for x,y in pts: s.e(x,y,w/2,w/2,c)
        return s
    def limb(s,pts,r0,r1,c):
        n=len(pts)-1
        for i in range(n):
            (x0,y0),(x1,y1)=pts[i],pts[i+1]
            for k in range(25):
                t=k/24; r=r0+(r1-r0)*(i+t)/n; s.e(x0+(x1-x0)*t,y0+(y1-y0)*t,r,r,c)
        return s
    def mir(s):
        l=s.im.crop((0,0,s.w*S//2,s.h*S)); s.im.paste(l.transpose(Image.FLIP_LEFT_RIGHT),(s.w*S//2,0)); s.d=ImageDraw.Draw(s.im); return s
    def rot(s,a): s.im=s.im.rotate(a,Image.NEAREST); s.d=ImageDraw.Draw(s.im); return s
    def grid(s,outline=True,dark=None):
        px=s.im.load(); g=[]
        for y in range(s.h):
            r=[]
            for x in range(s.w//2):
                n=[0]*4
                for j in range(0,S,2):
                    for i in range(0,2*S,2): n[px[x*2*S+i,y*S+j]]+=1
                T=S*S//2
                v=0 if n[0]>T*.55 else max((1,2,3),key=lambda k:n[k]*(1.3 if k==3 else 1))
                if v==2 and dark:
                    if dark(x*2+1,y+.5)*16>BAY[y&3][x&3]+.5: v=1
                r.append(v)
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
spr=[];names={};frames={}
def add(name,g):
    names.setdefault(name,len(spr)); frames[name]=frames.get(name,0)+1; spr.extend(split(g))
# ---- hand-set pixels: . k(black) o(own) w(white)
def asc(rows): 
    r=[[" .kow".index(ch)-1 for ch in q.ljust(12,".")] for q in rows.split()]
    return [[0]*12 for _ in range((21-len(r))//2)]+r+[[0]*12 for _ in range(21-len(r)-(21-len(r))//2)]
# ---- moth (left half, mirrored)
MO="""..w... ...w.. kkk.w. kwwkkw kowwko koowwo kookwo kokwko kkwwko kokkow koooow .kooow ..kkkw .kookw kowokw kowwko kookko kok.kw kk..ko k....k"""
def moth(cols,tilt):
    r=[]
    for n,q in enumerate(MO.split()):
        h=''.join('.' if c<0 else q[c] for c in (cols if n>1 else range(6))); r.append(h+h[::-1])
    g=asc(' '.join(r))
    if tilt:
        o=[[0]*12 for _ in range(21)]
        for y in range(21):
            for x in range(12):
                Y=y+int((x-5.5)*.75+(100))-100; X=x
                if 0<=Y<21: o[y][X]=g[Y][x]
        g=o
    return g
for tilt in (0,1):
    for cols in ((0,1,2,3,4,5),(-1,0,1,3,4,5),(-1,-1,0,1,4,5),(-1,0,1,3,4,5)): add('MOTH',moth(cols,tilt))
# ---- gnat
for i in range(2):
    c=Cv(); y=[2,7][i]
    c.p([(13,11),(9,y),(14,y-1.5),(16,8)],W); c.p([(14,11),(17,y),(23,y),(18,10)],W); c.l([(13,11),(12,y+1)],C,.8)
    c.limb([(10,12),(16,12.6),(22.4,15)],2.4,.8,C); 
    for x in (15,18.6): c.l([(x,10),(x,16)],K,1)
    c.e(6.6,11.6,3.3,2.7,C); c.e(5.8,11,2,1.5,W); c.e(5,11.2,.9,.8,K); c.l([(4,13),(.6,17.4)],C,1.1)
    for x,f in ((9,6),(13,11),(17,17)): c.l([(x,13),(f+2,16.4),(f,20)],K,1.2)
    add('GNAT',c.grid())
# ---- firefly is added later in the documented order
def bat(i):
    a=[-7.5,-2,5.5,-2][i]; c=Cv()
    c.p([(11,7.5),(6.5,7+a*.9),(3.6,6.5+a),(-.4,11+a*1.05),(2,12.6+a*.7),(3,15+a*.5),(5.4,12.8+a*.3),(7,16.6),(9,14),(11,15)],C)
    c.l([(11,8.6),(5.4,8+a*.95),(.6,11+a)],W,1.1); c.l([(5.4,8.4+a*.95),(4,13+a*.5)],K,1); c.l([(6,8.6+a*.8),(7.4,14.6)],K,1)
    c.e(12,11.6,3.7,5,C); c.p([(8.2,8.6),(8,1.8),(12,6.6)],C); c.p([(9,6.4),(8.8,3.6),(10.6,6)],K)
    c.mir(); c.e(9.9,9.4,1.5,1.5,W); c.e(14.1,9.4,1.5,1.5,W); c.p([(9.4,12.2),(14.6,12.2),(12,15)],K); c.p([(9.6,12),(11.4,12),(10.6,14.4)],W); c.p([(12.6,12),(14.4,12),(13.4,14.4)],W)
    c.l([(10,16.4),(9.4,18.6)],C,1.2); c.l([(14,16.4),(14.6,18.6)],C,1.2); return c
for i in range(4): add('BAT',bat(i).grid())
# ---- wasp
WB="""..kkkookokk. .koookokokok koowkkokokok kowwkkokokok kokwkokokokk .kookkokokok ..kkkkkokokk ..k.k.kkkok. .k..k.k.kkkw .k..k..k..kw ..k..k..k..w"""
add('WASP',asc(".....ww..ww. ....wwwkwww. ....wwwkwww. ...kwwwkww.. .w..kwwkwk.. ..w.kkwkkk.. "+WB))
add('WASP',asc("............ ............ ............ ......wwwwww .w..wwwwwww. ..w.kwwwwkk. "+WB))
# ---- wisp
for i in range(3):
    c=Cv(); k=i-1
    c.p([(12+k*3,.2),(15,4),(14+k,5),(19,3+i),(18.4,7),(20.6,10),(19,15),(15,16+i%2*2),(12.6,20.4),(10.6,17),(7,18.4-i%2*2),(5,14),(3.4,10),(5.4,7),(4.6,4-k),(9,5)],C)
    c.e(12,11,5.6,5.4,W); c.e(9.4,10.4,1.7,2.4,K); c.e(14.6,10.4,1.7,2.4,K); c.e(12,14.8,1.6,1.2+.4*i,K); c.l([(12+k*2.4,2),(12,5)],W,1.2)
    add('WISP',c.grid())
# ---- beetle
for i in range(2):
    c=Cv()
    for x in (9,14,19):
        s=(-1 if (x//5+i)%2 else 1)*1.6; c.l([(x,14),(x+s,17),(x+s*2-1,20.4)],K,1.7)
    c.e(14.6,10.4,8.8,7,C); c.p([(5,13),(24,13),(22,16.4),(8,16.4)],K); c.l([(13,3.8),(15.6,8),(16,13)],K,1.2)
    c.e(12,6.6,2.8,1.4,W); c.e(18.6,7.6,1.8,1.2,W); c.e(17.6,11,1.4,1,K); c.e(11.4,10.6,1.4,1,K)
    c.e(4.6,12,3.8,3.4,C); c.e(3.6,11,1.7,1.4,W); c.limb([(3,9),(2,5),(5,2)],1.3,.8,C); c.limb([(2,14),(-.4,12)],1.1,.7,C)
    add('BEET',c.grid(True,lambda x,y:max(0,(y-9)*.12)))
# ---- firefly
for i in range(2):
    c=Cv(); y=[1,6][i]
    c.p([(11,9),(8,y),(12,y-1),(14,8)],K); c.p([(12,9),(13,y),(20,y),(15,9)],W)
    c.limb([(8,10.6),(12,10.6)],2.3,2.2,K); c.l([(8,9.4),(12,9.2)],C,1.2)
    r=5.6-i*.7; c.e(17,12.6,r,r*.94,C); c.e(17,12.6,r*.66,r*.62,W); c.e(5.8,10.4,2.6,2.2,C); c.e(5,9.8,1.4,1.2,W); c.l([(5,8.4),(2.4,4.6)],K,1.2)
    add('GLOW',c.grid())
# ---- thief moth: side view, carries the stolen spark in its hooks
TH="""........kkkk ......kkoook .w...koookok ..w.kookoook ...wkookkook ..kkkoookook .kookookoook kwwkookoook. kwkkoooookk. .kookooook.. ..kkookkkk.. w.k.koookook .wwkkokookok k.k.kkookook kwwkk.kooook wwwwk.kkook. wwwwk...kk.. kwwk........""".split()
add('THIEF',asc(' '.join(TH)))
T2=[list(q) for q in TH]
for y in range(9):
    for x in range(5,12): T2[y][x]=TH[y-3][x] if y>=3 else '.'
add('THIEF',asc(' '.join(''.join(q) for q in T2)))
# ---- eye bat: a single giant eye with wings
for i in range(2):
    a=[-6,4][i]; c=Cv()
    c.p([(9,9),(5,6+a),(2,5+a),(-.4,10+a),(2.4,11+a*.6),(4,14+a*.4),(6,12.4),(9,14)],C); c.l([(8,9.6),(4.4,7+a),(.6,9+a)],K,1.1)
    c.p([(7,6),(6.4,.6),(11,4)],C); c.mir(); c.e(12,10.6,6.9,6.6,C); c.e(12,10.4,5.6,4.9,W); c.e(10.8,10.6,2.4,3.2,C); c.e(10.6,10.6,1.2,2.8,K)
    for x in (9,12,15): c.l([(x,16.4),(x-.4,19)],W,1.3)
    add('EYEB',c.grid())
# ---- explosion
random.seed(4)
for i in range(6):
    c=Cv(); 
    if i<3:
        r=[4.4,7.6,9.8][i]; pts=[]
        for k in range(18):
            a=k*math.tau/18+i*.2; q=r*(1.12 if k%2 else .72); pts.append((12+math.cos(a)*q*1.1,10.5+math.sin(a)*q))
        c.p(pts,C); c.p([(12+(x-12)*.66,10.5+(y-10.5)*.66) for x,y in pts],W)
        if i==2: c.e(12,10.5,3.4,2.8,C); c.e(12,10.5,1.8,1.5,0)
    else:
        n=13-i
        for k in range(n):
            a=k*math.tau/n+i*.35; j=random.uniform(.85,1.08); rr=[7,8.6,9.6][i-3]*j; q=[3,2,1.1][i-3]*random.uniform(.8,1.15)
            x,y=12+math.cos(a)*rr*1.08,10.5+math.sin(a)*rr*.9
            c.l([(x,y),(x-math.cos(a)*q*1.6,y-math.sin(a)*q*1.4)],C,q); c.e(x,y,q*1.15,q,C if k%3 else W)
            if i==3: c.e(x,y,q*.6,q*.5,W)
    add('EXPL',c.grid(i<4))
# ---- orb
for r in (3,4,5):
    c=Cv(); f=r-3
    for k in range(8):
        a=k*math.tau/8+f*.39; L=(r+4.4 if k%2==0 else r+2.4)+.2; c.l([(12,10.5),(12+math.cos(a)*L*1.1,10.5+math.sin(a)*L*.95)],C,1.3)
    c.e(12,10.5,r+1.8,r+.8,C); c.e(12,10.5,r,r-.8,W); add('ORB',c.grid())
# ---- owl eyes
for op in (9.8,6.4,3,.8):
    c=Cv()
    if op>1:
        c.e(12,10.5,11.6,op,C); c.e(12,10.5,9.4,op*.82,W)
        for k in range(16):
            a=k*math.tau/16; c.l([(12+math.cos(a)*5,10.5+math.sin(a)*min(op,5)*.6),(12+math.cos(a)*9,10.5+math.sin(a)*op*.78)],C,.9)
        c.e(12,10.5,6,min(op*.8,6),C); c.e(12,10.5,4.6,min(op*.72,4.8),K); c.e(9.6,8.4 if op>5 else 9.8,1.7,1.3,W)
    else: c.l([(1,9.6),(6,11.4),(12,12),(18,11.4),(23,9.6)],C,1.4)
    add('EYE',c.grid(False))
# ================= bosses 72x42
def boss(name,fn,n=3):
    for i in range(n):
        c=Cv(72,42); dk=fn(c,i); add(name,c.grid(True,dk))
def spider(c,i):
    j=[0,3,-2.4][i]
    legs=[((31,18),(21,3),(8,8),(3,19)),((29,20),(15,11),(5,17),(.6,31)),((29,24),(16,21),(8,29),(5,41)),((31,27),(22,28),(16,34),(17,41.6))]
    for k,L in enumerate(legs):
        d=j if k%2 else -j; P=[(x,y+d*[0,1,.7,.3][n]) for n,(x,y) in enumerate(L)]
        c.limb(P,2.7,1,C); c.l([(P[0][0],P[0][1]-1.2),(P[1][0],P[1][1]-1),(P[2][0]+.4,P[2][1]-1)],W,1)
        for a,b in ((1,2),(2,3)):
            for t in (.3,.6,.85):
                x=P[a][0]+(P[b][0]-P[a][0])*t; y=P[a][1]+(P[b][1]-P[a][1])*t; c.l([(x,y),(x-3,y-1.6)],C,.9)
        c.e(P[1][0],P[1][1],2.6,2.4,C); c.e(P[2][0],P[2][1],1.9,1.8,W)
    c.e(36,14,15,13.6,C)
    # death's head on the abdomen
    c.e(36,12,8,7,W); c.p([(31,16),(41,16),(39.6,21.4),(32.4,21.4)],W); c.e(32.6,12.6,2.7,2.7,K); c.p([(36,14.6),(34.4,17.6),(36,17.6)],K); c.l([(34,18.6),(34,21.4)],K,.9)
    c.l([(24,6),(27.4,9)],K,1.2); c.l([(22,12),(26.6,13)],K,1.2); c.l([(23.4,19),(27.6,18)],K,1.2)
    c.e(36,30.4,9.4,7.4,C); c.mir()
    for x,y,r in ((31.6,29,2.6),(40.4,29,2.6)): c.e(x,y,r,r*.95,W); c.e(x+(.7 if x<36 else -.7),y+.4,1,1,K)
    for x,y in ((35,25.6),(38,25.6),(28.4,26),(43.8,26),(34.8,32.4),(37.4,32.4)): c.e(x,y,1.1,1,W)
    o=[0,1.4,2.6][i]
    c.p([(29-o,34),(34.4,35),(33.4-o,41.8),(30-o,39)],W); c.p([(43+o,34),(37.6,35),(38.6+o,41.8),(42+o,39)],W); c.l([(31,35.4),(41,35.4)],K,1.2)
    return lambda x,y: (.55 if y>20 and y<24.6 and abs(x-36)<13 else max(0,.62-((x-36)**2/196+(y-10)**2/150)*-.0-1+((x-39)**2/170+(y-10)**2/130)*.62) if y<27 and abs(x-36)<15 else 0)
def kbat(c,i):
    a=[-9,0,8][i]
    T=[(33,13),(22,8+a),(12,4+a),(0.4,16+a),(5,19+a*.8),(7,28+a*.6),(12.6,23.6+a*.5),(16,32.6+a*.35),(21.4,27+a*.2),(26,35),(33,31)]
    c.p(T,C)
    for e in ((7,28+a*.6),(16,32.6+a*.35),(26,35)): c.l([(21,9+a),((21+e[0])/2-1.6,(9+a+e[1])/2),e],K,1.5)
    c.limb([(33,14.6),(21,8.6+a)],2.2,1.6,C); c.l([(33,13.4),(21,8+a),(12,4.8+a),(1.6,15.6+a)],W,1.4); c.p([(20,9+a),(17.6,3+a),(23,6.4+a)],W)
    c.e(36,25,9,13.4,C); c.e(36,14.4,9.4,8.4,C); c.p([(26.6,14),(22.4,-1),(28,1.4),(35,8)],C); c.p([(27.4,10),(25,2.4),(31.4,8)],K)
    for y in (27,31,35): 
        for x in (31,34.4): c.l([(x-1,y),(x,y+2.4),(x+1,y)],W,.9)
    c.p([(29,37),(33,37),(32.4,41.6),(31.4,39.6),(30.4,41.6),(29.6,39.6),(28,41)],W); c.mir()
    for x in (31.4,40.6): c.e(x,13,3.3,2.9,W); c.e(x+(.9 if x<36 else -.9),13.6,1.3,1.6,K)
    c.l([(27,9),(34,12)],K,1.6); c.l([(45,9),(38,12)],K,1.6); c.p([(34,15),(38,15),(36,17.4)],K)
    m=[24,25.4,27][i]; c.p([(29,18.6),(43,18.6),(41,m),(36,m+1),(31,m)],K)
    for s in (-1,1): c.p([(36+s*6.4,18.4),(36+s*2.8,18.4),(36+s*4.2,24)],W); c.p([(36+s*4.4,m+.2),(36+s*2,m+.6),(36+s*3,m-2)],W)
    return lambda x,y:(.3+.02*(y-10-a*.6) if abs(x-36)>11 else max(0,(abs(x-36)-4)*.09)*(y>20))
def owl(c,i):
    a=[-8,0,7][i]
    c.p([(30,15),(18,8+a),(8,5+a),(.4,9+a),(2.6,12+a),(.4,15.6+a),(4,18+a),(2.4,22+a),(6.6,24+a*.9),(6,28+a*.8),(10.6,28.6+a*.7),(11,33+a*.5),(16.4,32+a*.4),(18,36+a*.2),(24,33.4),(30,35)],C)
    for r in range(4):
        for k in range(6):
            x=26-k*4+r*1.2; y=12+r*5.2+(k*.16)*a+[2,0,-1][i]*.2*k-k*.8
            if x>3+r*2.6: c.l([(x-2.2,y),(x-.4,y+3.2),(x+1.8,y+.6)],W if r==0 else K,1.1)
    c.l([(29,14),(18,8+a),(8,5+a),(1,9+a)],W,1.5)
    c.e(36,26,13.4,16,C); c.e(36,14,13,11,C); c.p([(24,14),(20.6,-.6),(27,2),(36,6)],C); c.p([(24.6,8),(23,2.4),(28,5)],K)
    for r in range(4):
        for x in range(27+(r&1)*2,36,4): c.l([(x-1.7,24+r*4),(x,27+r*4),(x+1.7,24+r*4)],W,1.1)
    c.e(29,13.6,7.4,7,K); c.e(29,13.6,6.5,6.2,W); c.l([(22,7),(30,8),(35,12.4)],K,2); c.l([(21,5.8),(30,6.6),(36,11)],W,1.2)
    c.mir()
    d=[0,-.8,.8][i]
    for x in (29.4,42.6):
        for k in range(12): 
            q=k*math.tau/12; c.l([(x+math.cos(q)*3.4,14+math.sin(q)*3.4),(x+math.cos(q)*5.2,14+math.sin(q)*5)],C,.8)
        c.e(x+d,14.2,3.3,3.6,K); c.e(x+d-1.2,12.6,1.2,1,W)
    c.p([(33,16),(39,16),(38,21),(36,25.6),(34,21)],K); c.p([(34.2,16.4),(37.4,16.4),(36,23)],C); c.l([(35.4,17),(35.8,20)],W,1)
    for x in (28,32,40,44): c.p([(x-1.6,38),(x+1.6,38),(x,42)],W)
    return lambda x,y:(.22+max(0,(y-16-a)*.022) if abs(x-36)>13 else max(0,(abs(x-36)-7)*.07)*(y>22))
def dark(c,i):
    a=[0,6,12][i]; q=lambda x:36-(36-x)*(1-a*.03)
    P=lambda pts:[(q(x),y+a*.25*(36-x)/36) for x,y in pts]
    c.p(P([(34,19),(28,8),(18,1.6),(7,0),(.4,1),(2.6,5),(.8,8),(3.4,11),(1.6,15),(6,17),(6.4,21),(11,21),(14,25),(20,23.4),(34,25)]),C)
    c.p(P([(34,22),(20,23.6),(11,26),(9,30),(11.6,32),(9.6,35.6),(14,36),(13,41.6),(18,38),(21.4,41),(24,36.6),(28,38),(34,30)]),C)
    for e in ((3,2),(3,9),(5,16),(13,23.6)): c.l(P([(33,20),((33+e[0])/2,(20+e[1])/2-2),e]),K,1.2)
    for e in ((10,31),(14,39),(22,39)): c.l(P([(33,24),e]),K,1.2)
    c.l(P([(34,18),(28,8),(18,1.8),(7,.8),(1,1.6)]),W,1.5); c.l(P([(3,4),(4.4,8),(5,11.6),(5,14)]),W,1.1)
    # eye spots
    for x,y,r in ((15,11,6),(20.4,31,4)):
        (X,Y),=P([(x,y)]); k=1-a*.03; c.e(X,Y,r*k,r*.86,K); c.e(X,Y,(r-1.2)*k,(r-1.2)*.86,W); c.e(X,Y,(r-2.6)*k,(r-2.6)*.9,C); c.e(X,Y,(r-4)*k+.9,(r-4)*.9+1.4,K)
    for k in range(7):  # feathered antennae
        t=k/6; x=33.6-t*12; y=9-t*8.4+t*t*3; 
        if k: c.l([(x0,y0),(x,y)],W,1.2); c.l([(x,y),(x-.6,y+3)],W,.8)
        x0,y0=x,y
    c.limb([(36,16),(36,24),(36,39)],6,1.8,K); c.e(36,12.4,6,5,K); c.limb([(31.4,17),(32.2,24)],1.2,.8,C)
    for y in (23,27,31,35): c.l([(33.4+(y-23)*.12,y),(36,y+1.4)],C,1.2)
    c.p([(30.4,10),(35,12.6),(31.6,14.6)],W); c.mir()
    c.l([(32,17),(34,18.6),(36,17.4),(38,18.6),(40,17)],W,1.1)
    return lambda x,y:min(.7,.15+max(0,(abs(x-36)-8)*.012)+(.18 if y>25 else 0))
for n,f in (('SPID',spider),('KBAT',kbat),('OWL',owl),('DARK',dark)): boss(n,f)
SUGG=dict(MOTH=7,GNAT=5,BAT=4,WASP=8,WISP=3,BEET=2,GLOW=13,THIEF=10,EYEB=14,EXPL=8,ORB=7,EYE=7,SPID=2,KBAT=4,OWL=8,DARK=6)
assert len(spr)<=112,len(spr)
