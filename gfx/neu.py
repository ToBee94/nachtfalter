# Welt 15 (Kristallhoehle) und Welt 16 (Wolkenschloss), dazu die Farben der Welten 9-16
from bg import *
from welten import tower,arch,column,post
def kristall(b,x,base,h,seed=0,body=1,rim=2,n=5,haze=None):       # Kristallbueschel
    rnd=random.Random(seed*31+int(x))
    for k in sorted(range(n),key=lambda k:-abs(k-(n-1)/2)):
        u=(k-(n-1)/2); a=u*.34+rnd.uniform(-.08,.08); l=h*(1-abs(u)*.2)*rnd.uniform(.82,1.05); w=max(2.2,h*.13); dx,dy=math.sin(a),-math.cos(a)
        X=x+u*w*1.1; tx,ty=X+dx*l,base+dy*l; px,py=-dy,dx
        s=Sh().poly([(X-px*w,base+3),(X-px*w+dx*l*.8,base+dy*l*.8-py*w),(tx,ty),(X+px*w+dx*l*.8,base+dy*l*.8+py*w),(X+px*w,base+3)])
        b.paint(s,body,rim,tex=lambda Q,Y,a_,c,m,X=X,dx=dx,dy=dy:np.where(((Q*2+1-X)*-dy+(Y-base)*-dx*-1)>w*.25,np.where((Q+Y)%2==0,rim,body),np.where((Y*2+Q)%9==0,rim,body)),haze=haze,brk=1)
        if haze is None: b.paint(Sh().limb([(X+dx*l*.3,base+dy*l*.3),(X+dx*l*.86,base+dy*l*.86)],.7),3,None,th=.35)
def zapfen(b,x,h,w,seed=0,rim=2,haze=None):                          # Tropfstein von oben
    rnd=random.Random(seed+int(x)); p=[(x-w,-2)]+[(x-w*(1-t)**1.3+rnd.uniform(-1,1),h*t) for t in(.3,.6,.85)]+[(x,h)]+[(x+w*(1-t)**1.3+rnd.uniform(-1,1),h*t) for t in(.85,.6,.3)]+[(x+w,-2)]
    b.paint(Sh().poly(p),1,rim,tex=lambda X,Y,a,c,m:np.where((X*2>x+1)&(bay(X,Y)<.35),rim,1),haze=haze)
def hoehle():
    M=Band(40,0)
    for x,h,w,s in((40,20,34,1),(130,13,24,2),(215,24,40,3),(330,15,30,4),(420,22,36,5),(520,12,26,6),(610,25,42,7),(720,16,28,8),(810,21,38,9),(905,13,26,10),(985,23,34,11)): zapfen(M,x,h,w,s,2,.75)
    for cx,t,w,s in((90,20,80,1),(260,24,70,2),(430,17,90,3),(620,22,80,4),(790,18,90,5),(950,23,70,6)): peak(M,cx,t,w,w,0,1.6,s,haze=.7,lit=.5)
    for x,h,s in((170,20,1),(350,24,2),(540,22,3),(700,25,4),(880,21,5)): kristall(M,x,38,h,s,1,3,5)
    F=Band(48,0); rnd=random.Random(9)
    for k in range(15): x=k*68+rnd.uniform(-10,10); F.paint(Sh().poly([(x-26,48),(x-12,rnd.uniform(20,32)),(x+4,rnd.uniform(14,26)),(x+24,48)]),1,None,haze=.45)
    F.a[43:]=1
    for x,h,w in((25,44,9),(255,46,11),(505,44,9),(760,46,12)):       # Saeulen vom Boden zur Decke
        F.paint(Sh().poly([(x-w*1.5,-2),(x-w*.7,12),(x-w*.6,28),(x-w*1.6,48),(x+w*1.6,48),(x+w*.6,28),(x+w*.7,12),(x+w*1.5,-2)]),1,2,tex=lambda X,Y,a,c,m,x=x:np.where((X*2>x+2)&(bay(X,Y)<.4)|((Y+X)%7==0),2,1))
    for x,h,s,n in((85,30,1,5),(140,20,2,4),(330,36,3,6),(400,22,4,4),(580,34,5,5),(650,24,6,5),(850,38,7,6),(925,22,8,4)): kristall(F,x,45,h,s,1,2,n); F.glow(x,45-h*.6,4)
    for x in(195,450,700,990):                                       # Pilzlampen
        F.paint(Sh().limb([(x,46),(x+1,33)],2,1.4),1,2); F.paint(Sh().ell(x+1,31,9,5),1,2,dirs=((0,-1),(1,0))); F.paint(Sh().ell(x-2,30,2,1.2).ell(x+4,31,1.8,1.1),3,None,th=.35); F.glow(x,31,3)
    G=Ground(lambda x:25+per(x,[(3,2.2,1),(7,1.4,0),(13,.8,2)])); G.soil(0,3)
    for x,h,s in((50,18,1),(210,22,2),(370,16,3),(520,24,4),(690,18,5),(840,22,6),(970,16,7)): kristall(G,x,G.y(x),h,s,1,3,4)
    for x,r in((130,9),(290,8),(450,10),(610,8),(760,9),(910,10)): G.stone(x,r,3)
    G.skull(330,8); G.skull(800,7)
    for x in(50,210,520,840): G.glow(x,10,3)
    return M,F,G
def wolke(b,x,y,w,seed=0,rim=2,body=1,haze=None,hell=None):
    rnd=random.Random(seed+int(x)); s=Sh(); n=max(4,int(w//9))
    for k in range(n): t=(k+.5)/n*2-1; r=(1-t*t)**.5*w*.26+2.5; s.ell(x+t*w,y-r*.35+rnd.uniform(-1,1),r*1.25,r*.8)
    s.poly([(x-w,y),(x+w,y),(x+w*.8,y+2.6),(x-w*.8,y+2.6)])
    b.paint(s,body,rim,dirs=((0,-1),(1,0)),tex=lambda X,Y,a,c,m:np.where(bay(X,Y)<np.clip((y-2-Y)*.055,0,.8),hell or rim,body),haze=haze,brk=1)
def fahne(b,x,y,d=1): b.paint(Sh().limb([(x,y+9),(x,y)],.8),1,2,th=.4); b.paint(Sh().poly([(x,y),(x+d*13,y+2.4),(x,y+5)]),3,None,th=.4)
def wolken():
    M=Band(40,0)
    for x,y,w,s in((60,16,46,1),(210,10,34,2),(380,18,52,3),(560,11,38,4),(700,17,48,5),(880,12,40,6)): wolke(M,x,y,w,s,2,1,.55)
    for x0 in(300,800):
        for dx,w,h,r in((-44,7,18,'s'),(-24,9,25,'d'),(0,8,31,'s'),(22,10,21,'k'),(42,7,27,'s')): tower(M,x0+dx,37,w,h,True,r,int(x0+dx))
    for x,w,s in((40,70,7),(170,80,8),(330,90,9),(500,80,10),(650,90,11),(820,90,12),(970,70,13)): wolke(M,x,37,w,s,3,1)
    M.a[38:]=1
    F=Band(48,0)
    for x,y,w,s in((90,20,40,1),(480,16,44,2),(700,22,36,3),(960,18,42,4)): wolke(F,x,y,w,s,2,1,.6)
    tower(F,180,46,16,28,True,'s',1); tower(F,212,46,11,37,True,'s',2); tower(F,244,46,15,24,True,'k',3); fahne(F,212,1)
    F.paint(Sh().poly([(164,46),(164,30),(260,30),(260,46)]),1,2,tex=lambda X,Y,a,c,m:np.where(((Y%5==0)&((X*3+Y)%8<5)),2,1)); arch(F,212,46,14,14,3,False)
    arch(F,365,46,40,36,6,False); fahne(F,365,2,-1)
    for x,h,c in((430,32,True),(462,22,True),(494,34,False)): column(F,x,45,h,7,c,not c)
    tower(F,610,46,13,36,True,'d',5); tower(F,642,46,10,26,True,'s',6); fahne(F,610,1)
    F.paint(Sh().poly([(652,34),(735,38),(735,42),(652,39)]),1,2,brk=1)                # Bruecke
    for x in range(660,735,14): F.paint(Sh().limb([(x,40),(x,46)],1),1,2)
    tower(F,748,46,12,31,True,'s',8); arch(F,850,46,30,34,5,True); post(F,905,45,28,1); post(F,40,45,28,1); post(F,555,45,26,-1)
    for x,y in((180,26),(212,18),(610,18),(748,22)): F.glow(x,y,3)
    for x,w,s in((20,40,21),(120,50,22),(300,54,23),(410,44,24),(530,50,25),(690,60,26),(810,46,27),(920,54,28)): wolke(F,x,46,w,s,2,1)
    F.a[46:]=1
    G=Ground(lambda x:24+per(x,[(3,2.6,1),(5,1.6,0)])); G.soil(0,4)
    for x,w,s in((40,40,1),(130,34,2),(240,44,3),(340,30,4),(440,42,5),(560,36,6),(660,44,7),(770,32,8),(870,42,9),(970,36,10)): wolke(G,x,G.y(x)+3,w,s,3,1,None,3)
    for x,h in((190,16),(610,18),(920,15)): column(G,x,G.y(x),h,6,True)
    for x in(300,510,820): post(G,x,G.y(x),22,1)
    G.skull(395,8); G.skull(715,7)
    for x in(300,510,820): G.glow(x,2,3)
    return M,F,G
C=lambda n,g,sky,mtn,fb,fe,fg,gb,gg:dict(n=n,g=g,sky=sky,mtn=mtn,fbody=fb,fedge=fe,fglow=fg,gbody=gb,gglow=gg)
COL3=[
 C('star meadow',[(0,0),(10,6),(30,14),(50,3),(68,13),(82,3),(94,1)],(14,3,1),(6,14,3),(0,0,6,6,11,11,14,14),(11,6,14,14,3,3,13,1),(14,3,3,13,13,7,1,1),(0,0,0,0,0,6,6,11),(6,11,14,3,3,13,1,1)),
 C('northern light',[(0,0),(8,5),(18,13),(28,5),(42,3),(56,14),(72,4),(90,10)],(5,13,1),(6,3,13),(0,0,6,6,14,14,3,3),(6,14,3,3,13,13,1,1),(5,13,13,13,7,7,1,1),(0,0,0,0,0,6,6,14),(6,14,3,3,13,13,1,1)),
 C('mushroom grotto',[(0,0),(18,6),(40,4),(60,6),(76,4),(92,14)],(6,4,14),(6,4,14),(0,0,6,6,4,4,4,14),(6,4,4,14,14,3,13,1),(4,14,14,3,3,13,1,1),(0,0,0,0,0,6,6,4),(6,4,4,14,14,3,13,1)),
 C('volcano heart',[(0,0),(22,9),(40,2),(56,9),(70,2),(84,8),(94,7)],(9,2,8),(0,2,8),(0,0,0,9,9,2,2,2),(9,2,2,8,8,10,7,1),(2,8,8,7,7,7,1,1),(0,0,0,0,0,2,2,8),(2,2,8,8,7,7,7,1)),
 C('abyss',[(0,0),(30,6),(52,0),(70,6),(86,11),(95,14)],(6,11,3),(0,6,3),(0,0,0,6,6,6,11,11),(6,6,11,14,14,3,13,1),(5,5,13,13,3,3,1,1),(0,0,0,0,0,6,6,6),(6,6,5,5,13,13,7,1)),
 C('night shift',[(0,0),(16,11),(34,5),(52,11),(68,5),(84,13),(95,7)],(11,5,13),(0,5,13),(0,0,11,11,11,5,5,5),(11,5,5,12,13,13,7,1),(5,13,13,7,7,7,1,1),(0,0,0,0,0,11,11,5),(11,11,5,5,13,13,7,1)),
 C('crystal cave',[(0,0),(14,6),(34,4),(54,14),(72,4),(88,6)],(6,4,14),(6,4,3),(0,0,6,6,4,4,4,14),(6,4,14,14,3,3,1,1),(4,14,3,3,3,1,1,1),(0,0,0,0,0,6,6,4),(4,4,14,3,3,1,1,1)),
 C('cloud castle',[(0,6),(12,4),(30,10),(48,7),(62,15),(78,3),(92,1)],(4,10,1),(4,15,1),(0,0,11,11,12,12,15,15),(11,12,15,15,15,1,1,1),(8,10,10,7,7,7,1,1),(0,0,0,11,11,12,12,15),(12,15,15,15,1,1,1,1))]
