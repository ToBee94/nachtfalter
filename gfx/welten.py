# Welt 5 (versunkene Stadt) und Welt 6 (Uhrwerkstadt)
from bg import *
T=lambda s,L:[(s*a,s*b) for a,b in L]
def rays(b,seed):                                   # Lichtstrahlen von oben
    rnd=random.Random(seed)
    for k in range(9):
        x=k*114+rnd.uniform(0,60); w=rnd.uniform(8,20); b.paint(Sh().poly([(x,1),(x+w,1),(x+w-34,30),(x-46,30)]),2,None,haze=.14)
def spires(b,x,base,L):                             # ferne Tempel und Kuppeln
    for dx,w,h,k in L:
        t=base-h; s=Sh().poly([(x+dx-w,base+3),(x+dx-w,t),(x+dx+w,t),(x+dx+w,base+3)])
        if k=='d': s.ell(x+dx,t,w*1.15,w*.95).limb([(x+dx,t-w),(x+dx,t-w-5)],.9,.6)
        if k=='s': s.poly([(x+dx-w-2,t),(x+dx,t-w*2.4),(x+dx+w+2,t)])
        if k=='c': s.poly([(x+dx-w-3,t),(x+dx-w-3,t-3),(x+dx+w+3,t-3),(x+dx+w+3,t)])
        b.paint(s,1,2,tex=lambda X,Y,a,c,m,t=t,cx=x+dx,w=w:np.where((X*2>cx+w*.2)&(bay(X,Y)<.45),2,1))
        for y in range(int(t)+3,int(base)-2,7): b.stamp(int((x+dx)//2),y,np.array([[3],[3]]))
def coral(b,x,base,h,seed=0,rim=2,d=2):
    q=Sh(); rnd=random.Random(seed+int(x))
    for a in(1.0,1.55,2.1): branchy(q,rnd,x,base+1,a,h*.62,max(1.5,h*.075),d,2,.25)
    if q.b[1]<2:
        k=(base-2)/(base-q.b[1]); q.o=[('e',(a,base-(base-y)*k,p,r),v) for _,(a,y,p,r),v in q.o]; q.b[1]=1
    b.paint(q,1,rim,brk=.95,th=.4,tex=lambda X,Y,a,c,m:np.where((X*5+Y*3)%7==0,rim,1))
def fan(b,x,base,r,rim=2):                          # Faecherkoralle
    s=Sh().limb([(x,base+2),(x,base-r*.5)],1.6,1.2); c=(x,base-r*.95)
    b.paint(s,1,rim); y0=c[1]
    b.paint(Sh().ell(x,y0,r,r*.8),1,rim,tex=lambda X,Y,a,q,m:np.where((np.sin(np.arctan2(Y-base,X*2-x)*15)>.35)|(np.mod(np.hypot(X*2-x,Y-base),7)<1.4),rim,np.where((X+Y)%2==0,1,-1)),brk=1)
def kelp(b,x,base,h,seed=0,rim=2):
    rnd=random.Random(seed+int(x)); p=[(x+math.sin(k*.9+seed)*4,base+2-h*k/8) for k in range(9)]; q=Sh().limb(p,1.5,.7)
    for k in range(1,9):
        d=1 if k%2 else -1; a,y=p[k]; q.poly([(a,y+1),(a+d*5,y-3),(a+d*9,y-2.4),(a+d*5,y+1)])
    b.paint(q,1,rim,brk=.7,th=.4)
def wreck(b,x,base):
    P=lambda L:[(x+a,base+c) for a,c in L]
    b.paint(Sh().limb(P([(-6,-14),(-14,-44)]),1.8,1.2).limb(P([(-26,-33),(3,-38)]),1.1).limb(P([(40,-14),(35,-36)]),1.5,1).limb(P([(24,-28),(47,-31)]),.9),1,2)
    for q in([(-26,-32),(-11,-35),(-9,-22),(-15,-26),(-20,-19)],[(25,-27),(36,-29),(38,-20),(31,-22)]): b.paint(Sh().poly(P(q)),1,2,tex=lambda X,Y,a,c,m:np.where((X+Y)%3==0,2,1))
    b.paint(Sh().poly(P([(-62,-12),(-54,-15),(-30,-13),(30,-12),(44,-20),(66,-23),(58,-8),(50,4),(-44,4)])),1,2,tex=lambda X,Y,a,c,m:np.where(((Y-base)%4==0)&((X*3+Y)%9<7),2,1))
    for q,w in((-24,7),(4,9),(30,6)): b.paint(Sh().ell(x+q,base-4,w,4.6),1,2,dirs=((0,1),(-1,0)))
    for q in(-44,-8,18,46): b.paint(Sh().ell(x+q,base-9,2.6,2.2),3,None,th=.4)
    b.glow(x-8,base-9,3); b.glow(x+46,base-10,3)
def anchor(b,x,base,rim=2):
    b.paint(Sh().limb([(x,base-2),(x+7,base-25)],1.7).limb([(x+1,base-19),(x+12,base-16)],1.4).ell(x+7.6,base-27,3.6,3).limb([(x-13,base-10),(x-9,base-1),(x,base+1),(x+10,base+1),(x+15,base-5)],1.7),1,rim,brk=1)
    b.paint(Sh().ell(x+7.6,base-27,1.6,1.2),1,None)
def reef():
    M=Band(40,0); rays(M,3)
    for cx,t,w,s in((60,16,90,1),(330,12,110,2),(560,17,90,3),(800,13,110,4),(980,18,80,5)): peak(M,cx,t,w,w,0,1.4,s,haze=.4,lit=.3)
    spires(M,150,38,[(-34,8,13,'c'),(-14,10,22,'d'),(10,7,28,'s'),(27,9,16,'c'),(46,6,20,'s')])
    spires(M,455,38,[(-28,7,18,'s'),(-8,13,17,'d'),(16,8,25,'c'),(34,6,14,'s')])
    spires(M,700,38,[(-30,9,16,'c'),(-10,7,29,'s'),(8,11,21,'d'),(30,7,15,'c')])
    spires(M,915,38,[(-18,10,18,'d'),(4,6,26,'s'),(22,8,14,'c')])
    F=Band(48,0); rnd=random.Random(6)
    for k in range(20): kelp(F,k*51+rnd.uniform(-12,12),46,rnd.uniform(18,36),k,None)
    F.a=np.where((F.a==1)&(np.indices(F.a.shape).sum(0)%2==1),F.bg,F.a)
    F.a=np.where((np.arange(48)[:,None]>40+np.array([per(x*2,[(3,2,0),(7,1.5,1)]) for x in range(W)])[None]),1,F.a)
    wreck(F,300,43)
    for x,h,c in((90,30,True),(118,36,False),(146,22,True),(620,34,False),(650,34,False),(680,20,True)): column(F,x,45,h,7,c,not c)
    F.paint(Sh().poly([(606,9),(606,4),(652,3),(666,5),(657,8),(663,11)]),1,2,tex=lambda X,Y,a,c,m:np.where(Y==5,2,1))
    arch(F,845,46,34,37,4,True)
    for x,h,s in((30,36,1),(200,30,2),(420,38,3),(530,28,4),(745,38,5),(940,34,6),(1000,24,7)): coral(F,x,45,h,s)
    for x,r in((180,13),(470,16),(575,12),(785,15),(905,12)): fan(F,x,45,r)
    for x,h in((60,34),(385,30),(500,36),(715,30),(975,38)): kelp(F,x,45,h,3)
    for x,y in((30,16),(420,14),(745,14),(940,18),(470,26),(785,28)): F.glow(x,y,3)
    for x in(420,745,30): 
        for k in range(5): F.a[10+k*5,int(x//2)-8+k*4]=3
    G=Ground(lambda x:25+per(x,[(2,2.4,1),(5,1.7,0),(11,.8,2)])); G.soil(0,9)
    for x,h,s in((60,20,1),(330,22,2),(560,18,3),(700,21,4),(930,20,5)): coral(G,x,G.y(x),h,s,3,1)
    for x,r in((130,8),(420,9),(640,8),(860,9)): fan(G,x,G.y(x),r,3)
    for x in(200,480,785,1000):                     # Seeanemonen
        b=G.y(x)
        for k in range(7): a=(k-3)*.3; G.paint(Sh().limb([(x+(k-3)*1.6,b+1),(x+math.sin(a)*9,b-6),(x+math.sin(a)*12+math.sin(k*2)*2,b-13)],1.4,.8),1,3,brk=.6,th=.4)
        G.paint(Sh().ell(x,b,7,3.4),1,3)
    for x in(270,620,890):                          # Seesterne
        b=G.y(x)+5; q=Sh()
        for k in range(5): a=k*math.tau/5-1.57; q.limb([(x,b),(x+math.cos(a)*8,b+math.sin(a)*4.6)],2,.8)
        G.paint(q,3,None,th=.4)
    anchor(G,385,G.y(385)); anchor(G,820,G.y(820),3)
    G.skull(515,8); G.skull(745,7)
    for x,r in((30,9),(240,8),(455,10),(590,7),(960,10)): G.stone(x,r,3)
    for x,L in((170,14),(300,13),(670,15),(910,13)): kelp(G,x,G.y(x),L+5,1,3)
    for x in(60,330,480,700,1000): G.glow(x,12,2)
    return M,F,G
# ------------------------------------------------------------------ Uhrwerkstadt
def gear(b,cx,cy,r,n,body=1,rim=2,ph=0,hole=.34,hub=3,haze=None):
    s=Sh(); p=[]
    for k in range(n*4):
        a=(k+ph)*math.tau/(n*4); q=r if k%4 in(0,1) else r*.84; p.append((cx+math.cos(a)*q,cy+math.sin(a)*q))
    s.poly(p)
    def tex(X,Y,a,c,m):
        dx=X*2+1-cx;dy=Y+.5-cy;d=np.hypot(dx,dy)/r;an=np.arctan2(dy,dx); sp=np.abs(((an*6/math.tau+ph)%1)-.5)
        v=np.where((d>.62)&(d<.7),rim,body); v=np.where((d>.24)&(d<.6)&(sp>.13),-9,v); v=np.where((d>.17)&(d<.24),rim,v); v=np.where((d<.09),hub,v)
        return np.where(v==-9,b.bg if b.bg==0 else 1,v)
    b.paint(s,body,rim,dirs=((1,0),(0,-1)),tex=tex,haze=haze)
def clockface(b,cx,cy,r,h=10,m=2):
    b.paint(Sh().ell(cx,cy,r+2.4,r+2.2),1,2,dirs=((1,0),(0,-1),(-1,0),(0,1))); b.paint(Sh().ell(cx,cy,r,r),3,None)
    for k in range(12): a=k*math.tau/12; b.paint(Sh().ell(cx+math.cos(a)*r*.78,cy+math.sin(a)*r*.78,1.1,.8),1,None,th=.3)
    for a,l,w in((h*math.tau/12-1.57,.45,1),(m*math.tau/12-1.57,.68,.7)): b.paint(Sh().limb([(cx,cy),(cx+math.cos(a)*r*l,cy+math.sin(a)*r*l)],w),1,None,th=.35)
    b.glow(cx,cy,4)
def tower(b,x,base,w,h,win=True,roof='s',seed=0):
    t=base-h; s=Sh().poly([(x-w,base+3),(x-w,t),(x+w,t),(x+w,base+3)]).poly([(x-w-2,t+1),(x-w-2,t-2),(x+w+2,t-2),(x+w+2,t+1)])
    if roof=='s': s.poly([(x-w-1,t-1),(x-1.4,t-w*1.7),(x+1.4,t-w*1.7),(x+w+1,t-1)]).limb([(x,t-w*1.6),(x,max(2,t-w*1.7-4))],.8,.6)
    if roof=='d': s.ell(x,t-1,w,w*.8).limb([(x,t-w*.8),(x,max(2,t-w*.8-5))],.8)
    if roof=='k': s.poly([(x+w*.1,t),(x+w*.1,t-8),(x+w*.7,t-8),(x+w*.7,t)])
    b.paint(s,1,2,tex=lambda X,Y,a,c,m:np.where(((Y-t)%5==0)&((X*3+Y)%8<4)|((X*2>x+w*.3)&(bay(X,Y)<.28)),2,1))
    if win:
        rnd=random.Random(seed+int(x))
        for y in range(int(t)+4,int(base)-4,8):
            for k in((-w*.45,w*.45) if w>7 else(0,)):
                if rnd.random()<.75: b.paint(Sh().poly([(x+k-1.8,y),(x+k+1.8,y),(x+k+1.8,y+4),(x+k-1.8,y+4)]),3,None,th=.35)
def smoke(b,x,y,seed=0,n=9):
    rnd=random.Random(seed)
    for k in range(n): t=k/n; b.paint(Sh().ell(x+t*52+math.sin(k*1.4+seed)*4,y-t*5+math.sin(k)*1.3,5+t*8,1.8+t*1.6),1,None,haze=.75-t*.5)
def pipe(b,pts,r=2.6,rim=2):
    b.paint(Sh().limb(pts,r),1,rim,brk=1)
    for (x,y),(u,v) in zip(pts,pts[1:]):
        n=max(1,int(math.dist((x,y),(u,v))//16))
        for k in range(1,n+1): q=(k-.5)/n; b.paint(Sh().ell(x+(u-x)*q,y+(v-y)*q,r+1.2 if abs(v-y)>abs(u-x) else 1.4,r+1.2 if abs(u-x)>=abs(v-y) else 1.4),1,rim,brk=1)
def clock():
    M=Band(40,0)
    for cx,cy,r,n,p in((95,40,30,14,0),(520,42,34,16,1),(845,41,31,14,2)): gear(M,cx,cy,r,n,1,2,p,haze=.6)
    for x,w,h,r in((20,9,17,'k'),(48,7,25,'s'),(150,10,15,'d'),(182,6,28,'s'),(206,10,18,'k'),(262,8,23,'d'),(292,11,14,'k'),(330,7,30,'s'),(356,9,19,'k'),(410,8,24,'s'),(440,10,15,'k'),(585,8,21,'d'),(612,6,29,'s'),(640,11,16,'k'),(690,8,26,'s'),(722,9,17,'k'),(765,7,22,'d'),(905,9,18,'k'),(935,6,30,'s'),(962,10,20,'d'),(1000,7,15,'k')): tower(M,x,38,w,h,True,r,3)
    for x,y in((209,13),(359,12),(643,15),(908,13)): smoke(M,x,y,x)
    F=Band(48,0); rnd=random.Random(2)
    for k in range(13): x=k*79+rnd.uniform(-9,9); F.paint(Sh().poly([(x-13,47),(x-13,rnd.uniform(18,30)),(x+13,rnd.uniform(18,30)),(x+13,47)]),1,None,haze=.45)
    F.a[43:]=1
    tower(F,150,46,17,27,False,None); F.paint(Sh().poly([(131,19),(150,3),(169,19)]),1,2,brk=1); clockface(F,150,25,10,10,2)
    gear(F,262,30,17,12,ph=.5); gear(F,288,43,10,8,ph=1)
    tower(F,345,46,12,30,True,'s',1); tower(F,372,46,9,20,True,'k',5)
    pipe(F,[(385,30),(420,30),(420,12),(462,12),(462,46)],3); gear(F,440,33,11,10,ph=1.2)
    tower(F,560,46,15,30,False,None); F.paint(Sh().ell(560,15,15,11),1,2); clockface(F,560,27,9,3,9)
    gear(F,635,26,20,14,ph=.2); gear(F,672,40,12,9,ph=.8); pipe(F,[(600,46),(600,18),(615,18)],2.4)
    tower(F,755,46,11,34,True,'d',7); tower(F,782,46,10,22,True,'k',2)
    arch(F,850,46,34,36,6,False); clockface(F,846,14,6,6,1)
    pipe(F,[(890,40),(925,40),(925,20),(960,20)],3); tower(F,980,46,15,24,True,'s',9); gear(F,40,32,16,12,ph=.7); gear(F,74,42,9,8,ph=.1)
    for x,d in((205,1),(505,-1),(715,1),(910,-1)): post(F,x,45,28,d)
    for x,y in((345,24),(755,20),(980,30)): F.glow(x,y,3)
    G=Ground(lambda x:24+per(x,[(2,1.4,1),(3,1,0)])); G.soil(0,5)
    for x in range(0,1024,16):                      # Schienen auf Schwellen
        b=G.y(x); G.paint(Sh().poly([(x,b+3),(x+7,b+3),(x+6,b+6),(x-1,b+6)]),1,None)
    for dy in(1,2): 
        for i in range(W): G.a[int(G.g[i])+dy,i]=3 if dy==1 else 1
    for x,r,n in((70,17,12),(330,20,14),(365,11,9),(610,18,12),(870,20,14),(905,10,8)): gear(G,x,G.y(x)+1,r,n,1,3,x*.1)
    for x,h in((190,18),(470,20),(760,17)):         # Ventile
        b=G.y(x); pipe(G,[(x,b+2),(x,b-h+4),(x+14,b-h+4),(x+14,b+2)],2.2,3); G.paint(Sh().ell(x+7,b-h+1,4.6,1.8),1,3)
    for x,h in((250,13),(690,14),(980,15)): b=G.y(x); G.paint(Sh().poly([(x-10,b+2),(x-10,b-h),(x+10,b-h),(x+10,b+2)]),1,3,brk=1,tex=lambda X,Y,a,c,m,b=b,x=x:np.where(((Y-int(b))%6==0)|((X*2-x)%10<2),3,1))
    for x in(140,430,560,820): post(G,x,G.y(x),19,1,1.1)
    for x,r in((20,8),(290,7),(520,9),(660,7),(940,9)): G.stone(x,r,7)
    for x in(70,330,470,610,870): G.glow(x,14,2)
    return M,F,G
COL2=[dict(n='sunken city',g=[(0,0),(8,6),(22,14),(38,3),(54,14),(74,6),(93,11)],sky=(6,14,1),mtn=(11,14,13),
      fbody=(0,0,6,6,4,4,4,10),fedge=(6,4,14,14,10,10,13,1),fglow=(4,10,10,7,7,13,1,1),gbody=(0,0,0,0,0,9,9,8),gglow=(9,11,8,12,10,15,7,1)),
     dict(n='clockwork',g=[(0,0),(14,11),(32,4),(52,12),(70,10),(86,15),(95,7)],sky=(11,12,7),mtn=(9,8,7),
      fbody=(0,0,11,11,11,11,8,8),fedge=(9,8,8,12,10,15,7,1),fglow=(8,10,10,7,7,7,1,1),gbody=(0,0,0,0,0,9,9,2),gglow=(11,9,8,8,10,15,7,1)),
     dict(n='blood moon',g=[(0,0),(12,11),(28,9),(44,2),(62,4),(78,2),(92,10)],sky=(9,2,10),mtn=(9,2,10),
      fbody=(0,0,0,11,11,11,11,2),fedge=(11,2,2,2,4,10,10,7),fglow=(2,2,10,10,10,7,7,1),gbody=(0,0,0,0,0,9,9,9),gglow=(9,9,2,2,10,10,7,1)),
     dict(n='mirror realm',g=[(0,0),(10,11),(24,4),(44,14),(58,15),(70,14),(84,4),(95,11)],sky=(4,14,1),mtn=(11,12,1),
      fbody=(0,0,6,6,4,4,4,4),fedge=(11,4,14,14,15,15,1,1),fglow=(4,14,14,3,3,1,1,1),gbody=(0,0,0,0,0,11,11,11),gglow=(11,4,4,14,14,15,1,1))]
