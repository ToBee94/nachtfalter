# landscape painter: 512 multicolour px wide periodic bands, coordinates in hires px (0..1023, y)
from PIL import Image, ImageDraw
import numpy as np, math, random
S=4; W=512
BAY=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16+1/32
def bay(X,Y): return BAY[Y&3,X&3]
class Sh:
    def __init__(s): s.o=[]; s.b=[1e9,1e9,-1e9,-1e9]
    def bb(s,pts,r=0):
        for x,y in pts: s.b=[min(s.b[0],x-r),min(s.b[1],y-r),max(s.b[2],x+r),max(s.b[3],y+r)]
    def poly(s,p,v=1): s.o.append(('p',list(p),v)); s.bb(p); return s
    def ell(s,x,y,rx,ry,v=1): s.o.append(('e',(x,y,rx,ry),v)); s.bb([(x-rx,y-ry),(x+rx,y+ry)]); return s
    def limb(s,pts,r0,r1=None,v=1):
        r1=r0 if r1 is None else r1; n=len(pts)-1; L=[math.dist(pts[i],pts[i+1]) for i in range(n)]; T=sum(L) or 1; d=0
        for i in range(n):
            m=max(2,int(L[i]*1.2))
            for k in range(m+1):
                t=k/m; r=r0+(r1-r0)*(d+L[i]*t)/T; s.ell(pts[i][0]+(pts[i+1][0]-pts[i][0])*t,pts[i][1]+(pts[i+1][1]-pts[i][1])*t,r,r,v)
            d+=L[i]
        return s
    def ras(s,th=.5):
        x0=int(s.b[0]//2)-1; y0=int(s.b[1]//1)-1; w=int(s.b[2]//2)+3-x0; h=int(s.b[3])+3-y0
        im=Image.new('L',(w*2*S,h*S),0); d=ImageDraw.Draw(im); f=lambda x,y:((x-x0*2)*S,(y-y0)*S)
        for k,p,v in s.o:
            if k=='p': d.polygon([f(*q) for q in p],fill=v)
            else:
                x,y,a,b=p; q=f(x-a,y-b)+f(x+a,y+b); d.ellipse(q,fill=v)
        a=np.asarray(im).reshape(h,S,w,2*S).mean((1,3)); return x0,y0,a>=th
class Band:
    def __init__(s,h,bg): s.h=h; s.bg=bg; s.a=np.full((h,W),bg,np.uint8); s.em=[]
    def stamp(s,x0,y0,v):
        for j in range(v.shape[0]):
            y=y0+j
            if 0<=y<s.h:
                xs=np.nonzero(v[j]>=0)[0]; s.a[y,(xs+x0)%W]=v[j][xs]
    def paint(s,sh,body=1,rim=2,dirs=((1,0),(0,-1)),brk=.9,tex=None,haze=None,th=.5,seed=1):
        x0,y0,m=sh.ras(th) if isinstance(sh,Sh) else sh
        Y,X=np.mgrid[y0:y0+m.shape[0],x0:x0+m.shape[1]]; v=np.where(m,body,-1).astype(int)
        if tex: 
            t=tex(X,Y,x0,y0,m); v=np.where(m&(t>=0),t,v)
        if rim is not None:
            r=np.zeros_like(m); p=np.pad(m,1)
            for dx,dy in dirs: r|=~p[1+dy:1+dy+m.shape[0],1+dx:1+dx+m.shape[1]]
            nz=((X*7+Y*13+(Y//3)*5)%11)/11<brk; v=np.where(m&r&nz,rim,v)
        if haze is not None: v=np.where(bay(X,Y)<haze,v,-1)
        s.stamp(x0,y0,v)
    def glow(s,x,y,r=3): s.em.append((x,y,r))
def per(x,L,P=1024): return sum(a*math.sin(2*math.pi*x*f/P+p) for f,a,p in L)
def wob(rnd,x0,y0,x1,y1,n,j): return [(x0+(x1-x0)*k/n+(rnd.uniform(-j,j) if 0<k<n else 0),y0+(y1-y0)*k/n+(rnd.uniform(-j,j)*.4 if 0<k<n else 0)) for k in range(n+1)]
# ------------------------------------------------------------------ mountains
def peak(b,cx,top,wl,wr,snow=0,rough=1,seed=0,haze=None,lit=1.0,exp=1.15,gl=(1,2,3),flat=0):
    rnd=random.Random(seed*77+cx); n=[(rnd.uniform(.02,.12),rnd.uniform(1,3.4)*rough,rnd.uniform(0,6)) for _ in range(5)]
    f=lambda u:sum(a*math.sin(u*q+p) for q,a,p in n)*.55
    x0=int((cx-wl)//2); x1=int((cx+wr)//2); m=np.full((b.h,x1-x0),-1); nz=np.array([rnd.random() for _ in range(64)])
    for i in range(x1-x0):
        x=(x0+i)*2+1; d=x-cx; w=wl if d<0 else wr; t=min(1,max(0,abs(d)-flat)/max(1,w-flat))
        h=top+(b.h-1-top)*t**exp*1.02+(f(x)-f(cx))*min(1,t*6)*(1-t*.3)
        for y in range(max(1,int(h)),b.h):
            dp=y-h; rx=cx+math.sin(y*.42+seed)*4*rough+math.sin(y*.17+seed*2)*6*rough+(y-top)*.25
            u=x-rx; side=1 if u>0 else 0
            g=math.sin(u*.16-(y-top)*.33*(1 if u>0 else -1)+math.sin(y*.3+seed)*1.1)          # gullies
            l=(.62*side+.32*g*(.6+.4*side)-.017*(y-top)+(.25 if dp<1.6 and side else 0))*lit
            q=bay(np.array(x0+i),np.array(y))
            v=gl[1] if l>q*.8+.12 else gl[0]
            sn=snow+3.2*math.sin(x*.31+seed)+2*math.sin(x*.73)+(3 if side else -1)
            if snow and y-top<sn and dp>=0: v=gl[2] if (l>-.12 or dp<1.4) else (gl[1] if (y+x0+i)&1 or dp<3 else gl[0])
            if haze is not None and q>haze and dp>1: continue
            m[y,i]=v
    b.stamp(x0,0,m)
def dome(b,cx,top,w,seed=0):   # karst cone with overhanging greenery
    rnd=random.Random(seed); sh=Sh(); pts=[]
    for k in range(13):
        t=k/12; a=math.pi*(1-t); pts.append((cx+math.cos(a)*w*(1+.1*math.sin(k*2+seed)),b.h-(b.h-top)*math.sin(a)**.55+(0 if k in(0,12) else rnd.uniform(-1,1.4))))
    sh.poly(pts+[(cx+w,b.h+2),(cx-w,b.h+2)])
    def tex(X,Y,x0,y0,m):
        u=(X*2-cx)/w; l=.75*u+.28*np.sin(X*.9+np.sin(Y*.35+seed)*1.4)-.012*(Y-top); return np.where(l>bay(X,Y)*.9+.08,2,1)
    b.paint(sh,1,2,brk=.95,tex=tex)
def castle(b,cx,base,k=1):
    s=Sh(); s.poly([(cx-20,base+6),(cx-20,base-6),(cx+22,base-6),(cx+22,base+6)])
    for x,w,h in((-22,5,9),(-8,6,17),(6,4,12),(20,5,8)):
        s.poly([(cx+x-w,base+4),(cx+x-w,base-h),(cx+x+w,base-h),(cx+x+w,base+4)]); s.poly([(cx+x-w-2,base-h),(cx+x,base-h-8),(cx+x+w+2,base-h)])
    b.paint(s,1,2)
    for x,y in((-8,-13),(-8,-8),(6,-9),(20,-6),(-22,-6)): b.stamp(int((cx+x)//2),base+y,np.array([[3],[3]]))
# ------------------------------------------------------------------ trees
def pine(b,cx,top,bot,w,snow=False,haze=None,seed=0,rim=2):
    if b.h==48:
        cx=round(cx/8)*8+(4 if int(top)%2 else 0); cx=round(cx/8)*8; top=(4 if haze is None else 7)+round((min(top,18)-4)/6)*6; w=(23 if haze is None else 14)-top*.42; seed=top
    rnd=random.Random(seed+(0 if b.h==48 else cx)); n=max(3,int((bot-top)/6)); s=Sh(); s.limb([(cx,top+2),(cx,bot+3)],1.4,2.4)
    for k in range(n):
        y0=top+(bot-top)*k/n-(2 if k else 0); y1=top+(bot-top)*(k+1.25)/n; hw=w*((k+1)/n)**.85*rnd.uniform(.88,1.1)
        s.poly([(cx,y0),(cx+hw*.45,y0+(y1-y0)*.55),(cx+hw,y1),(cx+hw*.6,y1-.6),(cx+hw*.3,y1+1),(cx-hw*.3,y1+1),(cx-hw*.6,y1-.6),(cx-hw,y1),(cx-hw*.45,y0+(y1-y0)*.55)])
    def tex(X,Y,x0,y0,m):
        ph=((Y-top)*n/(bot-top)+.75)%1; u=(X*2+1-cx)/w
        if snow: 
            return np.where((ph>.25)&(ph<.62)&(u>-.6+.5*bay(X,Y)),2,1)
        return np.where((u>.02)&(ph<.55)&(bay(X,Y)<.42+u*.5),2,1)
    b.paint(s,1,rim,brk=.8 if snow else .6,tex=tex,haze=haze)
def branchy(s,rnd,x,y,a,L,r,d,tw,curl=.35):
    pts=[(x,y)]
    for k in range(4): a+=rnd.uniform(-curl,curl); x+=math.cos(a)*L/4*1.25; y-=math.sin(a)*L/4; pts.append((x,y))
    s.limb(pts,r,max(.55,r*.5))
    if d>0:
        for k in range(tw):
            p=pts[rnd.choice((2,3,4))]; branchy(s,rnd,p[0],p[1],a+rnd.choice((-1,1))*rnd.uniform(.5,1.1),L*rnd.uniform(.5,.75),max(.6,r*.55),d-1,tw,curl)
def bark(cx,r):
    def tex(X,Y,x0,y0,m):
        k=(X*2+np.sin(Y*.4)*2.4); return np.where((np.mod(k,7)<2)&(X*2>cx-r*.3)&((Y*5+X)%7<5),2,1)
    return tex
def tree(b,cx,top,bot,r,seed=0,face=False,glow=False,roots=True,lean=0,br=4,cr=False,haze=None,depth=2):
    rnd=random.Random(seed); s=Sh(); H=bot-top; tk=wob(rnd,cx,bot+2,cx+lean,top+H*.42,4,r*.6)
    s.limb(tk,r,r*.62)
    if roots:
        for k in (-1,-.5,.6,1): s.limb([(cx+k*r*.6,bot-6),(cx+k*r*1.5,bot-1),(cx+k*r*2.7,bot+4)],r*.45,.8)
    tx,ty=tk[-1]
    for k in range(br):
        a=math.pi*(.12+.76*(k+.5)/br)+rnd.uniform(-.15,.15); branchy(s,rnd,tx,ty+1,a,H*rnd.uniform(.38,.5),r*.5,depth,2)
    p=tk[2]; branchy(s,rnd,p[0],p[1],rnd.choice((.35,2.8)),H*.36,r*.36,1,2)
    if s.b[1]<2:
        k=(bot-2)/(bot-s.b[1]); s.o=[('e',(a,bot-(bot-y)*k,p,q),v) for _,(a,y,p,q),v in s.o]; s.b[1]=1
    b.paint(s,1,2,tex=bark(cx,r),haze=haze,brk=.85)
    if face:
        fy=bot-H*.3; x,_=tk[1]
        for dx in(-1,1):
            q=Sh().poly([(x+dx*r*.18,fy-1),(x+dx*r*.72,fy-4.4),(x+dx*r*.62,fy+.6)]); b.paint(q,3,None,th=.35)
        q=Sh().poly([(x-r*.6,fy+3.4),(x-r*.2,fy+5),(x+r*.2,fy+4),(x+r*.62,fy+3),(x+r*.34,fy+8),(x-r*.3,fy+8.4)]); b.paint(q,3,None,th=.4)
        q=Sh().poly([(x-r*.1,fy+3.4),(x+r*.12,fy+6),(x+r*.3,fy+3.4)]); b.paint(q,1,None,th=.4); b.glow(x,fy+3,3)
    if glow:   # ember cracks
        q=Sh(); y=bot-1; x=cx
        for k in range(5):
            nx=x+rnd.uniform(-r*.7,r*.7); q.limb([(x,y),(nx,y-H*.09)],.8,.8); x,y=nx,y-H*.09
        b.paint(q,3,None,th=.35); b.glow(cx,bot-H*.2,2)
def lantern(b,x,y,s=1,hook=True):
    if hook: b.paint(Sh().limb([(x,y-5*s),(x,y-3*s)],.9),1,2)
    b.paint(Sh().poly([(x-4.4*s,y-1.6*s),(x,y-5*s),(x+4.4*s,y-1.6*s)]).poly([(x-4*s,y+5*s),(x+4*s,y+5*s),(x+3*s,y+7*s),(x-3*s,y+7*s)]).poly([(x-3.6*s,y-2),(x+3.6*s,y-2),(x+3.6*s,y+5*s),(x-3.6*s,y+5*s)]),1,2,brk=1)
    b.paint(Sh().poly([(x-3*s,y-1.6*s),(x+3*s,y-1.6*s),(x+3*s,y+5*s),(x-3*s,y+5*s)]),3,None,th=.4); b.glow(x,y,3)
def post(b,x,base,h,d=1,s=1.2):
    h=min(h,base-6); x=round(x/8)*8
    b.paint(Sh().limb([(x,base+2),(x,base-h)],1.8,1.4).limb([(x,base-h+1),(x+d*7,base-h-3),(x+d*12,base-h)],1.1).limb([(x,base-h+9),(x+d*7,base-h-1)],.9),1,2); lantern(b,x+d*12,base-h+7,s)
def hut(b,x,base,k=1,snow=False,seed=0):
    P=lambda L:[(x+a*k,base+c*k) for a,c in L]
    b.paint(Sh().poly(P([(16,-26),(16,-43),(23,-43),(23,-20)])).poly(P([(14,-42),(14,-45),(25,-45),(25,-42)])),1,2)
    b.paint(Sh().poly(P([(-20,3),(-23,-17),(22,-19),(20,3)])),1,2,tex=lambda X,Y,a,c,m:np.where(((Y*1+0)%4==0)&((X*3+Y)%7<4),2,1))
    roof=P([(-33,-13),(-29,-17),(-18,-22),(-8,-37),(-3,-42),(3,-37),(14,-25),(25,-19),(32,-14),(29,-12),(16,-15),(-14,-14),(-28,-10)])
    def rt(X,Y,a,c,m):
        q=((Y-base)%4==0)|(((X+((Y-base)//4)*2)%4==0)); return np.where(q&(X*2>x-24),2,1)
    b.paint(Sh().poly(roof),1,2,tex=rt)
    if snow:
        b.paint(Sh().poly(P([(-33,-13),(-29,-18),(-18,-23.6),(-8,-38),(-3,-43.4),(3,-38.6),(14,-26.6),(25,-20.6),(33,-15),(27,-15),(21,-13.4),(14,-20),(8,-19),(2,-28),(-4,-25),(-10,-26),(-15,-18),(-22,-19),(-28,-13)])),2,None)
        for q in(-26,-20,12,20,27): b.paint(Sh().poly(P([(q-1.6,-13),(q+1.6,-13),(q,-6)])),2,None,th=.35)
    for wx,wy,w,h in((-14,-10,9,8),(8,-10,8,8)):
        b.paint(Sh().poly(P([(wx-2,wy-2),(wx+w+2,wy-2),(wx+w+2,wy+h+2),(wx-2,wy+h+2)])),1,2,dirs=((0,-1),(1,0)))
        b.paint(Sh().poly(P([(wx,wy),(wx+w,wy),(wx+w,wy+h),(wx,wy+h)])),3,None); b.paint(Sh().limb(P([(wx+w/2,wy),(wx+w/2,wy+h)]),.8),1,None,th=.4); b.paint(Sh().limb(P([(wx,wy+h/2),(wx+w,wy+h/2)]),.5),1,None,th=.4); b.glow(x+(wx+w/2)*k,base+(wy+4)*k,3)
    b.paint(Sh().poly(P([(-3,3),(-3,-9),(0,-12),(4,-9),(4,3)])),1,2,dirs=((1,0),(0,-1),(-1,0))); 
    b.paint(Sh().ell(x-4*k,base-29*k,2.6*k,2.6*k),3,None,th=.4)
    for q in range(5): b.paint(Sh().ell(x+(20+q*3.4+math.sin(q*1.7)*3)*k,base-(47+q*0)*k-q*1.0,3+q*.8,1.3),2,None,haze=.5)
def shroom(b,x,base,r,h,lean=0,cap=3,spots=True,seed=0,under=2):
    h=min(h,base-r*.62-2.5); rnd=random.Random(seed+int(x)); b.paint(Sh().limb([(x,base+2),(x+lean*.4,base-h*.5),(x+lean,base-h)],r*.24+.8,r*.16+.8),1,2,dirs=((1,0),),brk=1)
    cx,cy=x+lean,base-h; P=[]
    for k in range(13): a=math.pi*k/12; P.append((cx-math.cos(a)*r,cy-math.sin(a)*r*.62))
    q=P+[(cx+r*.55,cy+1.8),(cx-r*.55,cy+1.8)]
    def tex(X,Y,x0,y0,m):
        u=(X*2+1-cx)/r; v=(cy-Y)/(r*.62); l=.45+.5*u+.35*v; return np.where(l>bay(X,Y)*.8+.1,cap,1)
    b.paint(Sh().poly(q),1,cap,tex=tex,brk=1)
    b.paint(Sh().poly([(cx-r*.7,cy+.4),(cx+r*.7,cy+.4),(cx+r*.4,cy+2.6),(cx-r*.4,cy+2.6)]),under,None)
    if spots:
        for dx,dy,q in((-.35,-.3,.16),(.25,-.36,.18),(.62,-.14,.12),(-.7,-.12,.1),(-.05,-.14,.1)): b.paint(Sh().ell(cx+dx*r,cy+dy*r,max(1,q*r),max(.7,q*r*.6)),1,None,th=.4)
def column(b,x,base,h,r=6,broken=True,cap=False,seed=0,lean=0):
    rnd=random.Random(seed+int(x)); t=base-h
    s=Sh(); top=[(x+lean-r,t+3),(x+lean-r*.4,t),(x+lean+r*.1,t+4),(x+lean+r*.6,t+1),(x+lean+r,t+5)] if broken else [(x+lean-r,t),(x+lean+r,t)]
    s.poly([(x-r*1.05,base+2)]+top+[(x+r*1.05,base+2)]).poly([(x-r*1.6,base+3),(x-r*1.6,base-2),(x+r*1.6,base-2),(x+r*1.6,base+3)])
    if cap: s.poly([(x+lean-r*1.7,t-3),(x+lean+r*1.7,t-3),(x+lean+r*1.1,t+2),(x+lean-r*1.1,t+2)])
    def tex(X,Y,x0,y0,m):
        u=(X*2+1-x-lean*(base-Y)/h)/r; return np.where((np.mod(u*2.2+9,1.1)<.5)&(u>-.35)&((Y*3+X)%13!=0)&(bay(X,Y)<.45+u*.7),2,1)
    b.paint(s,1,2,tex=tex)
def arch(b,x,base,w,h,seed=0,vines=False,haze=None):
    o=Sh(); r=9
    o.poly([(x-w,base+3),(x-w,base-h*.55)]+[(x-w*math.cos(math.pi*k/14),base-h*.55-h*.45*math.sin(math.pi*k/14)) for k in range(12)]+[(x+w*.72,base-h*.72),(x+w*.55,base-h*.55)]+[(x-(w-r)*math.cos(math.pi*k/14),base-h*.55-(h*.45-6)*math.sin(math.pi*k/14)) for k in range(10,-1,-1)]+[(x-w+r,base+3)])
    o.poly([(x+w-r,base+3),(x+w-r,base-h*.38),(x+w-4,base-h*.44),(x+w,base-h*.36),(x+w,base+3)])
    def tex(X,Y,x0,y0,m): return np.where((Y%5==0)|((X+(Y//5)*3)%6==0),np.where((X*7+Y*3)%5<4,2,1),1)
    b.paint(o,1,2,tex=tex,haze=haze)
    if vines:
        rnd=random.Random(seed)
        for k in range(7): q=x-w+4+k*w*.26; b.paint(Sh().limb([(q,base-h*.8+abs(k-3)*3),(q+rnd.uniform(-2,2),base-h*.8+abs(k-3)*3+rnd.uniform(6,16))],.9),1,2,brk=.5,th=.4)
def crystal(b,x,base,h,seed=0,n=5,col=3):
    rnd=random.Random(seed+int(x))
    for k in sorted(range(n),key=lambda k:-abs(k-n/2)):
        a=(k-(n-1)/2)*.3+rnd.uniform(-.08,.08); L=h*(1-abs(k-(n-1)/2)*.2)*rnd.uniform(.85,1.1); r=h*.12+1; dx,dy=math.sin(a)*1.3,-math.cos(a); X0=x+(k-(n-1)/2)*r*1.1
        T=(X0+dx*L,base+dy*L); A=(X0+dx*L*.72,base+dy*L*.72)
        b.paint(Sh().poly([(X0-r,base+2),(A[0]-r,A[1]),T,(A[0]+r,A[1]),(X0+r,base+2)]),2 if b.bg==0 else 1,None)
        b.paint(Sh().poly([(X0+r*.2,base+2),(A[0]+r*.2,A[1]),T,(A[0]+r,A[1]),(X0+r,base+2)]),col,None); b.paint(Sh().limb([(X0-r,base+2),(A[0]-r,A[1]),T],.6),1,None,th=.35)
# ------------------------------------------------------------------ ground
class Ground(Band):
    def __init__(s,prof,seed=0,edge=3):
        super().__init__(40,2); s.g=[prof(x*2+1) for x in range(W)]; rnd=random.Random(seed); s.back=[]
    def y(s,x): return s.g[int(x//2)%W]
    def soil(s,grass=5,seed=0,snow=False,crack=False,edge=.8):
        rnd=random.Random(seed)
        for x in range(W):
            t=s.g[x]
            for y in range(int(t),40):
                d=y-t; v=1
                if d<1: v=3 if rnd.random()<edge else 1
                elif d<(5 if snow else 2.6): v=3 if bay(np.array(x),np.array(y))>(d*.2 if snow else .35+d*.18) else 1
                if not snow and 4<d and ((x*5+(y//2)*9)%23 in(0,1)) and (y%4<2): v=2
                s.a[y,x]=v
            if grass and not snow:
                n=rnd.choice([0,0,1,2,grass//2,grass]); dr=rnd.choice((-1,1))
                for k in range(n): s.a[int(t)-1-k,(x+dr*(k*k//10))%W]=3 if (k>=n-2 and rnd.random()<.75) else 1
        if crack:
            for k in range(26):
                x=rnd.uniform(0,1024); y=s.y(x)+rnd.uniform(3,8); q=Sh(); 
                for j in range(3): nx,ny=x+rnd.uniform(4,10),y+rnd.uniform(-1,4); q.limb([(x,y),(nx,ny)],.8,.6); x,y=nx,ny
                s.paint(q,3,None,th=.4)
    def fern(s,x,L,n=5,seed=0):
        rnd=random.Random(seed+int(x)); b=s.y(x)
        for k in range(n):
            a=math.pi*(.12+.76*k/(n-1)); p=[]; 
            for j in range(9): t=j/8; p.append((x+math.cos(a)*L*t*1.5,b+1-math.sin(a)*L*t*1.15+t*t*L*.5))
            s.paint(Sh().limb(p,1.3,.6),1,3,dirs=((0,-1),),brk=.6,th=.4)
            for j in range(2,9): s.paint(Sh().limb([p[j],(p[j][0]-1.5,p[j][1]+3.4)],.8,.5).limb([p[j],(p[j][0]+2.6,p[j][1]+2.4)],.8,.5),1,None,th=.35)
    def fence(s,x0,n,dx=18,h=17,seed=0,snow=False):
        rnd=random.Random(seed); T=[]
        for k in range(n):
            x=x0+k*dx; b=s.y(x); hh=h+rnd.uniform(-2.5,2.5); l=rnd.uniform(-3,3); T.append((x+l,b-hh,b)); s.paint(Sh().poly([(x-2.4,b+2),(x-2+l,b-hh+2),(x+l,b-hh-2),(x+2.4+l,b-hh+2),(x+2.6,b+2)]),1,3,brk=.9)
            if snow: s.paint(Sh().ell(x+l,b-hh-1,4,2),3,None)
        for k in range(n-1):
            if k==n//2: s.paint(Sh().limb([(T[k][0],T[k][1]+4),(T[k][0]+dx*.7,T[k][2]-1)],1.3),1,3,dirs=((0,-1),)); continue
            for q in(4,10): s.paint(Sh().limb([(T[k][0],T[k][1]+q),(T[k+1][0],T[k+1][1]+q+rnd.uniform(-1,1))],1.2),1,3,dirs=((0,-1),),brk=.7)
    def stone(s,x,r,seed=0,snow=False):
        rnd=random.Random(seed+int(x)); b=s.y(x); P=[(x+math.cos(math.pi*(1-k/7))*r*rnd.uniform(.85,1.1),b+2-math.sin(math.pi*k/7)*r*.7*rnd.uniform(.8,1.1)) for k in range(8)]
        s.paint(Sh().poly(P),1,3,brk=.9,tex=lambda X,Y,a,c,m:np.where((X*2>x)&(bay(X,Y)<.34),2,1))
        if snow: s.paint(Sh().poly([(a,c+(0 if 0<i<7 else 0)) for i,(a,c) in enumerate(P[1:7])]+[(x+r*.4,b-r*.2),(x,b-r*.35),(x-r*.5,b-r*.15)]),3,None)
    def grave(s,x,h,cross=False,l=0):
        b=s.y(x); q=Sh()
        if cross: q.limb([(x,b+2),(x+l,b-h)],2.2).limb([(x+l*.7-6,b-h*.7),(x+l*.7+6,b-h*.7-l*.3)],2)
        else: q.poly([(x-6,b+2),(x-6+l,b-h*.7),(x-3+l,b-h),(x+3+l,b-h),(x+6+l,b-h*.7),(x+6,b+2)])
        s.paint(q,1,3,brk=1)
        if not cross: s.paint(Sh().limb([(x+l-2,b-h*.62),(x+l+3,b-h*.62)],.6).limb([(x+l-2,b-h*.42),(x+l+2,b-h*.42)],.6),2,None,th=.35)
    def skull(s,x,r=7):
        b=s.y(x)-r*.6; s.paint(Sh().ell(x,b,r,r*.75).poly([(x-r*.6,b),(x+r*.6,b),(x+r*.45,b+r*.95),(x-r*.45,b+r*.95)]),3,None,tex=lambda X,Y,a,c,m:np.where((X*2<x-r*.3)&((X+Y)&1),1,3))
        s.paint(Sh().ell(x-r*.4,b+.6,r*.27,r*.26).ell(x+r*.4,b+.6,r*.27,r*.26).ell(x,b+r*.45,r*.12,r*.16),1,None,th=.4)
    def thorn(s,x,w,h,seed=0):
        rnd=random.Random(seed+int(x)); b=s.y(x); p=[(x+w*k/12,b+3-h*math.sin(math.pi*k/12)*(1+.15*math.sin(k*2.2))) for k in range(13)]; q=Sh().limb(p,2.4,1.2)
        for k in range(1,12): q.limb([p[k],(p[k][0]+rnd.choice((-4,4)),p[k][1]-rnd.uniform(3,6))],1.2,.4)
        s.paint(q,1,3,brk=.75,th=.4)
    def pool(s,x,w,seed=0):
        b=max(s.y(x+k) for k in range(-w,w,4))+2.5; s.paint(Sh().ell(x,b+2,w+4,5),1,None); s.paint(Sh().ell(x,b+2,w,3.6),3,None,tex=lambda X,Y,a,c,m:np.where(((Y+(X//5))%3==0)|((X*2-x)<-w*.4)&((X+Y)&1),1,3))
        for k,(dx,dy,r) in enumerate(((-.4,-4,3),(.1,-8,2.2),(.45,-3,3.6),(.3,-13,1.6),(-.15,-14,1.8))):
            s.paint(Sh().ell(x+dx*w,b+dy,r*1.25,r),1,3,dirs=((1,0),(0,-1),(-1,0),(0,1)),brk=1,th=.4)
        s.glow(x,b,3)
