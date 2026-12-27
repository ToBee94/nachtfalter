#!/usr/bin/env python3
# NACHTFALTER ULTIMATE - all graphics are generated here (see API.md)
import math, random, os
import numpy as np
from bg import *
import spr as SP
from fontdata import FT
from welten import reef,clock,COL2
from neu import hoehle,wolken,COL3
os.chdir(os.path.dirname(os.path.abspath(__file__)))
# ------------------------------------------------------------------ sky 160x56
def moon_px(X,Y,cx,cy,r,phase):
    dx=(X*2+1-cx)/r; dy=(Y+.5-cy)/r; d=np.hypot(dx,dy); B=bay(X,Y); L=np.full(X.shape,1.0)
    for x,y,q,k in [(-.35,-.35,.3,.5),(.2,-.5,.2,.45),(-.1,.1,.34,.42),(.45,.25,.22,.5),(-.45,.45,.2,.4),(.1,.6,.17,.45),(.6,-.2,.13,.5),(-.7,.02,.12,.45),(.3,-.08,.1,.5)]:
        e=np.hypot(dx-x,dy-y); L-=k*np.clip((q-e)/q*2.2,0,1); L+=.35*((e>q)&(e<q+.09)&(dx-x+dy-y>0))
    L-=np.clip(d-.8,0,1)*1.6; term=np.sqrt(np.clip(1-dy*dy,0,1))*(1-2*phase); lit=np.clip((dx-term)/.22,0,1); v=L*lit
    m=np.where(v>.62+.3*(B-.5),3,np.where(v>.22+.3*(B-.5),1,0)); m=np.where((lit<=0)&(((X+Y)&1)==0),1,m); return d<=1,np.where((lit<=0)&(d>.94),1,m),d
def sky(cx,cy,r,phase,seed,clouds,nst=70):
    rnd=random.Random(seed); a=np.zeros((56,160),np.uint8); st=[]
    for _ in range(nst):
        x,y=rnd.randrange(2,158),int(rnd.random()**1.3*50)+1
        if math.hypot(x*2-cx,y-cy)<r+6: continue
        a[y,x]=3 if rnd.random()<.7 else 2
        if a[y,x]==3: st.append((x,y))
    for x,y in rnd.sample(st,4):
        if 2<x<157 and 2<y<53: a[y-1:y+2,x]=3; a[y,x-1:x+2]=3; a[y-2,x]=a[y+2,x]=2
    Y,X=np.mgrid[0:56,0:160]; B=bay(X,Y); disc,m,d=moon_px(X,Y,cx,cy,r,phase)
    a[(d>1)&(d<1.42)&(B<(1.42-d)*.75)&(a==0)]=2; a[disc]=m[disc]
    for (x,y,w,h,s2) in clouds:
        q=random.Random(s2); f=np.full(a.shape,-1.0)
        for k in range(int(w/7)):
            px=x+q.gauss(0,w*.3); ph=h*q.uniform(.45,1)*(1-abs(px-x)/(w*.95)); pr=q.uniform(7,15)
            if ph>0: f=np.maximum(f,1-((X*2-px)/pr)**2-((Y-y)/ph)**2)
        body=(f>0)&(Y<=y); top=body&~np.roll(body,1,0)
        dens=np.where(body,.95-(np.clip(y-Y,0,9)<2)*.45,0); a=np.where(body&(B<dens),2,np.where(body,0,a))
        a=np.where(top&(X*2>x-w*.5)&((X*3+Y)%5<4),3 if abs(x-cx)<r+70 else 2,a)
        for t in range(3):
            ww=w*q.uniform(.4,.8); wx=x+q.uniform(-.3,.3)*w; yy=y+1+t*2
            if yy<56: k=np.abs(np.arange(160)*2-wx)/ww; a[yy]=np.where((k<1)&(B[yy]<.75-k*.6),2,a[yy])
    return a.astype(np.uint8),[s for s in st if a[s[1],s[0]]==3][:24]
# ------------------------------------------------------------------ helpers for the bands
def hills(b,base,L,seed=0,rag=2,rim=.7):
    rnd=random.Random(seed)
    for x in range(W):
        t=int(base+per(x*2,L)+rnd.uniform(-rag,rag*.4))
        for y in range(max(1,t),b.h): b.a[y,x]=2 if (y==t and rnd.random()<rim) or (y-t<4 and (x*3+y*5)%7==0) else 1
def finish(b,solid=2):
    b.a[0]=b.bg
    if solid: b.a[-solid:]=1
def farpines(b,seed,n,snow=False,top=(6,18)):
    rnd=random.Random(seed)
    for k in range(n): x=(k+rnd.random()*.7)*1024/n; pine(b,x,rnd.uniform(*top),44,rnd.uniform(9,14),snow,haze=.55,seed=seed+k,rim=None)
def dusk():
    M=Band(40,0)
    for cx,t,w,s in((90,11,190,1),(330,9,170,2),(560,13,200,3),(800,8,190,4),(1000,14,150,5)): peak(M,cx,t,w,w,0,1,s,haze=.5,lit=.35)
    for cx,t,wl,wr,sn,s in((30,17,120,130,0,1),(180,8,110,130,4,2),(300,20,90,120,0,3),(470,5,120,150,6,4),(640,18,110,100,0,5),(760,14,90,120,0,6),(900,6,120,120,5,7)): peak(M,cx,t,wl,wr,sn,1,s)
    castle(M,655,28)
    F=Band(48,0); farpines(F,5,34); hills(F,36,[(3,2.5,0),(7,1.8,1),(17,1,2)],3)
    rnd=random.Random(9)
    for x in(60,92,120,310,345,372,520,548,690,716,742,890,915,1000): pine(F,x,rnd.uniform(3,17),43,rnd.uniform(15,22),seed=int(x))
    tree(F,215,2,44,10,4,face=True,lean=6,br=5); hut(F,440,43,.9); tree(F,622,4,44,6,8,lean=-8); tree(F,825,2,44,9,14,lean=10,br=5); tree(F,960,8,44,5,21,lean=-6)
    lantern(F,250,22,.9); lantern(F,866,24,.9); post(F,505,43,26,-1); post(F,784,43,27,1)
    for x,r in((150,7),(166,5),(652,8),(1015,5)): shroom(F,x,43,r,8+r*.4,cap=2)
    G=Ground(lambda x:23+per(x,[(2,3,0),(5,2,1),(11,.9,2)])); G.soil(5,1)
    G.fence(330,6); G.fence(860,5,18,16,3); post(G,300,G.y(300),19,1,1.15)
    for x,r,h,l in((60,11,15,3),(84,7,9,-2),(40,5,6,1),(560,13,16,-3),(588,8,10,2),(604,5,5,1),(780,9,12,2),(762,5,6,-1)): shroom(G,x,G.y(x),r,h,l,seed=2)
    for x,L in((130,17),(240,14),(480,18),(660,15),(735,12),(980,18)): G.fern(x,L)
    for x,h,c,l in((180,15,False,2),(204,14,True,-1),(690,14,True,2),(712,13,False,-2)): G.grave(x,h,c,l)
    for x,r in((20,8),(280,9),(520,7),(640,10),(830,9),(1005,7)): G.stone(x,r)
    G.glow(60,8,2); G.glow(560,7,3); G.glow(780,10,2)
    return M,F,G
def frost():
    M=Band(40,0)
    for cx,t,w,s in((60,8,120,1),(230,12,110,2),(420,5,140,3),(640,10,120,4),(850,6,130,5),(980,12,90,6)): peak(M,cx,t,w,w,0,1.2,s,haze=.45,lit=.4,exp=.95)
    for cx,t,wl,wr,sn,s in((140,3,95,85,15,1),(255,14,70,75,9,2),(350,7,80,90,13,3),(545,2,110,105,17,4),(660,15,70,70,8,5),(745,6,80,85,13,6),(930,4,95,105,15,7),(1015,16,60,70,8,8)): peak(M,cx,t,wl,wr,sn,1.3,s,exp=.88)
    F=Band(48,0); farpines(F,7,30,True); hills(F,37,[(2,2.5,1),(5,2,0),(13,.8,2)],4,1.2,1)
    P=[(560,50),(566,30),(578,14),(592,7),(610,5),(630,8),(668,8),(690,4),(712,9),(724,20),(738,34),(748,50)]
    F.paint(Sh().poly(P),1,2,tex=lambda X,Y,a,c,m:np.where(np.sin(X*.8+np.sin(Y*.5)*1.6)+.5*np.sin(Y*.9+X*.3)>.75,2,1),brk=1)
    F.paint(Sh().poly([(558,50),(566,28),(578,13),(592,6),(610,4),(630,7),(630,10),(612,9),(596,12),(584,20),(576,32)]).poly([(668,8),(690,3),(712,8),(724,19),(712,14),(690,9),(668,11)]),2,None)
    F.paint(Sh().poly([(632,8),(668,8),(672,26),(680,46),(622,46),(628,26)]),2,None,tex=lambda X,Y,a,c,m:np.where((X*2+np.sin(Y*.25)*3)%9<2.6,1,np.where((X*2+np.sin(Y*.3)*2)%9<6.4,2,3)))
    for x,L in((634,18),(643,30),(652,24),(661,32),(668,16),(598,12),(700,14),(712,10)): F.paint(Sh().poly([(x-3,9),(x+3,9),(x,9+L)]),2,None,tex=lambda X,Y,a,c,m,x=x:np.where(X*2>=x,2,1))
    for x in(622,640,658,678): F.paint(Sh().ell(x,46,10,4),2,None)
    crystal(F,735,46,20,2); crystal(F,560,46,15,3); rnd=random.Random(2)
    for x in(30,64,96,128,300,334,480,512,800,830,868,985,1010): pine(F,x,rnd.uniform(2,15),44,rnd.uniform(16,23),True,seed=int(x))
    hut(F,220,43,.9,True); hut(F,925,43,.62,True); tree(F,395,3,44,7,11,lean=8,br=5); post(F,276,43,25,-1); post(F,770,43,24,1)
    G=Ground(lambda x:22+per(x,[(2,3.2,2),(3,2.4,0),(7,1.4,1)])); G.soil(0,2,snow=True,edge=1)
    G.fence(120,5,20,14,1,True); G.fence(560,4,20,13,5,True); post(G,860,G.y(860),18,-1,1.1)
    for x,h in((40,18),(330,21),(690,16),(960,20)): crystal(G,x,G.y(x)+1,h,5)
    for x,r in((250,13),(285,8),(460,14),(500,9),(780,12),(920,9)): G.stone(x,r,2,True)
    for x,h in((395,18),(730,16)): b=G.y(x); pine(G,x,b-h,b+1,11,True,rim=3)
    for x in(80,430,640,1000): q=Sh(); branchy(q,random.Random(x),x,G.y(x)+1,1.5,13,1.4,2,2); G.paint(q,1,3,brk=.5,dirs=((0,-1),))
    for x in(40,330,690,960): G.glow(x,10,2)
    return M,F,G
def swamp():
    M=Band(40,0)
    for cx,t,w,s in((70,12,60,1),(260,8,55,2),(420,14,70,3),(640,9,60,4),(810,13,66,5),(970,8,58,6)): peak(M,cx,t,w,w,0,.6,s,haze=.45,lit=.3,exp=1.7,flat=16)
    for cx,t,w,s in((20,16,46,1),(120,6,38,2),(185,18,44,3),(330,9,42,4),(395,21,40,5),(705,7,40,7),(770,19,46,8),(890,11,44,9),(1010,24,36,11)): dome(M,cx,t,w,s)
    for k in range(5): z=86-k*17; M.paint(Sh().poly([(530-z,41),(530-z+4,34-k*6),(530+z-4,34-k*6),(530+z,41)]),1,2,tex=lambda X,Y,a,c,m:np.where((X*2>530)&(bay(X,Y)<.4),2,1))
    M.paint(Sh().poly([(516,12),(516,4),(544,4),(544,12)]).poly([(511,4),(520,1),(540,1),(549,4)]),1,2); M.paint(Sh().poly([(526,11),(526,6),(534,6),(534,11)]),3,None)
    for y in range(12,38,2): M.a[y,262:268]=2; M.a[y+1,262:268]=1
    hills(M,33,[(3,2,1),(8,1.4,0)],7,1,.3); q=M.a[32:]; q[q==2]=1
    F=Band(48,0); rnd=random.Random(3)
    for k in range(13): x=k*79+rnd.uniform(-10,10); tree(F,x,rnd.uniform(3,10),44,3,40+k,haze=.55,depth=1)
    hills(F,40,[(3,1.4,1),(8,1.2,0)],2,1.6)
    def mangrove(x,top,r,seed,lean=0):
        rn=random.Random(seed); s=Sh()
        for k in range(7):
            d=(k-3)/3; s.limb([(x+d*2,28+rn.uniform(-2,2)),(x+d*r*2.4,33+abs(d)*2),(x+d*r*3.8,40),(x+d*r*4.2,47)],1.9,1.1)
        F.paint(s,1,2,brk=.8); tree(F,x,top,31,r,seed,roots=False,lean=lean,br=5)
        for k in range(9):
            vx=x+lean+rn.uniform(-46,46); y0=rn.uniform(6,15); L=rn.uniform(8,24); F.paint(Sh().limb(wob(rn,vx,y0,vx+rn.uniform(-3,3),y0+L,4,1.5),.9),1,2,brk=.35,th=.4)
            if k%4==0: F.paint(Sh().ell(vx,y0+L+1,2.6,2),3,None,th=.4)
    mangrove(110,1,8,2,8); mangrove(405,2,7,6,-8); mangrove(745,1,9,13,6); mangrove(975,3,6,17,-6)
    for x,r,h,l in((215,26,29,4),(258,15,17,-3),(186,10,11,-2),(610,30,31,-5),(652,17,19,4),(575,11,12,0),(850,20,23,3),(878,11,12,-2)): shroom(F,x,45,r,h,l,cap=3 if r>16 else 2)
    for x in(215,610,850): F.glow(x,18,4)
    arch(F,505,45,34,36,2,True); column(F,330,45,26,7,True); column(F,303,45,14,7,True); F.paint(Sh().poly([(344,46),(352,40),(372,42),(368,47)]),1,2)
    G=Ground(lambda x:26+per(x,[(2,2.2,0),(5,1.4,2),(9,.8,1)])); G.soil(4,3)
    for x,w in((90,34),(420,40),(700,30),(920,36)): G.pool(x,w)
    for x,r,h,l in((170,16,20,3),(196,9,11,-2),(150,7,7,-2),(540,14,18,-3),(562,8,10,2),(800,17,21,3),(828,10,12,-3),(1000,10,13,2)): shroom(G,x,G.y(x),r,h,l,seed=4)
    for x in(170,540,800): G.glow(x,9,3)
    rnd=random.Random(6)
    for c in(40,140,340,475,640,760,865,970):
        for k in range(7):
            x=c+(k-3)*4+rnd.uniform(-1,1); h=rnd.uniform(9,21); b=G.y(x); l=(k-3)*.9; G.paint(Sh().limb([(x,b+2),(x+l*.4,b-h*.5),(x+l,b-h)],1,.6),1,3,brk=.4,th=.4)
            if k%3==1: G.paint(Sh().ell(x+l,b-h,2.2,3.2),1,3,brk=1,th=.4)
    G.skull(265,10); G.skull(612,7); G.paint(Sh().limb([(283,G.y(283)+1),(288,G.y(288)-9),(298,G.y(298)-10)],1.4,.7).limb([(292,G.y(292)+1),(297,G.y(297)-8),(306,G.y(306)-8)],1.4,.7),1,3); column(G,320,G.y(320),15,8,True); column(G,735,G.y(735),11,7,True)
    for x,L in((225,14),(380,13),(890,14)): G.fern(x,L,5)
    return M,F,G
def ember():
    M=Band(40,0)
    for cx,t,w,s in((120,14,110,1),(560,12,130,2),(740,15,90,3),(960,9,120,4)): peak(M,cx,t,w,w,0,2,s,haze=.45,lit=.4,exp=.9)
    peak(M,330,7,190,200,0,1.2,3,exp=.72,flat=22)
    M.paint(Sh().poly([(306,9),(312,5.5),(320,7.6),(330,6),(341,7.6),(350,5.4),(357,9.6),(330,12)]),3,None); rnd=random.Random(5)
    for x,n,d in((318,7,-9),(334,9,2),(347,8,10),(326,5,-3)):
        y=8; p=[(x,y)]
        for k in range(n): x+=d*rnd.uniform(.3,1.2)+rnd.uniform(-4,4); y+=3.4; p.append((x,y))
        M.paint(Sh().limb(p,2,.9),3,2,dirs=((1,0),),brk=.5,th=.4)
    for k in range(16): t=k/15; M.paint(Sh().ell(332+t*96+math.sin(k*1.3)*5,6.5-t*4+math.sin(k)*1.2,8+t*13,2.2+t*1.6),1,None,haze=.8-t*.45)
    for x,y in((300,3),(312,1),(322,2),(341,1),(356,3),(366,5)): M.a[y+1,x//2]=3
    for cx,t,wl,wr,s in((60,16,70,60,1),(150,22,60,60,2),(520,19,60,80,3),(640,9,60,70,4),(720,20,50,60,5),(830,6,70,62,6),(905,17,50,60,7),(1000,12,60,60,8)): peak(M,cx,t,wl,wr,0,2.2,s,exp=.82)
    F=Band(48,0); rnd=random.Random(8)
    for k in range(17): x=k*60+rnd.uniform(-12,12); t=rnd.uniform(6,22); F.paint(Sh().limb(wob(rnd,x,46,x+rnd.uniform(-5,5),t,4,2),2.6,.6).limb([(x,t+12),(x+rnd.choice((-9,9)),t+6)],1.1,.6),1,None,haze=.55)
    hills(F,38,[(3,2,2),(7,1.5,0),(19,1,1)],6,2.6)
    for x,h,br in((470,34,False),(500,34,False),(530,34,False),(560,25,True),(592,31,True),(622,12,True)): column(F,x,44,h,7,br,not br)
    en=lambda X,Y,a,c,m:np.where((Y==5)|((X%4==0)&(Y>5)),2,1); F.paint(Sh().poly([(456,8),(456,2),(541,2),(547,5),(538,6),(543,9)]),1,2,tex=en); F.paint(Sh().poly([(640,47),(648,38),(676,42),(690,41),(686,47)]),1,2,tex=en)
    F.paint(Sh().poly([(440,47),(446,42),(640,42),(646,47)]),1,2)
    for x,t,r,s,l in((90,2,9,5,8),(300,3,8,12,-8),(780,2,10,9,8),(950,5,7,18,-6)): tree(F,x,t,44,r,s,glow=True,lean=l,br=4)
    for x,h,r in((222,13,8),(712,16,7)): column(F,x,45,h,r,True)
    for x,h,r in((160,20,6),(388,17,6),(870,21,6),(1008,14,7)):
        F.paint(Sh().poly([(x-r,47),(x-r*.8,45-h),(x-r*.3,49-h),(x+r*.2,43-h),(x+r*.9,48-h),(x+r,47)]),1,2,tex=bark(x,r)); F.stamp(int(x//2),40-h//2,np.array([[3,-1],[3,3],[-1,3],[3,-1]])); F.glow(x,38,2)
    for k in range(46): F.a[rnd.randrange(2,36),rnd.randrange(W)]=3 if k%2 else 2
    G=Ground(lambda x:24+per(x,[(2,2.6,1),(5,2,0),(13,1.1,2)])); G.soil(3,4,crack=True)
    for x,w,h in((30,60,17),(230,52,14),(268,44,19),(500,64,18),(690,50,15),(728,56,20),(940,60,17)): G.thorn(x,w,h,4)
    for x,h,r in((150,19,9),(425,16,9),(850,20,9)): column(G,x,G.y(x),h,r,True)
    b=G.y(180); G.paint(Sh().poly([(168,b+2),(170,b-7),(196,b-5),(198,b+3)]).ell(170,b-2,4,5),1,3,tex=lambda X,Y,a,c,m:np.where(Y%3==0,2,1))
    for x,r in((120,8),(365,12),(395,8),(600,13),(630,8),(815,9),(890,10)): G.stone(x,r,5)
    G.skull(335,9); G.skull(655,8); G.skull(1010,7)
    for x in(465,580,900): q=Sh(); branchy(q,random.Random(x),x,G.y(x)+1,1.6,15,2,2,2); G.paint(q,1,3,brk=.5)
    for x in(200,460,760,980): G.glow(x,30,2)
    return M,F,G
def title():
    M=Band(40,0)
    for cx,t,w,s in((100,8,160,11),(380,12,150,12),(620,8,170,13),(880,11,160,14)): peak(M,cx,t,w,w,0,1,s,haze=.5,lit=.35)
    for cx,t,wl,wr,sn,s in((60,15,110,110,0,1),(210,7,110,120,7,2),(360,18,100,90,0,3),(520,10,110,120,5,4),(700,5,120,130,8,5),(850,17,100,100,0,6),(960,9,100,110,6,7)): peak(M,cx,t,wl,wr,sn,1,s)
    castle(M,392,28)
    F=Band(48,0); farpines(F,15,32); hills(F,38,[(2,2,0),(5,2,1),(17,1,2)],3); rnd=random.Random(4)
    for x in(300,330,470,500,530,650,680,880,910,1010): pine(F,x,rnd.uniform(4,18),43,rnd.uniform(15,21),seed=int(x)+3)
    tree(F,70,1,44,12,31,face=True,lean=8,br=6); tree(F,250,4,44,7,9,lean=-9); hut(F,400,43,.9); arch(F,590,45,34,36,2,True); tree(F,780,1,44,11,44,lean=-8,br=6,face=True); tree(F,960,6,44,6,15,lean=6)
    lantern(F,112,20,.9); lantern(F,214,22,.9); post(F,165,43,27,1); post(F,712,43,26,-1); lantern(F,820,21,.9)
    for x,r in((130,9),(148,6),(845,8),(626,6)): shroom(F,x,44,r,9,cap=3)
    G=Ground(lambda x:23+per(x,[(2,3,2),(5,2,0),(11,.9,1)])); G.soil(6,5)
    for x,r,h,l in((40,14,17,3),(68,8,10,-2),(262,12,15,-3),(286,7,8,1),(430,15,18,2),(455,8,9,-1),(700,12,16,3),(722,7,8,-2),(930,14,17,-3)): shroom(G,x,G.y(x),r,h,l,seed=7)
    for x,h,c,l in((150,16,True,2),(176,15,False,-2),(202,13,False,1),(560,16,True,-2),(585,14,False,2)): G.grave(x,h,c,l)
    G.fence(320,5); G.fence(790,5,18,16,2); post(G,300,G.y(300),19,1,1.15); post(G,640,G.y(640),19,-1,1.15)
    for x,L in((110,18),(235,14),(500,18),(610,13),(760,16),(900,13),(990,18)): G.fern(x,L)
    for x,r in((15,9),(480,9),(670,10),(880,9)): G.stone(x,r)
    G.skull(530,8); G.skull(225,7)
    return M,F,G
# ------------------------------------------------------------------ export
def cells(a):
    h,w=a.shape; q=a.reshape(h//8,8,w//4,4).transpose(0,2,1,3); return (q[...,0]<<6|q[...,1]<<4|q[...,2]<<2|q[...,3]).astype(np.uint8)
LIM=dict(stage7=420,stage8=430,stage5=440,stage6=440,stage1=430,stage2=430,stage3=450,stage4=430,title=430)   # keeps the packed size small; 1216 is the hard limit
def reduce(cs,cnt,limit):
    """merge the visually closest cells (inside one band) until the set fits"""
    n=len(cs); to=list(range(n))
    if n<=limit: return to,0
    F=np.array([[c>>s&3 for c in k[1] for s in(6,4,2,0)] for k in cs]); band=np.array([k[0] for k in cs]); alive=[True]*n
    lum=np.array([[0,1.4,2.2,3],[1.4,0,1.2,2],[2.2,1.2,0,1],[3,2,1,0]],np.float32); D=np.zeros((n,n),np.float32)
    for y in range(32): D+=lum[F[:,y]][:,F[:,y]]
    E=lum[F[:,:,None],F[:,None,:]] if False else None
    D[band[:,None]!=band[None,:]]=1e6; sol=(F==F[:,:1]).all(1); D[sol,:]*=2.5; D[:,sol]*=2.5
    C=np.array(cnt,np.float32); cost=D*np.minimum(C[:,None],C[None,:])**.7; cost[np.tril_indices(n)]=1e6; worst=0; left=n
    for o in np.argsort(cost,axis=None)[:900000]:
        i,j=divmod(int(o),n)
        if left<=limit: break
        if alive[i] and alive[j]:
            if C[i]<C[j]: i,j=j,i
            if sol[j]: continue
            alive[j]=False; to[j]=i; C[i]+=3; left-=1; worst=max(worst,float(D[i,j]))
    assert left<=limit
    def root(k):
        while to[k]!=k: k=to[k]
        return k
    return [root(k) for k in range(n)],worst
def export(name,bands,sk):
    M,F,G=bands; finish(M,3); finish(F,2); finish(G,0); G.a[G.a==0]=2
    keys=[];idx={};cnt=[];mp=[]
    for bn,b in enumerate((M,F,G)):
        R8=cells(b.a)
        for ri,row in enumerate(R8):
            for c in row:
                k=(bn*3+(ri==0)+2*(ri==len(R8)-1),tuple(int(v) for v in c))
                if k not in idx: idx[k]=len(keys); keys.append(k); cnt.append(0)
                cnt[idx[k]]+=1; mp.append(idx[k])
    to,worst=reduce(keys,cnt,LIM[name]-1); u={(0,)*8:0}; out=[]
    for m in mp:
        c=keys[to[m]][1]; u.setdefault(c,len(u)); out.append(0x9000+8*u[c])
    assert len(u)<=1216
    d=bytearray(16384); d[0:2048]=bytes(a&255 for a in out); d[0x800:0x1000]=bytes(a>>8 for a in out)
    for c,i in u.items(): d[0x1000+i*8:0x1008+i*8]=bytes(c)
    a,st=sk; d[0x3600:0x3ec0]=cells(a).tobytes(); e2=[]
    for b,r0,n in((F,5,6),(G,11,5)):
        for x,y,r in b.em:
            e=(int(x//8)%128,r0+min(n-1,max(0,int(y//8))),r)
            if not any(abs(e[0]-q[0])<2 and abs(e[1]-q[1])<2 for q in e2): e2.append(e)
    e2=e2[:32]; d[0x3ec0]=len(e2); d[0x3ec1:0x3ec1+3*len(e2)]=bytes(v for e in e2 for v in e)
    d[0x3f30]=len(st); d[0x3f31:0x3f31+2*len(st)]=bytes(v for s in st for v in s)
    open(name+'.bin','wb').write(d); print(f'{name}: {len(keys)} -> {len(u)} cells, worst merge {worst:.0f}, {len(e2)} emitters, {len(st)} stars, zlib {len(zlib.compress(d,9))}')
import zlib
# ------------------------------------------------------------------ colours
def grad(stops,mt):
    """stops: (line, colour); between two stops the lines alternate with changing density"""
    out=[]
    for y in range(96):
        i=max(k for k in range(len(stops)) if stops[k][0]<=y); a=stops[i]; b=stops[min(i+1,len(stops)-1)]; L=b[0]-a[0]; t=(y-a[0])/L if L else 0
        t=min(1,max(0,(t-.3)/.7)); out.append(b[1] if t>[.2,.8,.4,.6][y&3] else a[1])
    return out+[mt]*16
COL=[dict(n='dusk forest',g=[(0,0),(14,6),(40,4),(62,8),(76,10),(90,7)],sky=(9,4,7),mtn=(6,4,10),
      fbody=(0,0,9,9,2,2,8,8),fedge=(11,8,8,12,10,10,7,7),fglow=(8,10,10,7,7,7,1,1),gbody=(0,0,0,0,0,9,9,2),gglow=(9,11,5,5,13,7,7,1)),
     dict(n='frost peaks',g=[(0,0),(10,6),(38,4),(54,14),(72,3),(86,13),(94,1)],sky=(14,4,1),mtn=(6,14,1),
      fbody=(0,0,11,11,14,14,14,3),fedge=(11,14,14,3,3,13,1,1),fglow=(8,10,10,7,7,7,1,1),gbody=(0,0,0,0,0,6,6,11),gglow=(11,14,14,3,3,13,1,1)),
     dict(n='poison swamp',g=[(0,0),(16,9),(30,11),(56,12),(66,5),(80,13),(92,7)],sky=(5,4,13),mtn=(11,5,13),
      fbody=(0,0,9,9,9,5,5,5),fedge=(4,4,5,5,13,13,7,1),fglow=(5,5,13,13,7,7,1,1),gbody=(0,0,0,0,0,9,9,9),gglow=(11,5,5,5,13,13,7,1)),
     dict(n='ember dawn',g=[(0,0),(8,9),(24,2),(42,8),(60,10),(80,7),(93,1)],sky=(10,8,7),mtn=(9,8,7),
      fbody=(0,0,2,2,8,8,8,10),fedge=(2,8,10,10,10,7,7,1),fglow=(8,10,10,7,7,7,1,1),gbody=(0,0,0,0,0,9,9,2),gglow=(2,8,8,10,10,7,7,1)),
     dict(n='title',g=[(0,0),(18,6),(46,4),(68,14),(84,3),(94,13)],sky=(8,4,7),mtn=(6,4,14),
      fbody=(0,0,9,9,2,2,8,8),fedge=(11,4,4,12,10,10,7,7),fglow=(8,10,10,7,7,7,1,1),gbody=(0,0,0,0,0,9,9,2),gglow=(9,11,5,5,13,7,7,1))]
COL=COL[:4]+COL2+COL3+COL[4:]          # Welten 0-7 (6 = Blutmond mit Landschaft 1, 7 = Spiegelreich mit Landschaft 2), dann COL3 (8-15), 16 = Titel
LOGO=dict(c01=(9,9,2,8,2,9,9),c10=(8,8,8,10,10,8,8),c11=(7,1,1,7,7,10,8))
def colours():
    f=open('colours.inc','w'); B=lambda v:'\t.byte '+','.join(map(str,v))+'\n'; f.write('; generated by gfx.py: stages 0-15, 16 = title\nst_grad:\t; 17*112, raster lines 67-178\n')
    for c in COL:
        g=grad(c['g'],c['mtn'][0]); f.write(f"; {c['n']}\n"+''.join(B(g[i:i+16]) for i in range(0,112,16)))
    f.write('st_sky:\t; colours for 01,10,11\n'+''.join(B(c['sky']) for c in COL)+'st_mtn:\n'+''.join(B(c['mtn']) for c in COL))
    for k in('fbody','fedge','fglow','gbody','gbg','gglow'): f.write(f'st_{k}:\t; 8 light levels\n'+''.join(B(c['fbody' if k=='gbg' else k]) for c in COL))
    R=b''                                          # dieselben Farben je Welt eine Seite, kommt ins REU ($F6:0000)
    for c in COL: R+=bytes(grad(c['g'],c['mtn'][0])+list(c['sky'])+list(c['mtn'])+[v for k in('fbody','fedge','fglow','gbody','fbody','gglow') for v in c[k]]).ljust(256,b'\0')
    open('farben.bin','wb').write(R);f2=open('logofarb.inc','w')
    for k,v in LOGO.items(): f2.write(f'logo_{k}:\t; one per cell row\n'+B(v))
    f2.write('spr_col:\t; '+' '.join(SP.names)+'\n'+B([SP.SUGG[n] for n in SP.names]));f2.close()
    for k,v in LOGO.items(): f.write(f'logo_{k}:\t; one per cell row\n'+B(v))
    f.write('spr_col:\t; '+' '.join(SP.names)+'\n'+B([SP.SUGG[n] for n in SP.names]))
# ------------------------------------------------------------------ logo 160x56
def logo():
    L=Band(56,0); L.a=np.zeros((56,W),np.uint8)
    def wing(sg):
        q=lambda P:[(160+sg*x,y) for x,y in P]
        up=[(3,24),(14,12),(34,4),(66,1),(104,2),(136,1),(157,3),(150,8),(153,13),(143,16),(144,22),(132,25),(120,34),(60,36),(4,34)]
        lo=[(3,30),(60,34),(112,36),(118,41),(108,43),(109,48),(96,48),(90,53),(78,49),(66,55),(56,50),(44,53),(36,46),(22,50),(14,42),(4,40)]
        def tex(X,Y,a,c,m):
            u=np.abs(X*2+1-160); ang=np.arctan2(Y-28,u+4); return np.where(np.abs(np.mod(ang*9+20,1)-.5)<.09,2,np.where((bay(X,Y)<.32)&(np.mod(u,30)<9),2,1))
        L.paint(Sh().poly(q(up)),1,None,tex=tex); L.paint(Sh().poly(q(lo)),1,None,tex=tex)
        L.paint(Sh().limb(q(up[:7]),1.4,1),2,None,th=.4); L.paint(Sh().limb(q([(20,10.6),(34,5.4),(66,2.4),(104,3.4),(136,2.4)]),.6),3,None,th=.35)
        for px,py,rg,k in((112,9,((13,0),(11,2),(8,1),(5,3),(2.4,0)),.56),(64,8,((8,2),(5,0),(2.6,3)),.55),(78,46.4,((9,2),(6,1),(3,3)),.4)):
            for r,c in rg: L.paint(Sh().ell(160+sg*px,py,r*1.1,r*k),c,None)
    wing(-1); wing(1); T,Bm=15,44
    def st(s,x,y0,y1,w=5.6): s.poly([(x-w*.5,y0),(x+w*.5,y0),(x+w*.42,(y0+y1)/2),(x+w*.5,y1),(x-w*.5,y1),(x-w*.42,(y0+y1)/2)]); s.poly([(x-w,y0-.6),(x+w*.95,y0-.6),(x+w*.5,y0+2.4),(x-w*.5,y0+2.4)]); s.poly([(x-w,y1+.6),(x+w*.95,y1+.6),(x+w*.5,y1-2.4),(x-w*.5,y1-2.4)])
    def let(ch,x):
        s=Sh(); l,r=x+5,x+20; mid=(T+Bm)/2
        if ch=='N': st(s,l,T,Bm); st(s,r,T,Bm); s.poly([(l-2.6,T),(l+3.6,T),(r+2.6,Bm),(r-3.6,Bm)])
        if ch=='A': s.poly([(x+10,T-2),(x+15,T-2),(x+25,Bm),(x+18.4,Bm)]).poly([(x+10,T-2),(x+14,T-2),(x+6,Bm),(x+.6,Bm)]).poly([(x+5,mid+4),(x+20,mid+4),(x+20,mid+7),(x+5,mid+7)]).poly([(x-1.6,Bm+.6),(x+8,Bm+.6),(x+6,Bm-2),(x+1,Bm-2)]).poly([(x+16,Bm+.6),(x+27,Bm+.6),(x+24.4,Bm-2),(x+18,Bm-2)])
        if ch=='C': s.poly([(x+22,T+7),(x+21,T),(x+10,T-.6),(x+3,T+6),(x+1.6,mid),(x+3,Bm-6),(x+10,Bm+.6),(x+21,Bm),(x+23,Bm-7),(x+18,Bm-3),(x+11,Bm-3.4),(x+8,Bm-8),(x+7.4,mid),(x+8,T+8),(x+11,T+3.4),(x+17,T+3)])
        if ch=='H': st(s,l,T,Bm); st(s,r,T,Bm); s.poly([(l,mid-2),(r,mid-2),(r,mid+1.4),(l,mid+1.4)]).ell((l+r)/2,mid-.4,3.4,3)
        if ch=='T': st(s,x+12.5,T,Bm,6); s.poly([(x-.4,T+7),(x+.6,T-1),(x+24.4,T-1),(x+25.4,T+7),(x+21,T+2.8),(x+4,T+2.8)])
        if ch=='F': st(s,l,T,Bm); s.poly([(l,T-.6),(x+23,T-.6),(x+24,T+7),(x+19,T+2.8),(l,T+2.8)]).poly([(l,mid-2),(x+16,mid-2),(x+18,mid-5),(x+18,mid+4),(x+16,mid+1.4),(l,mid+1.4)])
        if ch=='L': st(s,l,T,Bm); s.poly([(l,Bm+.6),(x+23,Bm+.6),(x+24.4,Bm-8),(x+19,Bm-3),(l,Bm-3)])
        if ch=='E': st(s,l,T,Bm); s.poly([(l,T-.6),(x+22,T-.6),(x+23,T+6.6),(x+18,T+2.8),(l,T+2.8)]).poly([(l,mid-2),(x+15,mid-2),(x+17,mid-5),(x+17,mid+4),(x+15,mid+1.4),(l,mid+1.4)]).poly([(l,Bm+.6),(x+22,Bm+.6),(x+24,Bm-7),(x+18,Bm-3),(l,Bm-3)])
        if ch=='R': st(s,l,T,Bm); s.poly([(l,T-.6),(x+16,T-.6),(x+22,T+4),(x+22,T+10),(x+17,mid+1),(l,mid+1),(l,mid-2.4),(x+14,mid-2.4),(x+16.4,T+10),(x+16.4,T+5),(x+14,T+2.8),(l,T+2.8)]).poly([(x+9,mid),(x+15,mid),(x+26,Bm+.6),(x+19,Bm+.6)])
        return s
    x=8
    for i,ch in enumerate('NACHTFALTER'):
        if i==5: x+=18
        x0,y0,m=let(ch,x).ras(.5); x+=26; p=np.pad(m,2); o=np.zeros_like(p)
        for dx in(-1,0,1):
            for dy in(-1,0,1,2): o|=np.roll(np.roll(p,dx,1),dy,0)
        L.stamp(x0-2,y0-2,np.where(o,0,-1)); Y,X=np.mgrid[y0:y0+m.shape[0],x0:x0+m.shape[1]]; pr=~np.pad(m,1); sh=m&(pr[1:-1,2:]|pr[2:,1:-1])
        L.stamp(x0,y0,np.where(m,np.where(sh|(bay(X,Y)<(Y-30)*.05),2,3),-1))
    c=147
    L.paint(Sh().ell(c,30,10,21),0,None); L.paint(Sh().limb([(c,20),(c,30),(c,49)],6.4,1.6),2,3,dirs=((1,0),),tex=lambda X,Y,a,b,m:np.where(Y%4==0,1,np.where(X*2>c+2,3,2)),brk=1); L.paint(Sh().ell(c,14,7,5),2,3,dirs=((0,-1),))
    for s in(-1,1): L.paint(Sh().ell(c+s*4.4,14,2.6,2.2),3,None,th=.4); L.paint(Sh().limb([(c+s*3,10),(c+s*8,5),(c+s*16,1.6),(c+s*24,2.6)],1,.8),3,None,th=.35)
    open('logo.bin','wb').write(cells(L.a[:,:160]).tobytes())
# ------------------------------------------------------------------ fonts, 3x7 in one cell / 5x7 in two cells
N3={'A':'2555755','B':'6556556','C':'3444443','D':'6555556','E':'7446447','F':'7446444','G':'3445553','H':'5557555','I':'7222227','J':'1111156','K':'5556555','L':'4444447','M':'5775555','N':'6555555','O':'2555552','P':'6556444','Q':'2555563','R':'6556555','S':'3442116','T':'7222222','U':'5555557','V':'5555522','W':'5555775','X':'5522255','Y':'5552222','Z':'7112447',
 '0':'7555557','1':'2622227','2':'6112447','3':'6112116','4':'5557111','5':'7446116','6':'3446557','7':'7112222','8':'7557557','9':'7553116','.':'0000002',',':'0000024','!':'2222202','-':'0007000',':':'0020020','?':'6112202','=':'0070700','+':'0027200',"'":'2200000','"':'5500000','(':'1222221',')':'4222224','/':'1122244','%':'7444726','*':'0527250','#':'7065555','$':'2022222','&':'1274647',';':'0020024','<':'4274647','>':'4225755','@':'5577752','[':'5025755','\\':'5025552',']':'5055557','^':'2722222','_':'7777777',' ':'0000000'}
FX={'(':"00010 00100 01000 01000 01000 00100 00010",')':"01000 00100 00010 00010 00010 00100 01000",'/':"00001 00001 00010 00100 01000 10000 10000","'":"00100 00100 01000 0 0 0 0",'"':"01010 01010 0 0 0 0 0",'%':"11001 11001 00010 00100 01000 10011 10011",'*':"0 10101 01110 11111 01110 10101 0",'#':"01010 11111 01010 01010 01010 11111 01010",'$':"00100 01111 10100 01110 00101 11110 00100",'&':"01100 10010 10100 01000 10101 10010 01101",';':"0 00100 0 0 00100 00100 01000",'<':"00010 00100 01000 10000 01000 00100 00010",'>':"01000 00100 00010 00001 00010 00100 01000",'@':"10001 11011 11111 01110 11111 11011 10001",'[':"01010 0 01110 10001 11111 10001 10001",'\\':"01010 0 01110 10001 10001 10001 01110",']':"01010 0 10001 10001 10001 10001 01110",'^':"00100 01110 11111 00100 00100 00100 00100",'_':"11111 11111 11111 11111 11111 11111 11111",' ':"0 0 0 0 0 0 0"}
# schmale Schrift: # $ % & < > sind die Akzentzeichen (siehe src/lang.py)
def fonts():
    a=b'';b=b''; dbl=lambda v,n:sum(3<<(2*k) for k in range(n) if v>>k&1)
    for c in range(32,96):
        ch=chr(c); a+=bytes(dbl(int(v),3)<<2 for v in N3[ch])+b'\0'
        r=[dbl(int(q,2),5)<<4 for q in {**FT,**FX}[ch].split()]+[0]; b+=bytes(v>>8 for v in r)+bytes(v&255 for v in r)
    assert len(a)==512 and len(b)==1024
    open('font.bin','wb').write(a); open('fontw.bin','wb').write(b)
def hud():
    out=[];C={}
    def icon(n,rows):
        r=rows.split(); C[n]=len(out); assert len(r)==8
        for k in range(0,len(r[0]),4): out.append(bytes(sum(int(ch)<<(6-2*i) for i,ch in enumerate(q[k:k+4])) for q in r))
    icon('H_LIFE',"30000003 23022032 23233232 22333322 02133120 22333322 23122132 02000020")
    icon('H_LIFE0',"10000001 11000011 11100111 11111111 01111110 11111111 11011011 01000010")
    for n in range(5): icon('H_BAR' if n==0 else '_',' '.join(['1111']+[''.join(('3' if y==0 else '2') if x<n else ('1' if (x+y)&1 else '0') for x in range(4)) for y in range(6)]+['1111']))
    icon('H_BARL',"0001 0012 0123 0123 0123 0123 0012 0001"); icon('H_BARR',"1000 2100 3210 3210 3210 3210 2100 1000")
    icon('H_REW',"00020002 00230023 02330233 23322332 02320232 00220022 00020002 00000000"); icon('H_ECHO',"10100303 11013033 11113333 01100330 11113333 11013033 00000000 00000000")
    icon('H_SUN',"0300 3230 0300 2332 2332 0300 3230 0300"); icon('H_ORB',"0220 2332 2332 2332 2332 0220 0110 0000"); C.pop('_',None)
    open('hud.bin','wb').write(b''.join(out)); return C
if __name__=='__main__':
    import sys
    if 'map' not in sys.argv:
        sk=[sky(252,27,25,.2,1,[(60,40,90,11,1),(180,50,80,8,2),(292,43,60,8,3),(20,20,50,6,4)]),
            sky(250,27,25,.5,2,[(40,46,80,9,5),(150,33,60,7,6),(284,50,90,9,7)],nst=95),
            sky(248,27,25,.75,3,[(30,30,90,10,8),(140,45,110,12,9),(272,40,80,8,10),(110,16,60,6,11)],nst=40),
            sky(250,26,25,.93,4,[(50,44,110,11,12),(170,28,70,7,13),(290,48,80,9,14),(60,18,60,6,15)],nst=45),
            sky(250,27,25,.6,6,[(60,14,120,5,21),(200,30,130,5,22),(110,44,150,6,23)],nst=60),
            sky(246,27,25,.85,7,[(40,30,110,12,24),(150,48,120,11,25),(280,38,80,10,26)],nst=35),
            sky(60,24,20,.35,8,[(40,40,60,6,31),(240,46,70,7,32)],nst=26),
            sky(70,30,26,1.0,9,[(200,20,80,9,33),(110,44,150,12,34),(280,36,90,10,35)],nst=50),
            sky(236,28,27,1.2,5,[(40,42,100,11,16),(150,50,90,9,17),(280,45,80,10,18),(80,18,60,6,19)],nst=80)]
        for n,f,s in zip(('stage1','stage2','stage3','stage4','stage5','stage6','stage7','stage8','title'),(dusk,frost,swamp,ember,reef,clock,hoehle,wolken,title),sk): export(n,f(),s)
        colours(); logo(); fonts(); H=hud()
        open('sprites.bin','wb').write(b''.join(SP.spr).ljust(112*64,b'\0'))
        f=open('gfx.inc','w'); f.write('; generated by gfx.py\n')
        for n,i in SP.names.items(): f.write(f'P_{n} = {16+i}\t; own colour {SP.SUGG[n]}\nN_{n} = {SP.frames[n]//(6 if i>=40 else 1)}\n')
        for n,i in H.items(): f.write(f'{n} = {i}\n')
        f.close()
    if os.path.exists('worldmap.py'): import worldmap; worldmap.build(); worldmap.build(1)
