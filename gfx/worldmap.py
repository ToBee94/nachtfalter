# overworld map: 40x25 multicolour picture, 20 nodes
import math, random, zlib
import numpy as np
from bg import *
NODES=[(24,168),(56,176),(88,160),(64,144),(24,128), (72,104),(104,112),(136,104),(168,112),(144,72),
       (176,144),(144,160),(184,176),(200,152),(256,168), (304,152),(264,128),(304,104),(240,104),(272,88)]
REG=[[(0,100),(22,94),(42,98),(52,116),(78,125),(108,132),(122,146),(114,166),(120,186),(0,186)],
     [(50,94),(66,90),(92,84),(120,66),(168,62),(190,78),(200,100),(192,124),(150,128),(116,124),(84,121),(62,116),(54,106)],
     [(128,144),(160,132),(200,129),(238,138),(274,150),(284,160),(280,186),(130,186),(122,166)],
     [(206,94),(204,76),(240,68),(324,64),(324,186),(294,186),(294,158),(280,143),(240,130),(208,121)]]
PAL=[(9,5,13),(6,14,1),(11,5,13),(2,8,7)]
SKY=(6,4,1)
PAL2=[(6,14,3),(9,8,7),(9,2,10),(11,4,1)]          # Riff, Uhrwerk, Blutmond, Spiegel
def build(page=0):
    global PAL
    P0=PAL
    if page: PAL=PAL2
    try: return build_(page)
    finally: PAL=P0
def build_(page):
    B=Band(200,0); rnd=random.Random(12+page); reg=np.full((200,W),-1)
    # sky: stars, haze towards the horizon
    Y,X=np.mgrid[0:200,0:160]; hz=np.interp(np.arange(160)*2,[0,30,60,92,120,168,200,240,320],[100,92,92,84,66,62,76,68,64])
    f=np.clip((Y-(hz-34))/46,0,.7)*np.clip(np.abs(X*2-196)/34,0,1); q=(bay(X,Y)<f)&(Y<hz+6); B.a[:,:160][q]=1
    for k in range(64):
        x,y=rnd.randrange(1,159),rnd.randrange(17,80)
        if y<hz[x]-16: B.a[y,x]=3 if k%3 else 2
    # the broken moon
    from gfx import moon_px
    cx,cy,r=62,50,30; ins,m,d=moon_px(X,Y,cx,cy,r,1.2); m=np.where(m==1,2,m); B.a[:,:160][(d<1.45)&(bay(X,Y)<(1.45-d)*.9)]=1
    out=np.zeros((200,160),bool); shards=[]
    for a0,a1,dep,push in((-.5,.05,.6,10),(.85,1.4,.62,8),(-1.75,-1.2,.66,7),(2.5,3.0,.6,9)):
        am=(a0+a1)/2; P=[(cx+math.cos(a0+(a1-a0)*t)*r*dd,cy+math.sin(a0+(a1-a0)*t)*r*dd) for t,dd in((1.02,dep+.12),(.75,dep-.05),(.5,dep+.14),(.25,dep),(-.02,dep+.16))]+[(cx+math.cos(a0+(a1-a0)*k/4)*r*1.12,cy+math.sin(a0+(a1-a0)*k/4)*r*1.12) for k in range(5)]
        x0,y0,mk=Sh().poly(P).ras(); s=np.zeros((200,160),bool); s[y0:y0+mk.shape[0],x0:x0+mk.shape[1]]=mk; s&=ins; out|=s; shards.append((s,int(round(math.cos(am)*push/2)),int(round(math.sin(am)*push))))
    A=B.a[:,:160]; A[ins]=m[ins]; A[out]=0
    for s in(-1,1): A[np.roll(out,s,1)&ins&~out]=0
    for s,dx,dy in shards:
        ys,xs=np.nonzero(s)
        for y,x in zip(ys,xs): A[y+dy,x+dx]=m[y,x] if m[y,x] else 2
    C=Sh().limb([(cx-13,cy-17),(cx-7,cy-9),(cx-12,cy-1),(cx-3,cy+7),(cx-8,cy+16)],.8); B.paint(C,0,None,th=.4)
    # land
    for i,P in enumerate(REG):
        n=len(P); Q=[]
        for k in range(n):
            a,b=P[k],P[(k+1)%n]
            for t in range(6): Q.append((a[0]+(b[0]-a[0])*t/6+(rnd.uniform(-3,3) if t else 0),a[1]+(b[1]-a[1])*t/6+(rnd.uniform(-1.6,1.6) if t else 0)))
        x0,y0,mk=Sh().poly(Q).ras(); sh=(x0,y0,mk); B.paint((x0,y0+4,mk),0,None); B.paint((x0,y0+3,mk),1,None,haze=.5); B.paint(sh,1,2,brk=.8)
        for j in range(mk.shape[0]):
            xs=np.nonzero(mk[j])[0]+x0; xs=xs[(xs>=0)&(xs<160)]
            if y0+j<200: reg[y0+j,xs]=i
    def outl(sh,**k):
        x0,y0,m=sh.ras(k.pop('th',.5)); p=np.pad(m,1); o=p|np.roll(p,1,0)|np.roll(p,-1,0)|np.roll(p,1,1)|np.roll(p,-1,1); B.paint((x0-1,y0-1,o),0,None)
        for j in range(m.shape[0]):
            xs=np.nonzero(m[j])[0]+x0; xs=xs[(xs>=0)&(xs<160)]
            if 0<=y0+j<200: itm[y0+j,xs]=cur[0]
        return (x0,y0,m)
    itm=np.full((200,160),-1); cur=[0]
    busy=[(x,y,17) for x,y in NODES]+[(8,152,14),(98,140,14),(172,84,22),(238,140,20),(226,76,40),(302,80,22),(268,66,16),(312,66,14),(24,106,20)]
    path=[]
    for (ax,ay),(bx,by) in zip(NODES,NODES[1:]):
        L=math.dist((ax,ay),(bx,by)); n=int(L/7); nx,ny=-(by-ay)/L,(bx-ax)/L; c=6*(1 if (ax+by)//8%2 else -1)
        for k in range(1,n):
            t=k/n
            if 11<t*L<L-11: path.append((ax+(bx-ax)*t+nx*c*math.sin(math.pi*t),ay+(by-ay)*t+ny*c*math.sin(math.pi*t)))
    path=[((lambda i:i-(i%4==3))(int(x//2))*2,(lambda j:j-(j%8==7))(int(y))) for x,y in path]
    free=lambda x,y,r:all(math.hypot(x-a,(y-b)*1.2)>r+q-6 for a,b,q in busy) and all(math.hypot(x-a,y-b)>r+1 for a,b in path)
    inside=lambda i,x,y,r:all(0<=int((x+dx)//2)<160 and 0<=int(y+dy)<184 and reg[int(y+dy),int((x+dx)//2)]==i for dx,dy in((-r,0),(r,0),(0,-2),(0,2)))
    items=[]
    def scatter(i,n,r,fn,seed):
        q=random.Random(seed); c=0
        for _ in range(3000):
            x,y=q.randrange(4,318)//8*8+4,q.randrange(64,182)//8*8+6
            if inside(i,x,y,r) and free(x,y-4,r): busy.append((x,y-4,r)); items.append((y,x,fn,q.random(),i)); c+=1
            if c==n: break
    def tree1(x,y,k):
        h=15; B.paint(outl(Sh().poly([(x,y-h),(x+6,y-3),(x+2,y-4),(x+2,y),(x-2,y),(x-2,y-4),(x-6,y-3)])),2,None,tex=lambda X,Y,a,c,m:np.where((X*2<x)&(((X+Y)&1)==0),0,2)); B.a[y-h+3:y-h+6,(x+2)//2]=3
    def mount(x,y,k):
        h=20+int(k*2)*4; w=11; P=[(x,y-h),(x+w,y),(x-w,y)]
        B.paint(outl(Sh().poly(P)),1,None,tex=lambda X,Y,a,c,m:np.where(Y<y-h+7+(X%3)*2,3,np.where(X*2>x+np.sin(Y*.8)*2,2,1)))
    def mush(x,y,k):
        r=5+k*2.5; h=8+k*5; B.paint(outl(Sh().limb([(x,y),(x,y-h)],1.6).poly([(x-r,y-h),(x-r*.7,y-h-r*.7),(x,y-h-r),(x+r*.7,y-h-r*.7),(x+r,y-h)])),2,3,dirs=((0,-1),),brk=1)
    def pool(x,y,k): B.paint(outl(Sh().ell(x,y-3,9,3)),2,None,tex=lambda X,Y,a,c,m:np.where(Y%2==0,2,0)); B.a[y-7,x//2+1]=3; B.a[y-9,x//2-1]=3
    def burnt(x,y,k): B.paint(outl(Sh().limb([(x,y),(x+1,y-13)],1.6,.8).limb([(x,y-6),(x+6,y-12)],.9).limb([(x,y-8),(x-5,y-13)],.9)),2,None)
    def lava(x,y,k): B.paint(outl(Sh().limb([(x-8,y-4),(x-2,y-2),(x+3,y-5),(x+9,y-3)],1.4)),3,None)
    # landmarks
    def web(x,y,k):
        for s in(-1,1): B.paint(outl(Sh().limb([(x+s*13,y+2),(x+s*12,y-12),(x+s*9,y-26)],2.4,1).limb([(x+s*12,y-14),(x+s*4,y-25)],1.2,.6)),2,None)
        q=Sh(); c=(x,y-13)
        for a in range(8): q.limb([c,(c[0]+math.cos(a*math.pi/4)*11,c[1]+math.sin(a*math.pi/4)*11)],.6)
        for rr in(5,10): q.limb([(c[0]+math.cos(a*math.pi/4)*rr,c[1]+math.sin(a*math.pi/4)*rr) for a in range(9)],.6)
        B.paint(q,3,None,th=.35)
    def cave(x,y,k):
        P=[(x-26,y),(x-17,y-18),(x-10,y-27),(x-4,y-40),(x+4,y-33),(x+12,y-22),(x+19,y-15),(x+25,y)]
        B.paint(outl(Sh().poly(P)),1,3,brk=1,tex=lambda X,Y,a,c,m:np.where(Y<y-29+(X%3)*3,3,np.where(X*2>x+3,2,1))); B.paint(Sh().ell(x,y,10,13),0,None); B.a[y:y+14,(x-12)//2:(x+12)//2]=1
        for d in(-6,-1,4): B.paint(Sh().poly([(x+d-2,y-12),(x+d+2,y-12),(x+d,y-5)]),3,None,th=.4)
    def owltree(x,y,k):
        s=Sh().limb([(x,y),(x-1,y-14),(x+1,y-24)],4,2.6)
        for a,b,c,d in((-1,-14,-14,-26),(1,-18,13,-31),(0,-22,-5,-36),(1,-22,6,-37),(-9,-21,-17,-22),(9,-26,17,-25)): s.limb([(x+a,y+b),(x+c,y+d)],1.5,.7)
        B.paint(outl(s),2,None,tex=lambda X,Y,a,c,m:np.where((X*2<x-1),1,2)); B.paint(Sh().ell(x,y-13,6,5),0,None); B.a[y-14:y-11,x//2-2]=3; B.a[y-14:y-11,x//2+1]=3
    def volcano(x,y,k):
        P=[(x-42,y),(x-24,y-15),(x-12,y-34),(x-8,y-37),(x+8,y-37),(x+13,y-32),(x+25,y-14),(x+42,y)]
        for j in range(9): B.paint(Sh().ell(x+4+j*7,y-42-j*2.2+math.sin(j)*2,6+j*1.2,3+j*.4),1,None,haze=.8-j*.06)
        B.paint(outl(Sh().poly(P)),1,None,tex=lambda X,Y,a,c,m:np.where((X*2-x>np.sin(Y*.5)*4)&(bay(X,Y)<.6),2,1)); B.paint(Sh().poly([(x-9,y-37),(x+9,y-37),(x+5,y-33),(x-5,y-33)]),3,None)
        for L in([(0,-36),(-3,-26),(-10,-16),(-12,-6)],[(3,-35),(6,-24),(4,-14),(12,-2)]): B.paint(Sh().limb([(x+a,y+b) for a,b in L],1.6,1.1),3,None)
        for a,b in((-14,-44),(-6,-48),(3,-46),(12,-49),(-10,-41)): B.a[y+b,(x+a)//2]=3
    def temple(x,y,k):
        s=Sh().poly([(x-17,y-19),(x,y-29),(x+17,y-19),(x+17,y-16),(x-17,y-16)]).poly([(x-18,y),(x+18,y),(x+18,y-3),(x-18,y-3)])
        for d in(-14,-7,7,14): s.poly([(x+d-2,y),(x+d-2,y-17),(x+d+2,y-17),(x+d+2,y)])
        B.paint(outl(s),2,3,dirs=((0,-1),),brk=1); B.paint(Sh().poly([(x-4,y-3),(x-4,y-15),(x+4,y-15),(x+4,y-3)]),0,None); B.a[y-11:y-8,x//2-1:x//2+1]=3; B.a[y-24:y-21,x//2-1:x//2+1]=0
    def house(x,y,k): B.paint(outl(Sh().poly([(x-10,y-9),(x-2,y-19),(x+10,y-9),(x+7,y-9),(x+7,y),(x-7,y),(x-7,y-9)])),2,None,tex=lambda X,Y,a,c,m:np.where((Y<y-9)&(Y%3==0),1,2)); B.a[y-6:y-2,x//2-1:x//2+1]=3
    # Landmarken der zweiten Karte
    def korallen(x,y,k):
        s=Sh()
        for a,b,c,d in((0,0,-3,-14),(-3,-14,-13,-25),(-2,-12,2,-28),(0,-8,11,-20),(11,-20,14,-29),(-9,-20,-15,-19)): s.limb([(x+a,y+b),(x+c,y+d)],2.4,1.2)
        B.paint(outl(s),2,3,brk=.5)
        for a,b in((-13,-25),(2,-28),(14,-29),(-15,-19)): B.a[y+b-1:y+b+2,(x+a)//2]=3
    def uhrturm(x,y,k):
        B.paint(outl(Sh().poly([(x-13,y),(x-13,y-26),(x+13,y-26),(x+13,y)]).poly([(x-17,y-25),(x,y-42),(x+17,y-25)])),1,2,brk=1,tex=lambda X,Y,a,c,m:np.where((Y%4==0)|(X*2>x+7),2,1))
        B.paint(Sh().ell(x,y-19,9,8),3,None); B.paint(Sh().limb([(x,y-19),(x,y-25)],.9).limb([(x,y-19),(x+5,y-17)],.9),0,None,th=.35); B.paint(Sh().poly([(x-4,y),(x-4,y-8),(x+4,y-8),(x+4,y)]),0,None)
    def zahnrad(x,y,k):
        r=5+k*2;q=Sh();c=y-r
        for a in range(8): q.limb([(x,c),(x+math.cos(a*math.pi/4+k)*r*1.25,c+math.sin(a*math.pi/4+k)*r*1.15)],1.7)
        q.ell(x,c,r,r*.92); B.paint(outl(q),2,None); B.paint(Sh().ell(x,c,r*.5,r*.46),0,None); B.a[int(c)-1:int(c)+1,x//2]=3
    def schloss(x,y,k):
        s=Sh()
        for d,b,h in((-17,5,20),(-6,6,33),(6,5,26),(17,5,18)): s.poly([(x+d-b,y),(x+d-b,y-h),(x+d+b,y-h),(x+d+b,y)]).poly([(x+d-b-2,y-h),(x+d,y-h-11),(x+d+b+2,y-h)])
        B.paint(outl(s),1,2,brk=1)
        for a,b in((-6,-25),(-6,-16),(6,-19),(-17,-12),(17,-11)): B.a[y+b:y+b+3,(x+a)//2]=3
    def spiegel(x,y,k):
        B.paint(outl(Sh().ell(x,y-24,17,21).poly([(x-12,y),(x-5,y-7),(x+5,y-7),(x+12,y)])),2,None); B.paint(Sh().ell(x,y-24,12.6,17),1,None,tex=lambda X,Y,a,c,m:np.where((X*2+Y)%22<5,3,np.where(bay(X,Y)<.3,2,1)))
    def kristall(x,y,k):
        h=12+k*8; B.paint(outl(Sh().poly([(x-5,y),(x-5,y-h*.65),(x-1,y-h),(x+4,y-h*.7),(x+4,y)]).poly([(x+3,y),(x+4,y-h*.4),(x+8,y-h*.55),(x+10,y)])),2,None,tex=lambda X,Y,a,c,m:np.where(X*2<x-1,3,np.where(X*2>x+2,1,2)))
    def tang(x,y,k): B.paint(outl(Sh().limb([(x-3,y),(x-5,y-6),(x-2,y-11),(x-4,y-17)],1.5,.8).limb([(x+3,y),(x+5,y-5),(x+2,y-9),(x+4,y-13)],1.4,.7)),2,None); B.a[y-17:y-15,(x-4)//2]=3
    def blase(x,y,k):
        for a,b,q in((0,-4,3),(5,-11,2.2),(-4,-14,1.7)): B.paint(outl(Sh().ell(x+a,y+b,q,q)),3,None,th=.4)
    def schlot(x,y,k): B.paint(outl(Sh().poly([(x-3,y),(x-2,y-15),(x+3,y-15),(x+4,y)]).poly([(x-4,y-15),(x-4,y-18),(x+5,y-18),(x+5,y-15)])),2,None); B.paint(Sh().ell(x+4,y-23,5,2.6).ell(x+10,y-27,6,2.4),1,None,haze=.6)
    if page:
        for x,y,fn,i in((24,118,korallen,0),(172,100,uhrturm,1),(238,154,schloss,2),(222,100,spiegel,3),(302,98,spiegel,3),(98,146,korallen,0)): items.append((y,x,fn,.5,i))
        scatter(0,12,6,tang,5); scatter(0,5,7,blase,9); scatter(1,8,13,zahnrad,3); scatter(1,4,6,schlot,11); scatter(2,12,6,burnt,8); scatter(2,3,6,tree1,4); scatter(3,11,10,kristall,2)
    else:
      for x,y,fn,i in((24,116,web,0),(172,96,cave,1),(238,152,owltree,2),(222,92,volcano,3),(302,94,temple,3),(98,146,house,0)): items.append((y,x,fn,.5,i))
    if not page: scatter(1,7,10,mount,3); scatter(0,16,6,tree1,5); scatter(2,7,7,mush,8); scatter(2,4,9,pool,9); scatter(3,6,6,burnt,2); scatter(3,6,9,lava,6); scatter(1,4,6,tree1,11)
    for y,x,fn,k,i in sorted(items,key=lambda t:(t[0],t[1])): cur[0]=i; fn(int(x),int(y),k)
    # cell attributes: one palette per cell, foreign pixels are cleared
    A=B.a[:,:160]; A[:16]=0; A[184:]=0; reg=reg[:,:160]; scr=[];col=[]; pc={(int(x//8),int(y//8)) for x,y in path}
    nc={(a,b) for x,y in NODES for a in(x//8-1,x//8) for b in(y//8-1,y//8)}
    for x,y in path:
        i,j=int(x//2),int(y); A[j-2:j+3,max(0,i-2):i+3][A[j-2:j+3,max(0,i-2):i+3]==3]=2; A[j-1:j+3,max(0,i-1):i+3]=0
    for x,y in path: i,j=int(x//2),int(y); A[j:j+2,i:i+2]=3
    for (x,y) in NODES:
        n=NODES.index((x,y)); boss=n%5==4; b=A[y-8:y+8,x//2-4:x//2+4]; b[b==3]=2
        B.paint(Sh().ell(x,y,8,7.6),0,None); B.paint(Sh().ell(x,y,6.6,6),3,None)
        if boss:
            for q in(-2,1): B.a[y-3:y,x//2+q]=0
            B.a[y+2:y+6,x//2-3]=0; B.a[y+2:y+6,x//2+2]=0; B.a[y+4:y+6,x//2-1]=0
        else: B.a[y-2:y+2,x//2-1:x//2+1]=0
    for r in range(25):
        for c in range(40):
            q=reg[r*8:r*8+8,c*4:c*4+4]; v=q[q>=0]; t=itm[r*8:r*8+8,c*4:c*4+4]; t=t[t>=0]; k=np.bincount(t).argmax() if len(t)>=3 else np.bincount(v).argmax() if len(v)>=3 else -1; p=PAL[k] if k>=0 else SKY
            if k<0 and (c,r) in pc: z=A[r*8:r*8+8,c*4:c*4+4]; z[z!=3]=0
            if k>=0:
                z=A[r*8:r*8+8,c*4:c*4+4]; iz=itm[r*8:r*8+8,c*4:c*4+4]; z[((q!=k)&(iz!=k)&(z!=3)) if (c,r) in pc or (page and (c,r) in nc) else ((q!=k)&(iz!=k))]=0
            if (c,r) in pc and p is not SKY: 
                p=(p[0],p[1],7)
            elif (c,r) in pc: p=(p[0],p[1],7)
            if p==SKY and r<11 and c>22: p=(11,4,1) if page else (2,8,7)
            if p==SKY and r<11 and c<15: p=(6,12,1) if abs(c*8+4-62)<44 else p
            if r in(0,1,23,24): p=(0,0,1)
            scr.append(p[0]<<4|p[1]); col.append(p[2])
    for x,y in NODES:
        for a in(x//8-1,x//8):
            for b in(y//8-1,y//8): col[b*40+a]=1
    q=A.reshape(25,8,40,4).transpose(0,2,1,3); d=(q[...,0]<<6|q[...,1]<<4|q[...,2]<<2|q[...,3]).astype(np.uint8).tobytes()+bytes(scr)+bytes(col)
    open('map2.bin' if page else 'map.bin','wb').write(d)
    if page: print('map2: zlib',len(zlib.compress(d,9)));return
    w=lambda n,v:f'{n}:\t.byte '+','.join(map(str,v))+'\n'
    open('map.inc','w').write('; generated by worldmap.py: 20 nodes, 5 per region, every 5th = boss\n'+w('map_x',[(x+12)//2 for x,y in NODES])+w('map_y',[y+40 for x,y in NODES])+'; top left cell of the 2x2 cell block of a node\n'+w('map_cx',[x//8-1 for x,y in NODES])+w('map_cy',[y//8-1 for x,y in NODES]))
    print('map: zlib',len(zlib.compress(d,9)))
